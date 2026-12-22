"""Compare the real provider with the Windows ARM dispatcher and the pre-F5 provider."""
from pathlib import Path
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

STAGE = Path(__file__).resolve().parents[1]
WORK = STAGE.parents[3]
REAR = STAGE.parents[1]
sys.path.insert(0, str(REAR / 'codex-p1/tests'))
from test_cpp_abi import providers, verify_asf, verify_wnr

VENDOR = Path('android-19/vendor/msft/talkman')
V = WORK / VENDOR
OUT = WORK / 'android-19/out/target/product/talkman'
DEVICE = WORK / 'android-19/device/msft/talkman'
P = 'persist.vendor.camera.talkman.re16.'
KEY = P + 'cpproles'
LEGACY = {'persist.camera.talkman.' + name: '2' for name in ('winasf', 'winwnr')}
ON = {KEY: '1'}
FIVE = ('video_ihdr_4k', 'hfr_120', 'snapshot_night', 'liveshot_video_ihdr', 'liveshot_video_ihdr_4k')
ROWS = ((0x13f4, 0x9b0, 0x9b0), (0x6fc0, 0xe0, 0xe0))


def expected(raw, win, disabled=()):
    block = bytearray(raw)
    for (offset, stride, count), flag in zip(ROWS, ('NO_ASF', 'NO_WNR')):
        if flag in disabled:
            block[offset - 4] = 0
            continue
        for i in range(6):
            pos = offset + stride * i
            block[pos:pos + count] = win[pos:pos + count]
    return bytes(block)


def routes():
    xml = DEVICE / 'camera/mot_imx230_chromatix.xml'
    for partition in ('system', 'vendor'):
        assert (OUT / partition / 'etc/camera' / xml.name).read_bytes() == xml.read_bytes()
    root = ET.parse(xml)
    for mode, roles in [('4', dict.fromkeys(('Preview', 'Snapshot', 'Video', 'Liveshot'), 'hfr_120')),
                        ('5', {'Liveshot': 'liveshot_video_ihdr', 'Video': 'video_ihdr'}),
                        ('6', {'Preview': 'video_ihdr_4k', 'Video': 'video_ihdr_4k',
                               'Liveshot': 'liveshot_video_ihdr_4k'})]:
        node = root.find(f'./ResolutionChromatixInfo/ChromatixName[@sensor_resolution_index="{mode}"]')
        for stream, role in roles.items():
            assert node.findtext('CPP' + stream) == 'mot_imx230_cpp_' + role
    night = root.find('./CommonChromatixInfo/ChromatixName[@special_mode_mask="SCENE_NIGHT"]')
    assert night.findtext('CPPSnapshot') == 'mot_imx230_cpp_snapshot_night'
    for name in ('system.prop', 'vendor.prop'):
        assert KEY not in (DEVICE / name).read_text()
    print('PASS system/vendor XML, modes 4/5/6 and SCENE_NIGHT, default off')


def build(tmp, role, front, old):
    sensor = 'ov5693' if front else 'mot_imx230'
    donor = 'snapshot' if role == 'fullres_vf' else role
    blob = V / f'proprietary/vendor/lib/libchromatix_{sensor}_cpp_{donor}.so'
    video = int(not role.startswith(('snapshot', 'liveshot')))
    src = STAGE / 'orig' / VENDOR if old else V
    exe = tmp / ('before' if old else 'after')
    subprocess.run(['gcc', '-std=c11', '-O2', '-Wall', '-Wextra', '-Werror', '-pthread',
                    '-I', REAR / 'af/tests/stubs', '-I', V, f'-DTALKMAN_CPP_VIDEO={video}',
                    f'-DTALKMAN_CPP_NAME="{role}"', f'-DTALKMAN_CPP_FRONT={int(front)}',
                    f'-DTALKMAN_CPP_FILE="{blob}"', src / 'talkman_cpp_chromatix.c',
                    V / 'talkman_cpp_chromatix_data.S', STAGE / 'tests/provider.c', '-o', exe], check=True)

    def run(props):
        p = subprocess.run([exe], env=props, capture_output=True, check=True)
        assert len(p.stdout) == 0x884c
        return p.stdout, p.stderr.decode().strip()
    return run


def check(tmp, role, raw, win, front=False):
    before, after = [build(tmp, role, front, old) for old in (True, False)]
    selected = not front and role in FIVE
    for props in ({}, LEGACY, {P+'cpp': '1', **LEGACY}, {P+'cppext': '1'}, {P+'cppext': '2'},
                  {P+'frontasf': '1', P+'frontcpp': '1'}):
        original = before(props)
        for setting in (None, '0', '2', '10', 'true', '1'):
            trial = props if setting is None else {**props, KEY: setting}
            block, log = after(trial)
            if selected and setting == '1':
                target = expected(raw, win)
                diff = sum(a != b for a, b in zip(block, target))
                assert not diff, (role, trial, diff, 'bytes differ from Windows rows + donor')
                assert log == f'TALKMAN_CPP_PROFILE {role} re16Asf=1 re16Wnr=1 cpproles=1 trigger=windows', log
            else:
                assert (block, log) == original, (role, trial)
    if selected:
        for flags in ({'NO_ASF': '1'}, {'NO_WNR': '1'}, {'NO_ASF': '1', 'NO_WNR': '1'}):
            block, log = after({**LEGACY, **ON, **flags})
            assert block == expected(raw, win, flags)
            if len(flags) == 2:
                assert not log
            else:
                assert f"re16Asf={int('NO_ASF' not in flags)} re16Wnr={int('NO_WNR' not in flags)}" in log
        block, log = after(ON)
        old = before({P+'cppext': '2'})[0]
        delta = [i for i, (x, y) in enumerate(zip(old, block)) if x != y]
        assert all(0x13f4 <= i < 0x4e14 and (i-0x13f4) % 0x9b0 >= 0x9a8 for i in delta)
        print('P4 vs F5', role, len(delta), 'bytes')
        print('PASS', log, 'changed=', sum(x != y for x, y in zip(block, raw)),
              'outside rows vs PE=', sum(x != y for x, y in zip(block, win)))
    else:
        print('PASS unchanged', 'front' if front else 'rear', role)


if __name__ == '__main__':
    routes()
    win, donors = providers()
    with tempfile.TemporaryDirectory() as tmp:
        for role in (*FIVE, *sorted(donors.keys() - set(FIVE))):
            check(Path(tmp), role, donors[role], win)
        for role in ('preview', 'video', 'snapshot', 'liveshot'):
            check(Path(tmp), role, None, win, front=True)
    verify_asf(win)
    verify_wnr(win)
