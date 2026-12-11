Task: FRONT CAMERA COLOUR AS IN WINDOWS (Ducati 0x2140 module). Output directory: <out>.

External hint: giannoccarol camera-sensors/front-tuning/README.md in camera-community-refs-20261204. It uses colour matrices from the Windows calibration 0A214000.dcc (sets swarc/hwqc) inside a donor chromatix. The 950 XL front is called VS6955 there, but its DCC 0A214000 is model 0x2140, like our front [INFERRED, verify].

1. Confirm from OUR local 0A214000.dcc and Windows front driver/DFC that our module and calibration are the same.
2. Decode the front CCM/WB/black-level blocks from our DCC, using the project decoders (camera-re-20261129/r01/decode.py).
3. Compare them with the chromatix our front currently uses on v21, and with winfrontgain/winfrontface (earlier rounds).
4. Implement Windows front colour (CCM per illuminant, WB, black level) behind persist.camera.talkman.winfrontcolour, default off. Byte-check it against the Windows data.
5. Stay compatible with re8 colour3 (windows_color/) and the front gain/face patches.
6. Deliver offline tests and a phone A/B plan: grey card and skin tones under daylight, tungsten and fluorescent light.
