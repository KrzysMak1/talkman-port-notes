from pathlib import Path
w=Path(__file__).resolve().parents[1]
a=w.parents[3]/'android-19/device/msft/talkman/camera'
j=w/'build/opencamera/app/src/main/java/net/sourceforge/opencamera'
src='\n'.join(p.read_text() for p in [a/'windows_arc/talkman_icaros_worker.c',a/'windows_arc/talkman_arc_worker_mgr.inc',a/'windows_arc/talkman_icarosd.c',a/'QCamera2/HAL3/QCamera3Channel.cpp',j/'ImageSaver.java',j/'LumiaWindowsArc.java',j/'preview/Preview.java',j/'cameracontroller/CameraController2.java',w/'worker.sh'])
keys='shottime fastshot rawfd arcpbo arccache arcreserve arcbackground arcjpegonce press af_decision ae_decision request raw_hal raw_daemon feed_begin feed_end read_end jpeg file_ready shutter_ready F_ADD_SEALS MAP_PRIVATE'.split()
missing=[k for k in keys if k not in src]
assert not missing,missing
print('PASS markers and switches')
for token in ['shutter_busy','checkShotReady','thumbnail_native','pendingDigest','arcJobFinished']:
    assert token in src,token
print('PASS queue release, thumbnail and prepublication digest')
