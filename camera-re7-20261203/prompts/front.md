Task: FRONT CAMERA FACE PROCESSING. Output directory: $WORK/camera-re7-20261203/front/
Allowed source areas: android-19/device/msft/talkman/camera/windows_aec/ (face metering inputs only). Do NOT touch others.
Read first: camera-re5-20261130/sections/front.md (front Ducati SMIA 0x2140, face fields passed to automation, possible local tones/Clarity), existing face3a (persist.debug.lumia.face3a, R07 CalculateFaceWeights).
Reverse what Windows does with faces on the front camera (AEC/AWB face weights, face-priority exposure, any local tone/Clarity/beauty step in Icaros or MFT for front captures), reproduce in Unicorn, compare with the port's face3a, and implement the missing part behind `persist.camera.talkman.winfrontface=1`, default off.
