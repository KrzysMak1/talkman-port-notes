Offline task (reports in Polish). Camera app "Aparat Lumia" 9652 (Open Camera fork with Windows Lumia Camera UI in package net.sourceforge.opencamera.lumiaui; sources $WORK/lumia-camera-app/opencamera). Continue matching the Windows UI screen by screen, small measurable steps.

HARD CONSTRAINTS
- No adb/phone, no network, no git commit/reset/push/branch changes.
- WRITE ONLY under $WORK/small2-20261129/ui2/ (create it). Work in a copy app-src/ (exclude build outputs); deliver ui2.patch relative to lumia-camera-app/opencamera (-p1), verified with `patch -p1 --dry-run`. Do not bump versionCode.
- Measured evidence only; never claim pixel 1:1 without numbers.

INPUTS
- Windows screenshots 1440x2560: $PROJECT/outputs/windows-ref-session/screens/ (video ready 24.11/0015, recording/pause 0016-0017, Pro dials 24.11/0021-0035 and 0043-0047, settings 20.11/0001/0002/0006, timer/zoom/AF in 24.11 set — see mapping in $WORK/camera-re-20261129/screens-spec-additions.md).
- XAML and spec: $WORK/camera-parity-20261113/full-plan/ui-windows-20261122/ (xaml/, screens-spec.md, design doc section 7).
- Previous UI round and its measuring script: $WORK/camera-re2-20261129/ui/ (README.md, measurements/measure.py, tests/java_offline.py).
- Improved compare tool (bars: Windows 192 px, Android gesture 56 px): $WORK/small-20261129/tools/windows-ref-tools/ui_compare.py.

TASKS
1. Settings screen (WinSettingsView / WinSettingsActivity): compare the code's geometry, colours (#2B2B2B list, #364EAA active field, #3E65FF accent), fonts and spacing with 20.11/0001, 0002, 0006 and the XAML; fix differences, unit tests for geometry/state logic.
2. Zoom slider, timer countdown ring/text and focus indicator states: compare with the 24.11 screenshots and XAML Storyboards (durations/easing); fix differences.
3. Write a short checklist of exactly which Android screenshots I must capture on the phone to verify each change (screen, state, how to reach it).
4. Compile and run unit tests offline like camera-re2-20261129/ui/tests/java_offline.py.

DELIVER small2-20261129/ui2/README.md (Polish) with measured before/after numbers and test results. Reply with a short summary.


NOTE (29.11): a previous run of this exact task stopped at the usage limit after ~5 min. Its partial work is in small2-20261129/ui2/ — reuse it (check what is already done) instead of starting from zero. Findings so far: 9652 already matches the zoom track and arc of 24.11/0041-0042; settings lacks the list frame and the selection highlight position differs; on Windows the indicator during the timer countdown depends on whether an AF point was set before.
