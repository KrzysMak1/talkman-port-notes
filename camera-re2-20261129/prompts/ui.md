Offline task (reports in Polish). Lumia 950 "talkman", Android camera app "Aparat Lumia" (Open Camera fork) with a Windows-style UI (package net.sourceforge.opencamera.lumiaui). Bring the Auto viewfinder and the other screens closer to the Windows Lumia Camera UI.

HARD CONSTRAINTS
- No adb/fastboot/phone access, no network, no git commit/reset/push/branch changes.
- WRITE ONLY under $WORK/camera-re2-20261129/ui/ (create it). Everything else is read-only for you, even if the sandbox allows writes.
- Copy the app sources from $WORK/lumia-camera-app/opencamera (exclude build/, .gradle/, any build outputs) to camera-re2-20261129/ui/app-src/ and work there. Deliver camera-re2-20261129/ui/ui.patch (unified diff, -p1 relative to the opencamera directory) against the original. The current source is version 9650 (AndroidManifest versionCode 9650); do not bump the version, I do that.
- Never claim pixel 1:1 without measured evidence; give measured offsets.

INPUTS
- Windows reference screenshots 1440x2560: $PROJECT/outputs/windows-ref-session/screens (wp_ss_*.png). Auto viewfinder: wp_ss_20261120_0015.png. Mapping of screenshots to screens: $WORK/camera-re-20261129/screens-spec-additions.md.
- Android screenshot of the current 9650 Auto viewfinder: $WORK/camera-12l-20261129/ui-compare/android-auto-9650.png (also android-panorama.png from 9649).
- Decoded Windows XAML and spec: $WORK/camera-parity-20261113/full-plan/ui-windows-20261122/ (xaml/, screens-spec.md, glyph-map.json, design doc 2026-11-22-windows-camera-ui-design.md section 7) and camera-re-20261129/screens-spec-additions.md, gap-list.md.
- Compare tool: $WORK/windows-ref-tools/ui_compare.py (note: it detects the Android bottom area as a 348 px "bar" and the Windows nav bar as 192 px, so its dy values include that difference).

TASKS (in this order)
1. Known gap: on Windows the bottom mode buttons (Panorama, Video, and Settings; check also the gallery thumbnail and the side rail) have round semi-transparent backgrounds; on Android 9650 they are missing. Find the exact geometry/colour/opacity from XAML (e.g. CaptureButton.xaml, DashboardButton/ModeButton styles, Ellipse fills, ThemeResource values) and from screenshot pixels, and implement them in the lumiaui views. Unit tests for any geometry/state logic (existing test style under app/src/test/java/net/sourceforge/opencamera/lumiaui/).
2. Then measure all remaining element offsets of the Auto viewfinder (shutter, rail icons, top-right switch, mode buttons, thumbnail, settings) between wp_ss_20261120_0015.png and android-auto-9650.png, after aligning both to their bottom bars, and fix whatever differs by more than 2 px where XAML gives the value.
3. If time remains, continue with the next screens of design section 7.4 (video mode and recording UI, Pro dials) using the same method.
4. Build check: compile the Java offline with the repo's JDK 17 ($PROJECT/narzedzia/jdk17) as camera-re-20261129/tests/java_offline.py did, and run the unit tests (lumia-camera-app/run_unit_tests.py logic). Gradle may not work in your sandbox; say so if it does not.

DELIVER camera-re2-20261129/ui/README.md (Polish): what changed, measured before/after offsets, test results, what needs a phone screenshot to confirm. Reply with a short summary.
