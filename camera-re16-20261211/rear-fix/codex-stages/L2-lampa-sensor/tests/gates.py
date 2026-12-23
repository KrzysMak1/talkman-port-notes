from pathlib import Path
w=Path(__file__).resolve().parents[5]
s=w/'android-19/kernel/mmo/msm8994/drivers/media/platform/msm/camera_v2/sensor'
c=w/'android-19/device/msft/talkman/camera'
win=(s/'flash/hill_win.c').read_text()
hal=(c/'QCamera2/HAL/QCamera2HWI.cpp').read_text()
setup=(c/'sensors/hill_flash/talkman-hill-setup.sh').read_text()
assert 'module_param_cb(hill_win_fire_sensor,' in win,'no session-gated bench path'
assert 'get flashesensor 0' in setup and setup.index('get flashesensor 0')<setup.index('get hillstage 1')
assert hal.index('re16.flashesensor')<hal.index('/* F9 (pkt 22)') and 'hill_sensor_arm' in hal
assert '(sensor ? TALKMAN_HILL_HOLD_MS : ms) + 4' in win,'thermal budget must cover the armed window'
print('PASS bench, setup and HAL gates')
