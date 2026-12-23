#!/usr/bin/env python3
"""W13, review items 5 and 6: fixed copies of the W10 and W12 deploy packages.
W12 gets the platform fingerprint check before replacing precompiled_sepolicy.
W10 gets the single remote-shell transaction of W12 instead of one mv per file.
The original stage directories are not touched; payloads are copied unchanged."""
import shutil
from pathlib import Path
here = Path(__file__).resolve().parent
stages = here.parent
engine = (stages / 'W12-czas-zdjecia/deploy/deploy.sh').read_text()


def sub(s, a, b, n=1):
    assert s.count(a) == n, (a, s.count(a))
    return s.replace(a, b)


def package(name, source):
    out = here / 'deploy-poprawione' / name
    if out.exists():
        shutil.rmtree(out)
    shutil.copytree(stages / source / 'deploy', out, ignore=shutil.ignore_patterns('phone-backup', 'deploy.sh'))
    return out


# W12 + platform check, directly after the dependency check.
platform = (stages / 'W9-czas-analyzer/deploy/deploy.sh').read_text()
start = platform.index('# W11: W9 must match the installed platform')
block = platform[start:platform.index('\nEOF\n', start) + 5]
block = sub(block, '# W11: W9 must match the installed platform AND its precompiled fingerprints.',
            '# W13 review 5: this package replaces precompiled_sepolicy, so the installed\n'
            '# platform and its fingerprints must be the ones the policy was built against.')
s = sub(engine, 'done < prereq.sha256\n', 'done < prereq.sha256\n' + block)
(package('W12', 'W12-czas-zdjecia') / 'deploy.sh').write_text(s)

# W10 on the W12 transaction.
s = sub(engine, '# Dla Opusa po W11.', '# W13 review 6: W10 jako jedna transakcja. Dla Opusa po W9.')
a = s.index('files=(')
s = s[:a] + 'files=(vendor/lib/hw/camera.msm8992.so vendor/bin/talkman-icarosd)' + s[s.index('\n', a):]
s = sub(s, 'apk=Aparat-Lumia-9668-w12.apk\noldapk=Aparat-Lumia-9667-w11.apk',
        'apk=Aparat-Lumia-9666-w10.apk\noldapk=Aparat-Lumia-9665-w7.apk')
s = sub(s, '[[ $(wc -l < prereq.sha256) == 7 ]]', '[[ $(wc -l < prereq.sha256) == 11 ]]')
s = sub(s, 'Nieprawidłowa baza W11', 'Nieprawidłowa baza W9')
for a_, b_ in (('.w12.new', '.w10.new'), ('.w12.old', '.w10.old'), ('lumia-w12-$$', 'lumia-w10-$$'),
               ('echo "W12 ${1:-deploy} OK', 'echo "W10 ${1:-deploy} OK')):
    s = sub(s, a_, b_, s.count(a_))
a = s.index('echo "Po zmianie polityki')
s = s[:a] + s[s.index('\n', a) + 1:]
(package('W10', 'W10-zsl-aplikacja') / 'deploy.sh').write_text(s)
