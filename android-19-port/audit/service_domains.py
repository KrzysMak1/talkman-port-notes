#!/usr/bin/env python3
"""Static check of every init service in the flashed images (no phone needed).

For each service in the installed .rc files: does the executable exist in the image (following symlinks),
what SELinux label it carries, and does the compiled policy have a transition init -> domain for it
(Android 12 init refuses to start such a service when enforcing; permissive only logs).

Usage: service_domains.py <ROM-dir with reference/{system,vendor}.raw.img> <out product dir> [report.md]
"""
import collections
import pathlib
import re
import subprocess
import sys

rom = pathlib.Path(sys.argv[1]); prod = pathlib.Path(sys.argv[2])
report = pathlib.Path(sys.argv[3]) if len(sys.argv) > 3 else None
IMG = {'system': rom / 'reference/system.raw.img', 'vendor': rom / 'reference/vendor.raw.img'}

# ---- 1. services from installed rc files (same content as in the images) ----
# Order as init loads them: hw/*.rc (init.rc imports), then /system, /system_ext, /product, /odm,
# /vendor etc/init, and APEX configs last. A later duplicate is ignored unless it says `override`.
def ordered_rcs():
    seq = []
    seq += sorted((prod / 'system/etc/init/hw').glob('*.rc'))
    seq += sorted((prod / 'vendor/etc/init/hw').glob('*.rc'))
    for r in ['system/etc/init', 'system/system_ext/etc/init', 'system/product/etc/init', 'odm/etc/init',
              'ramdisk/odm/etc/init', 'vendor/etc/init']:
        d = prod / r
        if d.is_dir():
            seq += sorted(p for p in d.glob('*.rc'))
    seq += sorted((prod / 'system/apex').glob('*/etc/*.rc'))
    return seq

rcs = ordered_rcs()
services = {}
ignored = []
for rc in rcs:
    cur = None
    for raw in rc.read_text(errors='replace').splitlines():
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        if re.match(r'^(service|on|import)\s', line):
            if cur is not None:
                _finish(cur) if False else None
            cur = None
        m = re.match(r'^service\s+(\S+)\s+(\S+)(.*)$', line)
        if m:
            cur = {'name': m.group(1), 'path': m.group(2), 'seclabel': None, 'rc': str(rc),
                   'disabled': False, 'override': False, 'updatable': False}
            pending = services.get(cur['name'])
            cur['_prev'] = pending
            services.setdefault('__pending__', []).append(cur)
            continue
        if cur is not None:
            w = line.split()
            if w[0] == 'seclabel' and len(w) > 1:
                cur['seclabel'] = w[1]
            elif w[0] in ('disabled', 'override', 'updatable'):
                cur[w[0]] = True
    for s in services.pop('__pending__', []):
        prev = services.get(s['name'])
        if prev is None or s['override']:
            services[s['name']] = s
        else:
            ignored.append((s['name'], s['rc']))

# ---- 2. image lookups with debugfs ----
def image_for(path):
    if path.startswith('/vendor/'):
        return 'vendor', path[len('/vendor'):]
    if path.startswith('/system_ext/'):
        return 'system', '/system' + path
    if path.startswith('/product/'):
        return 'system', '/system' + path
    if path.startswith('/apex/'):
        return 'system', '/system' + path  # flattened APEX
    if path.startswith('/odm/'):
        return 'vendor', '/odm' + path[len('/odm'):]  # not a partition here; reported if missing
    return 'system', path

def debugfs(img, cmds):
    script = '\n'.join(cmds) + '\n'
    r = subprocess.run(['debugfs', '-f', '-', str(IMG[img])], input=script, capture_output=True, text=True)
    return r.stdout + r.stderr

def lookup(path, depth=0):
    img, ip = image_for(path)
    out = debugfs(img, [f'stat "{ip}"', f'ea_get "{ip}" security.selinux'])
    if 'File not found' in out or 'not found by ext2_lookup' in out:
        return None, None, path
    m = re.search(r'Fast link dest: "([^"]+)"', out) or re.search(r'Fast link dest: (\S+)', out)
    if 'Type: symlink' in out and depth < 8:
        dest = m.group(1) if m else None
        if dest is None:
            return 'symlink(?)', None, path
        if not dest.startswith('/'):
            dest = str(pathlib.PurePosixPath(path).parent / dest)
        return lookup(dest, depth + 1)
    lab = re.search(r'security\.selinux \(\d+\) = "([^"\\]+)', out)
    return 'file', (lab.group(1) if lab else None), path

# ---- 3. policy: type transitions from init and declared types ----
cils = [prod / 'system/etc/selinux/plat_sepolicy.cil', *sorted((prod / 'system/etc/selinux/mapping').glob('*.cil')),
        *sorted((prod / 'system/system_ext/etc/selinux').glob('*.cil')), *sorted((prod / 'system/product/etc/selinux').glob('*.cil')),
        prod / 'vendor/etc/selinux/plat_pub_versioned.cil', prod / 'vendor/etc/selinux/vendor_sepolicy.cil']
norm = lambda t: re.sub(r'_\d+_\d+$', '', t)
trans = collections.defaultdict(set); types = set()
for c in cils:
    if not c.is_file():
        continue
    txt = c.read_text(errors='replace')
    for m in re.finditer(r'\(typetransition\s+(\S+)\s+(\S+)\s+process\s+(\S+)\)', txt):
        if norm(m.group(1)) == 'init':
            trans[norm(m.group(2))].add(norm(m.group(3)))
    for m in re.finditer(r'\((?:type|typeattribute)\s+([^\s()]+)\)', txt):
        types.add(norm(m.group(1)))

# ---- 4. evaluate ----
rows = []
for name, s in sorted(services.items()):
    kind, label, real = lookup(s['path'])
    if kind is None:
        status = 'MISSING-EXEC'
    elif s['seclabel']:
        dom = s['seclabel'].split(':')[2] if s['seclabel'].count(':') >= 2 else s['seclabel']
        status = 'SECLABEL-OK' if dom in types else 'SECLABEL-UNKNOWN-DOMAIN'
    elif not label:
        status = 'NO-LABEL'
    else:
        t = label.split(':')[2]
        status = 'OK' if trans.get(t) else 'NO-TRANSITION'
    rows.append((status, name, s, label, real))

order = ['MISSING-EXEC', 'SECLABEL-UNKNOWN-DOMAIN', 'NO-LABEL', 'NO-TRANSITION', 'SECLABEL-OK', 'OK']
count = collections.Counter(r[0] for r in rows)
lines = [f'# Usługi init i domeny SELinux ({rom.name})', '', f'Usług: {len(rows)}. ' +
         ', '.join(f'{k}: {count.get(k, 0)}' for k in order), '']
for st in order[:4]:
    sel = [r for r in rows if r[0] == st]
    if not sel:
        continue
    lines += [f'## {st} ({len(sel)})', '', '| Usługa | Plik | Etykieta | rc | wyłączona |', '| --- | --- | --- | --- | --- |']
    for _, name, s, label, real in sel:
        lines.append(f"| `{name}` | `{s['path']}`{' → `'+real+'`' if real != s['path'] else ''} | `{label}` | "
                     f"`{s['rc'].split('/etc/init/')[-1]}` | {'tak' if s['disabled'] else 'nie'} |")
    lines.append('')
text = '\n'.join(lines)
print(text)
if report:
    report.write_text(text)
