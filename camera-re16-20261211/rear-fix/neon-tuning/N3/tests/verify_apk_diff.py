#!/usr/bin/env python3
"""Verify that Aparat-Lumia-9663-n3.apk differs from Aparat-Lumia-9662-e8.apk
ONLY in versionCode/versionName and JPEG default quality 90 -> 95 (resources + DEX).
"""
import difflib
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

APP = Path('$WORK/lumia-camera-app')
AAPT2 = APP / 'sdk/build-tools/36.0.0/aapt2'
DEXDUMP = APP / 'sdk/build-tools/36.0.0/dexdump'


def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True, encoding='utf-8', errors='replace', check=True)
    return r.stdout


def find_pref_photo_xml(apk_path: Path) -> str:
    """Locate compiled res/xml/preferences_sub_photo.xml (may be resource-optimized path like res/n9.xml)."""
    out = run([str(AAPT2), 'dump', 'resources', str(apk_path)])
    in_block = False
    for line in out.splitlines():
        if 'xml/preferences_sub_photo' in line:
            in_block = True
            continue
        if in_block:
            if 'file)' in line or '(file)' in line:
                # e.g. "(file) res/n9.xml type=XML"
                for tok in line.split():
                    if tok.startswith('res/') and tok.endswith('.xml'):
                        return tok
            if line.strip().startswith('resource '):
                in_block = False
    raise RuntimeError(f'Could not locate preferences_sub_photo XML path in {apk_path}')


def main():
    ap_e8 = Path(sys.argv[1]) if len(sys.argv) > 1 else APP / 'Aparat-Lumia-9662-e8.apk'
    ap_n3 = Path(sys.argv[2]) if len(sys.argv) > 2 else APP / 'Aparat-Lumia-9663-n3.apk'

    # 1. ZIP entry diff
    with zipfile.ZipFile(ap_e8) as z1, zipfile.ZipFile(ap_n3) as z2:
        m1 = {i.filename: (i.CRC, i.file_size) for i in z1.infolist()}
        m2 = {i.filename: (i.CRC, i.file_size) for i in z2.infolist()}

    only1 = sorted(set(m1) - set(m2))
    only2 = sorted(set(m2) - set(m1))
    changed = sorted(k for k in (set(m1) & set(m2)) if m1[k] != m2[k])

    print(f'ZIP entries: e8={len(m1)}, n3={len(m2)}')
    assert not only1 and not only2, f'Unexpected added/removed entries: {only1} / {only2}'

    pref_xml_e8 = find_pref_photo_xml(ap_e8)
    pref_xml_n3 = find_pref_photo_xml(ap_n3)
    assert pref_xml_e8 == pref_xml_n3, f'Resource path mismatch: {pref_xml_e8} vs {pref_xml_n3}'
    print(f'preferences_sub_photo compiled path: {pref_xml_n3}')
    print(f'Changed ZIP entries ({len(changed)}): {changed}')

    # Allowed changed files in APK: AndroidManifest.xml, preferences_sub_photo compiled XML,
    # classes*.dex, ART baseline profile (embeds classes.dex CRC), and META-INF signature files.
    allowed_exact = {
        'AndroidManifest.xml',
        pref_xml_n3,
        'assets/dexopt/baseline.prof',
        'META-INF/MANIFEST.MF',
        'META-INF/LUMIA-CA.SF',
        'META-INF/LUMIA-CA.RSA',
    }
    for k in changed:
        ok = (k in allowed_exact) or (k.startswith('classes') and k.endswith('.dex'))
        assert ok, f'Unexpected changed APK entry: {k}'

    # 2. AndroidManifest.xml diff
    man_e8 = run([str(AAPT2), 'dump', 'xmltree', str(ap_e8), '--file', 'AndroidManifest.xml']).splitlines()
    man_n3 = run([str(AAPT2), 'dump', 'xmltree', str(ap_n3), '--file', 'AndroidManifest.xml']).splitlines()
    man_diff = [l for l in difflib.unified_diff(man_e8, man_n3, fromfile='e8/AndroidManifest.xml', tofile='n3/AndroidManifest.xml', lineterm='')]
    print('\n=== AndroidManifest.xml diff ===')
    print('\n'.join(man_diff))
    man_changes = [l for l in man_diff if (l.startswith('+') or l.startswith('-')) and not l.startswith('+++') and not l.startswith('---')]
    assert len(man_changes) == 4, f'Expected exactly 4 changed lines in manifest, got {len(man_changes)}'
    assert any('0x25be' in l or '9662' in l for l in man_changes if l.startswith('-'))
    assert any('0x25bf' in l or '9663' in l for l in man_changes if l.startswith('+'))
    assert any('1.56.2-lumia.46-re16-e8b' in l for l in man_changes if l.startswith('-'))
    assert any('1.56.2-lumia.47-re16-n3' in l for l in man_changes if l.startswith('+'))

    # 3. preferences_sub_photo.xml diff
    xml_e8 = run([str(AAPT2), 'dump', 'xmltree', str(ap_e8), '--file', pref_xml_n3]).splitlines()
    xml_n3 = run([str(AAPT2), 'dump', 'xmltree', str(ap_n3), '--file', pref_xml_n3]).splitlines()
    xml_diff = [l for l in difflib.unified_diff(xml_e8, xml_n3, fromfile='e8/' + pref_xml_n3, tofile='n3/' + pref_xml_n3, lineterm='')]
    print(f'\n=== {pref_xml_n3} (preferences_sub_photo.xml) diff ===')
    print('\n'.join(xml_diff))
    xml_changes = [l for l in xml_diff if (l.startswith('+') or l.startswith('-')) and not l.startswith('+++') and not l.startswith('---')]
    assert len(xml_changes) == 2, f'Expected exactly 2 changed lines in preferences_sub_photo.xml, got {len(xml_changes)}'
    assert 'defaultValue' in xml_changes[0] and xml_changes[0].rstrip().endswith('=90')
    assert 'defaultValue' in xml_changes[1] and xml_changes[1].rstrip().endswith('=95')

    # Confirm defaultValue=95 sits under preference_quality
    found_quality = False
    for idx, line in enumerate(xml_n3):
        if 'preference_quality' in line and 'key(' in line:
            window = '\n'.join(xml_n3[idx:idx+8])
            if 'defaultValue' in window and '=95' in window:
                found_quality = True
                break
    assert found_quality, 'Did not find defaultValue=95 under preference_quality in compiled XML'

    # 4. DEX disassembly diff (all changed classes*.dex)
    changed_dex = [k for k in changed if k.startswith('classes') and k.endswith('.dex')]
    assert changed_dex, 'Expected at least one changed classes*.dex'
    with tempfile.TemporaryDirectory() as td:
        td_p = Path(td)
        for dex in changed_dex:
            p1 = td_p / ('e8_' + dex)
            p2 = td_p / ('n3_' + dex)
            with zipfile.ZipFile(ap_e8) as z1, zipfile.ZipFile(ap_n3) as z2:
                p1.write_bytes(z1.read(dex))
                p2.write_bytes(z2.read(dex))
            d1 = run([str(DEXDUMP), '-d', str(p1)]).splitlines()
            d2 = run([str(DEXDUMP), '-d', str(p2)]).splitlines()

            # Parse into per-method chunks keyed by "|[addr] full.Class.method:sig"
            import re
            hdr_re = re.compile(r'\|\[[0-9a-f]+\]\s+(.+)$')
            insn_re = re.compile(r'\|([0-9a-f]{4}:\s+.*)$')
            idx_re = re.compile(r'(string|type|field|method|proto)@[0-9a-f]+')

            def split_methods(lines):
                methods = {}
                cur_m = None
                buf = []
                for l in lines:
                    mh = hdr_re.search(l)
                    if mh:
                        if cur_m is not None:
                            methods[cur_m] = buf
                        cur_m = mh.group(1).strip()
                        buf = []
                    elif cur_m is not None:
                        mi = insn_re.search(l)
                        if mi:
                            buf.append(idx_re.sub(r'\1@IDX', mi.group(1).strip()))
                        elif l.startswith('Class #') or l.startswith('    #'):
                            methods[cur_m] = buf
                            cur_m = None
                            buf = []
                if cur_m is not None:
                    methods[cur_m] = buf
                return methods

            m_e8 = split_methods(d1)
            m_n3 = split_methods(d2)
            assert len(m_n3) > 10000, f'Parser sanity check failed: only {len(m_n3)} methods'
            assert set(m_e8.keys()) == set(m_n3.keys()), f'Method set changed in {dex}'
            diff_methods = [k for k in sorted(m_e8.keys()) if m_e8[k] != m_n3[k]]
            print(f'\n=== DEX {dex}: {len(m_n3)} methods inspected, {len(diff_methods)} changed ===')
            for k in diff_methods:
                print(f'  {k}')
                for dl in difflib.unified_diff(m_e8[k], m_n3[k], fromfile='e8', tofile='n3', lineterm=''):
                    print('    ' + dl)

            expected = {
                'net.sourceforge.opencamera.MyApplicationInterface.getSaveImageQualityPref:()I',
                'net.sourceforge.opencamera.cameracontroller.Camera2Settings.<init>:(Lnet/sourceforge/opencamera/cameracontroller/CameraController2;)V',
            }
            assert set(diff_methods) == expected, f'Unexpected changed methods in {dex}: {diff_methods}'
            print(f'Verified EXACT 2 changed methods in {dex}: {sorted(diff_methods)}')

    print('\nPASS: APK diff verified (ONLY version 9662->9663 and JPEG default quality 90->95 in resources + DEX).')


if __name__ == '__main__':
    main()
