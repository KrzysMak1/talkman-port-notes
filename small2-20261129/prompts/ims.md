Offline task (reports in Polish). LineageOS 19.1 / 12L on Lumia 950 "talkman". com.android.phone crash-loops every ~3 s on ROM v16 (on v15 the same exception appeared ~16 times in the first 45 s after boot and then stopped; on v16 it continues: 165 crashes in 8 min):

  java.lang.IllegalStateException: multiendpoint interface is already open
    at com.android.ims.MmTelFeatureConnection.setMultiEndpointInterface(MmTelFeatureConnection.java:484)
    at com.android.ims.MmTelFeatureConnection.openConnection(MmTelFeatureConnection.java:304)
    at com.android.ims.ImsManager.open(ImsManager.java:2021)
    at com.android.internal.telephony.imsphone.ImsPhoneCallTracker.startListeningForCalls(ImsPhoneCallTracker.java:1012)
    at ...ImsPhoneCallTracker$4.connectionReady(ImsPhoneCallTracker.java:961)
    at com.android.ims.FeatureConnector.notifyReady(FeatureConnector.java:288)

Every cycle the bridge logs "Connected to ims for slot 0" once and "Opened legacy session 1 for slot 0" TWICE. No SIM is inserted (SIM ABSENT), modem ONLINE.

HARD CONSTRAINTS
- No adb/phone, no network, no git commit/reset/push/branch changes. Do not run builds in $WORK/android-19 unless only `m TalkmanImsBridge` style single-module checks are impossible otherwise — prefer offline javac against the built framework jars in android-19/out (read-only).
- WRITE ONLY under $WORK/small2-20261129/ims/ (create it). Deliver a unified patch relative to $WORK, verified with `patch -p1 --dry-run`.
- The logcat file contains private account data: keep it local, never copy account lines into reports.

INPUTS
- Bridge source: android-19/device/msft/talkman/ims/TalkmanImsBridge (TalkmanImsService.java, 537 lines) and android-19/device/msft/talkman/ims/README.md, port-report.md.
- 12L framework sources: android-19/frameworks/opt/telephony (ImsPhoneCallTracker, ImsManager, FeatureConnector, MmTelFeatureConnection under frameworks/opt/net/ims or packages/services/Telephony — find them), android-19/frameworks/base/telephony/java/android/telephony/ims (ImsFeature, compat MmTelFeatureCompatAdapter / ImsServiceControllerCompat in packages/services/Telephony or frameworks/opt/telephony).
- Logs: small2-20261129/inputs/v16-phone-crashloop-logcat.txt and v16-dumpsys-phone.txt.

TASK
Find the exact root cause (why openConnection/startListeningForCalls runs twice on the same MmTelFeatureConnection, why startSession is called twice per cycle, and why v15 stopped after 45 s but v16 does not). Fix it preferably in the bridge (correct ImsFeature state transitions / session handling for the 12L compat path); only if impossible, a minimal guarded framework change. Keep VoLTE functionality intent (bridge to legacy org.codeaurora.ims). Unit-test the state logic if feasible. DELIVER small2-20261129/ims/README.md (Polish): root cause with source line references, the fix, risk, how to verify on the phone (logcat markers, expected zero am_crash for com.android.phone). Reply with a short summary.
