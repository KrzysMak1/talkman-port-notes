from pathlib import Path
w=Path(__file__).resolve().parents[1]
c=w.parents[3]/'android-19/device/msft/talkman/camera'
h=c/'QCamera2/HAL3'
j=w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
assert 'zslAppState' in (h/'QCamera3VendorTags.cpp').read_text(), 'HAL nie oferuje stanu ZSL dla jawnego RAW'
assert 'QCAMERA3_LUMIA_ZSL_TRIGGER_TIME' in (h/'QCamera3HWI.cpp').read_text().split('available_request_keys.appendArray')[1].split('staticInfo.update')[0]
assert 'zslAppState' in (j/'cameracontroller/CameraController2.java').read_text()
assert 'zslTriggerTime' in (j/'cameracontroller/CameraController2.java').read_text()
assert 'RE16_ZSL_APP' in (c/'windows_arc/talkman_icarosd.c').read_text()
assert '9666' in (j.parents[3]/'AndroidManifest.xml').read_text()
print("PASS HAL/APK/ARC contract")
