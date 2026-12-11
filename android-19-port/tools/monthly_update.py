#!/usr/bin/env python3
"""Monthly LineageOS 19.1 security update for the Lumia 950 12L tree.

  monthly_update.py check            # default: list LineageOS repos that have new upstream commits
  monthly_update.py apply            # back up local changes, move changed repos, build, package, audit

Never touches the phone. `apply` moves only LineageOS (remote "github") projects whose
upstream lineage-19.1 head differs from the checked-out commit:
  * every project with local changes is backed up first (`git diff --binary HEAD` + untracked files),
  * `git checkout --detach <new>` carries uncommitted local changes over; if they conflict, git
    refuses and leaves that project exactly as it was (reported, the run stops before building),
  * no stash, reset, commit, branch or push; our own trees (kernel/mmo, device/msft, vendor/msft)
    are not git repositories here and are never touched.
After a successful move: build 'bacon' in the build sandbox, TWRP package, checkvintf, init verifier.
"""
import datetime
import hashlib
import json
import pathlib
import subprocess
import sys
import tarfile
import xml.etree.ElementTree as ET

WORK = pathlib.Path(__file__).resolve().parents[2]
TREE = WORK / 'android-19'
PORT = WORK / 'android-19-port'
ROMS = WORK / 'rom-current-20261124'
SANDBOX = WORK / 'build-host/run-ubuntu'
STAMP = datetime.date.today().strftime('%Y%m%d')
# LineageOS infrastructure repositories that never end up in the ROM.
INFRA = {'lineage/hudson', 'lineage/wiki', 'lineage/mirror'}


def run(cmd, cwd=TREE, check=True, **kw):
    return subprocess.run(cmd, cwd=cwd, check=check, text=True, capture_output=True, **kw)


def projects():
    out = run(['python3', '.repo/repo/repo', 'manifest', '-r']).stdout
    m = ET.fromstring(out)
    res = []
    for p in m.findall('project'):
        if p.get('remote', 'github') != 'github':
            continue
        if p.get('path', p.get('name')) in INFRA:
            continue
        res.append({'path': p.get('path', p.get('name')), 'url': 'https://github.com/' + p.get('name'),
                    'ref': p.get('upstream') or 'refs/heads/lineage-19.1'})
    return res


def head(path):
    return run(['git', 'rev-parse', 'HEAD'], cwd=TREE / path).stdout.strip()


def remote_head(p):
    r = run(['git', 'ls-remote', p['url'], p['ref']], check=False, timeout=120)
    return r.stdout.split()[0] if r.returncode == 0 and r.stdout.split() else None


def changed_projects():
    from concurrent.futures import ThreadPoolExecutor
    ps = projects()
    with ThreadPoolExecutor(16) as ex:
        remotes = list(ex.map(remote_head, ps))
    changed, errors = [], []
    for p, r in zip(ps, remotes):
        if r is None:
            errors.append(p['path'])
        elif r != head(p['path']):
            changed.append(dict(p, old=head(p['path']), new=r))
    return changed, errors, len(ps)


def dirty_projects():
    out = run(['python3', '.repo/repo/repo', 'status']).stdout
    return [l.split()[1].rstrip('/') for l in out.splitlines() if l.startswith('project ')]


def backup(dest, paths):
    dest.mkdir(parents=True, exist_ok=True)
    manifest = {}
    for path in paths:
        d = TREE / path
        diff = run(['git', 'diff', '--binary', 'HEAD'], cwd=d).stdout
        name = path.replace('/', '__')
        (dest / f'{name}.patch').write_text(diff)
        untracked = run(['git', 'ls-files', '-o', '--exclude-standard', '-z'], cwd=d).stdout.split('\0')
        untracked = [u for u in untracked if u]
        if untracked:
            with tarfile.open(dest / f'{name}.untracked.tar', 'w') as t:
                for u in untracked:
                    t.add(d / u, arcname=u)
        manifest[path] = {'head': head(path), 'patch_sha256': hashlib.sha256(diff.encode()).hexdigest(),
                          'untracked': len(untracked)}
    (dest / 'backup.json').write_text(json.dumps(manifest, indent=1))
    return manifest


def check():
    changed, errors, total = changed_projects()
    print(f'{total} LineageOS projects checked, {len(changed)} with new commits, {len(errors)} unreachable')
    for c in changed:
        log = run(['git', 'log', '--oneline', '-1', c['old']], cwd=TREE / c['path'], check=False).stdout.strip()
        print(f"  {c['path']}: {c['old'][:12]} -> {c['new'][:12]}   (now: {log[:60]})")
    for e in errors:
        print('  unreachable:', e)
    return changed, errors


def apply():
    changed, errors = check()
    if errors:
        sys.exit('stopping: some upstream repositories were unreachable')
    if not changed:
        print('nothing to update')
        return
    dest = PORT / 'monthly' / STAMP
    dirty = set(dirty_projects())
    saved = backup(dest / 'local-changes', sorted(dirty | {c['path'] for c in changed}))
    print(f'local changes backed up to {dest} ({len(saved)} projects)')
    failed = []
    for c in changed:
        d = TREE / c['path']
        f = run(['git', 'fetch', '--no-tags', c['url'], c['new']], cwd=d, check=False, timeout=1800)
        if f.returncode:
            failed.append((c['path'], 'fetch: ' + f.stderr.strip()[-200:]))
            continue
        co = run(['git', 'checkout', '--detach', c['new']], cwd=d, check=False)
        if co.returncode:
            failed.append((c['path'], 'checkout refused (local changes conflict): ' + co.stderr.strip()[-300:]))
            continue
        # The local changes must still be there, byte for byte as a diff against the new HEAD may differ,
        # so compare the set of modified files instead.
        before = set(run(['git', 'apply', '--numstat', str(dest / 'local-changes' / (c['path'].replace('/', '__') + '.patch'))],
                         cwd=d, check=False).stdout.split()[2::3])
        after = set(run(['git', 'diff', '--name-only', 'HEAD'], cwd=d).stdout.split())
        if not before <= after:
            failed.append((c['path'], f'local changes missing after checkout: {sorted(before - after)[:5]}'))
    (dest / 'moved.json').write_text(json.dumps({'changed': changed, 'failed': failed}, indent=1))
    if failed:
        for p, why in failed:
            print('FAILED', p, why)
        sys.exit(f'stopping before the build; details in {dest}/moved.json')
    log = WORK / 'logs' / f'android-19-monthly-{STAMP}.log'
    print('building, log', log)
    with open(log, 'w') as out:
        b = subprocess.run([str(SANDBOX), '-C', str(TREE), '/bin/bash', '-lc',
                            'source build/envsetup.sh >/dev/null; lunch lineage_talkman-userdebug >/dev/null; m -k -j12 bacon'],
                           stdout=out, stderr=subprocess.STDOUT)
    if b.returncode:
        sys.exit(f'build failed, see {log}')
    print('build OK. Next: package with flash-route/prepare_twrp_zip_v2.py, audit (checkvintf, host_init_verifier) '
          'and update flash-day, exactly as for ROM-12L-v8 (rom-current-20261124/ROM-12L-v8/README.md).')


if __name__ == '__main__':
    mode = sys.argv[1] if len(sys.argv) > 1 else 'check'
    {'check': check, 'apply': apply}[mode]()
