# Active continuation state, 28 Oct2026

Root is sole USB operator. Never spawn subagents. Serial <SERIAL>, root ADB.
User authorizes system changes/flashing, preserve userdata/GPT/bootloader/recovery.
Phone boot remains#15, bootID1ac15d71-11e7-43e7-ae2c-9c1250575a14 (~9h stable).

Installed: source-built long-exposure module6256B at/vendor/lib/libmmcamera_mot_imx230_longexp.so; short libmmcamera_mot_imx230.so is a symlink to it. Preserved original current rear library at libmmcamera_mot_imx230_clark.so SHAed19614098936486bbe9320d74a12956580f0dd52614e95abf557eecd3301ca4.
Property persist.camera.talkman.longexp=1. Long exposures0.8/1/2/4s and return10ms passed full21MP JPEG decode and sameboot. Source-built4s passed again (test longexp-source-4000ms-oct28). Actual4s callback~4.45s; EXIF still incorrectly66.67ms. Source integrated at camera/sensors/imx230_long_exposure; product module + symlink; vendor copy rule original->clark. Default-enabled with rollback property0. AF/OIS not altered by wrapper. OIS runtime mode temporarily0 during long tests; original value2 saved in long-exposure-candidate/runtime-before.json; restore it after tests if keeping prior session state.

Manual RGB WB null-callback crash fixed in live/source vendor stats libSHA909282cbcc2b6565859bf10eff7f839f318c0f3b589d05d675976241f7860cc1. Four-byte patch13d66 removes only unsupported derived-CCT callback, sets CCTunknown0, keeps real manual RGBcache->ISP path. Both front5MP and rear21MP passed, distinct RGBsets change actual image, returnauto passes. Source QCameraStream.cpp releaseBuffs now guards missing mStreamInfo and nulls freedbuffers. Default-off AWBdiagnostic uses persist.camera.talkman.aecdiag (currently0). Manual CCT Kelvin path still NULL/unsupported, do not testblindly.

Front DPCM test property1: full5MP snapshot actually selectedmode4, correctrealimage + normalrowlayout, noCSIcrash. Source defaultstill0. First video test failed solely because CamcorderProfile id1 absent. NEW source media_profiles.xml andV1_0 now addid1 low/high/480p/720p/1080p at30fps with original rear unchanged. Correct live/vendor/etc/media_profiles_V1_0.xml installed viafront-video-profiles-final-oct28-install. Earlier incorrect iteration front-video-profiles-oct28-install installed unchangedxml plus extraunused/vendor/etc/media_profiles.xml; canremove extra onlyaftercheckingmanifest existedFalse and knownhash.
Active tool tests front-dpcm-1080p-profile-fixed-oct28 then720p; script setsdpcm1 andFINALLY restoresprevious0 +restartcamera. Wait for toolcell returned before another USBtest/mutation. Need check realffprobe rate/full decode andmode selection, not profilelabels. Ifsuccessful enabledefaultDPCMsource1 afteradditionalregression; installsourcebuiltDucati, actualframes, thenfullROMv2.

Built VALIDcheckpoint $PROJECT/archiwum/aparat/wyniki/camera-features-20261028 containsv1 ROM(no long-exposure or newfrontprofiles):740524535B SHAb647b092e133125969c3655cc74ce52b5ed3cb9cc04caa79b19e0b2a54fcf6aa. Allfourimagefs/ziptransfer/wholefilesignature/partitionauditPASS. Checkpoint866repos7patches +512vendorfiles archive120MB readbackSHAverified. DiagnosticAPK excluded fromtarget-files. KernelDTBpin exactde5aa62...matcheshardwarebaseline. validate_images.py updated to acceptthisEXACTcompatDTB while preservingoldmmo checks. Firstvalidator attemptfailedoldDTBnamecheck andmissingout/system.img; correctedextractedcanonical4images fromtarget-files towork/image-validation-oct28/input andvalidationPASS. Out/vendor.img209MB is PRE-recoveryembedding; canonicalTFvendor227MB, actualROMuseslatter.

Source now NEWER thanv1; must build/exportNEWcheckpoint folder forfinal integratedlong/front. Do not overwritev1 orclaim itcontainsnewfeatures. Current outbuild oldZIPv1 untilm baconagain. NewbuildwillreusesameOct28filename; v1copyalreadyseparateinoutputs. No flashing neededunlessrequestedtestwholeROM; currentruntimekernel#15oldstable, fullnewboot#16notflashed.

NTFSWindows partition mountedREADONLY at/run/media/<USER>/<VOLUME> MainOSfullbackup readable. Extracted16camera/audioinputs towork/local-resources/extracted/windows-camera-audio; ACDBsbyteidenticalcurrentvendor. OriginalDucatiIQ extracted18subblocks/rev, 28responsepoints+6matrixrows normalizedQ16, unitsresponseunconfirmed, do NOTguessgains; front-stock-iq/inventory.json. Current automaticfrontcolorstillmagenta; manualunity natural. AudioDMIC3 respondstone butveryquiet;16/24bitformatsalignedcorrectly; DEC104(+20dB)physicaltone10x amplitude verified thenRESTORED. Usercannotperformspokenmictestnow; no pendingquestion.

No tests needed fortrivialdocs. Meaningfulremainingregressionafterintegration: rearautoAFfull21MP, returnshort10ms/auto, 4Ksilent/HSR1msmode4 nootherUSBconcurrent. ThennewfullROMbuild, noProbeAPKstaging (quarantined already) andnoGPSuserdatawrites. Preserve all diagnostics, do NOTuninstallProbe beforebackingupitsprivatemediadir(useralso tookmanualphotos). Sourceexport allpatchesandvendorfullarchiveagain onceeditssettle. tools build-host requireescalated. Noapprovalrejection.

INTENTIONAL NORMAL REBOOT completed Oct28: beforeboot1ac15..., uptime34315sec; afterboot8576d395-a630-4ed6-af0a-c6372c26d461, bootcomplete~26sec. NO FLASH. Newfrontprofile wasstillunavailableinappbefore reboot(cache suspected). Active test front-1080p-after-cold-start-oct28 setsDPCM1/FINALLYrestores0. Sourceprofilesid1createdviaadd-front-video-profiles.py; firstscripttailcomparisonfailedbeforeanywrite, finalscriptcorrect. Extraunusedold/vendor/etc/media_profiles.xmlwasremovedaftercheckingitsowncreationmanifestandhash. Onlynew/vendor/etc/media_profiles_V1_0.xml remains. OISparameter nowdefault0afterreboot.

AFTER REBOOT front1080p now recordsrealMP4 (58frames/3.945744sec=14.7fps), proving profilecachewasreasonunavailable. Foundpickerfallback0slowbecauseallstocknominal30modesdeclared29.98/29.99<exact30. SourceDucati nowroundsonly29.97..30to nominal30, leavesalltimingregistersunmodified. Probe nowrequests supportedfixed30range. Bothrebuilt; liveinstalledinfront-fps-cct-guard-oct28-install. Currentactive test front-1080p-fixed30-oct28 then720p+full5MP, dpcm1 withFINALLYrestore0. Needactualcounts/CSIbeforedefaultenable.
AlsoHALCCTguardimplemented: no longeradvertisesKelvinmanualmode and rejectsCCT beforevendorNULLcallback; keepsworkingmanualRGB. setManualWBparamkeysupdatedonlyonsuccess. SourceHALbuiltandinstalledwithnewDucati; manualRGBneedsregressionexpectedfull5MPtest. AllsourcechangesNEWERthanv1checkpoint.

## End of completed Oct28 checkpoint

Latest deliverable: $PROJECT/archiwum/aparat/wyniki/camera-features-20261028-v2/README.md.
ROM740367383B SHA47f9ed6e498527f1bec73435132492fcc5f74dc75e22fc2789504c5f7ceb50e5;
boot9805824B SHA1cae3b6777660d91bf27b0c9cd2fcb205356fd505a6639bf971df8b465cd6685.
All four image/FS/OTA transfer checks PASS, fullfilecryptographicsignature PASS,
module/link/private-original/frontprofiles integration PASS. Source866repos7patches,
complete512filevendor archive readbackverified. All40artifactchecksums generated.
No fullv2flash; currentphonekernel#15withnewcamera libraries/configs installed.
Phonefinalstate JSON hashes match all10camera binaries/profile members fromv2.
The compilednewboot is not claimed tohavebooted. Data/GPT/recoveryfirmwarepreserved.

Front defaultDPCM now1 in SOURCE, phoneoverrideEMPTY usesdefault1. Actualmode6
preview/mode4capture+video, native30timing. Frontfixed1080 short117/3.984144fps29.37;
720114/3.883722fps29.35. Longerfront358/12.004989=29.82fps, medianperiod.033344=29.9904fps,
one gap>50ms. Full5MP manualunity PASSafterfastmode/default.
RegularSnap frontvideo ACTION_VIDEO_CAMERA CAMERA_FACING1 recorded via actualKEYCODE_CAMERA
button:1163frames/38.949289=29.859...fps at1920x1080 +monoAAC48kHz1825frames,
completeffmpegdecodePASS. Newfile/sdcard/DCIM/Camera/VID_20261028_082148.mp4waspreserved.
It stillhasmagenta AUTOcolor; actualspeechlevelsnotvalidated.

RearAFfull21MPafterlong+cold PASS8583806B; rear4Ksilent116frames/3.912311=29.65fpsPASS;
rearHSRafterlongsource PASS(testrear-hsr-after-long-source-oct28), actualnot120.
Source-builtlong4sPASSagain177b6371ca...JPEG. Defaultonlongexp1; preservedclarkoriginalSHAed1961...
CCTguard expectedrejection testPASS,noFatal/daemonPIDunchanged; Kelvinnotrestored.
ManualRGBgainsremainsfunctional.

Fullv2source/export/vendorarchives complete; work/prepare_vendor.py now earlyrefuses
clobbering newerwrapper vendor, no newvendorfilemarker. Do NOTrerunbaselineoverthisstage.
Root $PROJECT/archiwum/aparat/wyniki/LATEST-CAMERA.md pointsatv2; v1olderROMisfrozenseparatelyandlacks4s/frontvideo.
DiagnosticAPK remainsinstalleduserdata to preserveallmanualtestmedia; excludedROMstaging.
No liveUSBscript left after rearpreviewcheck. NormalSnap rearphoto opened withwake1.2sec,
thenwmDismiss1sec,thenexplicitstillCameraFacing0. EarlierfinalcheckfoundDozing/keyguard,
notcamera failure; correctedwakeuporder. Currentboot8576d395-a630-4ed6-af0a-c6372c26d461,
onlyintentionalnormalrebootthisturn, no spontaneousrebootobserved.

Still open: frontautoIQmagenta/genuineNokiaCCM/AWBconversion; trueCCTcalibratedfunction;
correctframeassociatedExiftime+ISO(readactualsensorregs+clockwithkernel/HALsynchronization,
nevercopyrequestedtimeasmeasured); opticalAFaccuracyandOIS efficacy/UI(defaultstandby0);
micHAACgain/stereo/voicetest(usercannotnow); DNGstride+metadata; actual120HSR;
tripleLEDcalibratedsync, burst/ZSL/PureView/RichCapture/LivingImages.
WindowsMainOS remainsread-onlyaccessible; stockDucatiIQ extracted18subblocks/rev,
28LUTtriples+6Q16.16normalizedmatrices, responseunitsnotyetproven.
WindowsGetKelvinWBGains code around0x4338d4..433b56 inreference/windows-camera-core-capstone.txt
interpolatestwosensortablepoints theninvertsresponses andappliesNVMcorrection.
Couldreverseactualvirtualtablegetter+scale torestoreCCT; do notassumeQ8withoutconsumerproof.
