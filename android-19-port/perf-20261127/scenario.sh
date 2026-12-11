#!/bin/sh
# Device-side repeatable UI scenario (run with: adb shell sh /data/local/tmp/scenario.sh). No visual changes.
input keyevent KEYCODE_WAKEUP; sleep 1
wm dismiss-keyguard 2>/dev/null; input keyevent KEYCODE_HOME; sleep 2
dumpsys gfxinfo com.android.systemui reset >/dev/null
dumpsys gfxinfo com.android.launcher3 reset >/dev/null
dumpsys gfxinfo com.android.settings reset >/dev/null
for i in 1 2 3 4 5; do
  input swipe 720 5 720 1800 250; sleep 1.2      # notification shade
  input swipe 720 5 720 1800 250; sleep 1.2      # quick settings
  input keyevent KEYCODE_BACK; sleep 0.6; input keyevent KEYCODE_BACK; sleep 1.2
  input swipe 720 2500 720 1200 300; sleep 1.5   # all apps
  input keyevent KEYCODE_HOME; sleep 1.2
  input swipe 720 2540 720 1700 400; sleep 1.8   # recents gesture
  input keyevent KEYCODE_HOME; sleep 1.2
  am start -W -n com.android.settings/.Settings >/dev/null; sleep 1.5
  input swipe 720 2000 720 600 200; sleep 1.0; input swipe 720 600 720 2000 200; sleep 1.0
  input keyevent KEYCODE_HOME; sleep 1.5
done
