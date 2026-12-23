# Phone Test Plan — Glance (MDSS LP1 / LP2) on Lumia 950 (talkman)

> **Important:** None of these steps have been run on hardware yet. Execute them strictly in order (Stage 0 -> Stage 4). Stop immediately if any stage shows a blank screen, DSI/TE timeout, or pingpong underflow, and run that stage's rollback command.

## Prerequisites & Recovery Safety
- Keep a known-good backup of your current `boot.img` (without `TALKMAN_GLANCE=1`) on the host PC before flashing.
- Keep USB debugging (`adb`) authorized and verify `adb shell` works on the lock screen before starting.
- Because `mdss_dsi_panel.lp_mode_enable` defaults to `0`, `persist.vendor.display.doze_suspend_enable` defaults to `0`, and `config_dozeAlwaysOnEnabled` defaults to `false`, **a simple reboot always returns the phone to stock non-LP display behaviour**.

---

## Stage 0 — Baseline Capture (Before Applying Any Patches)

**Goal:** Record current AOD/sleep state, blank levels, and logs for comparison.

```bash
adb shell cat /sys/class/graphics/fb0/show_blank_event
adb shell settings --user current get secure doze_always_on
adb shell dumpsys display | grep -Ei 'mScreenState|mDisplayState|DOZE'
```

**Expected baseline:** `panel_power_on = 1` when awake, `0` when asleep with `doze_always_on=0`, and `2` (LP1 without panel DCS commands) when `doze_always_on=1`.
**Way back:** Read-only stage; nothing modified.

---

## Stage 1 — Build & Boot Check (Default-OFF Invariant)

**Goal:** Confirm that flashing the patched kernel (`TALKMAN_GLANCE=true`), HWC, and device build boots cleanly with **zero** behaviour change while all runtime gates remain off.

```bash
# On build host:
# Apply patches 0001..0002 to kernel/mmo/msm8994
# Apply patch 0003 to hardware/qcom/display
# Apply patch 0004 to device/msft/talkman
# Build with: TALKMAN_GLANCE=true m bootimage hwcomposer.msm8992 ...

# On phone after boot:
adb shell cat /sys/module/mdss_dsi_panel/parameters/lp_mode_enable
adb shell cat /sys/class/graphics/fb0/lp_mode_supported
adb shell getprop persist.vendor.display.doze_suspend_enable
adb shell settings --user current get secure doze_always_on
adb shell dmesg | grep -Ei 'mdss|dsi|lp_mode|incomplete LP' | tail -40
```

**Pass criteria:**
- Screen boots normally to lock screen/launcher with normal brightness and colours.
- `lp_mode_enable` prints `N` (or `0`), `lp_mode_supported` prints `0`, `persist.vendor.display.doze_suspend_enable` is empty or `0`.
- `dmesg` shows NO `incomplete LP command pair` warnings and NO DSI/TE errors.
- Normal sleep (`KEYCODE_SLEEP`) and wake (`KEYCODE_WAKEUP`) cycle cleanly 3 times (`show_blank_event` transitions `1 -> 0 -> 1`).

**Way back:** Reflash your backup `boot.img` from LK2ND/fastboot if boot fails.

---

## Stage 2 — Enable Kernel Panel LP Commands in LP1 Only (`DOZE`, LP2 still OFF)

**Goal:** Verify that Duke panel DCS LP-on (`0x39`, `0x12`, `0x30`, `0x53 0x24`) and LP-off (`0x53 0x20` + 5 ms, `0x13`, `0x38`) execute cleanly on both DSI0 and DSI1 without turning off MDP interface clocks yet (`DOZE_SUSPEND` stays mapped to LP1).

```bash
adb root
adb shell 'echo 1 > /sys/module/mdss_dsi_panel/parameters/lp_mode_enable'
adb shell cat /sys/class/graphics/fb0/lp_mode_supported   # Expect: 1
adb shell setprop persist.vendor.display.doze_suspend_enable 0

adb shell settings --user current put secure doze_always_on 1
adb shell input keyevent KEYCODE_SLEEP
sleep 5
adb shell cat /sys/class/graphics/fb0/show_blank_event    # Expect: panel_power_on = 2 (LP1)
adb shell dmesg | grep -Ei 'mdss|dsi|lp_on|lp_off|underflow|TE timeout' | tail -40

# Wait >65 s to observe at least one clock minute update in LP1:
sleep 65
adb shell input keyevent KEYCODE_WAKEUP
sleep 2
adb shell cat /sys/class/graphics/fb0/show_blank_event    # Expect: panel_power_on = 1 (ON)
adb shell dmesg | grep -Ei 'mdss|dsi|lp_on|lp_off|falling back|underflow|TE timeout' | tail -40
```

**Pass criteria:**
- Dimmed clock is visible in 8-color idle mode (`0x39`), updates cleanly at the minute boundary, and wakes cleanly back to full 24-bit colour and normal brightness (test brightness slider after wake to confirm `0x53 0x20` restored BCTRL!).
- Zero `lp_on_cmds failed`, `lp_off_cmds failed`, `falling back`, `TE timeout`, or `underflow` messages in `dmesg`.

**Way back (instant, no reboot needed):**
```bash
adb shell settings --user current put secure doze_always_on 0
adb shell 'echo 0 > /sys/module/mdss_dsi_panel/parameters/lp_mode_enable'
adb shell input keyevent KEYCODE_SLEEP && sleep 2 && adb shell input keyevent KEYCODE_WAKEUP
# Or simply reboot (lp_mode_enable resets to 0 on reboot).
```

---

## Stage 3 — Enable HWC `DOZE_SUSPEND` -> MDSS LP2 (`FB_BLANK_NORMAL`)

**Goal:** Verify MDP interface clock gating in LP2 (`panel_power_on = 3`), LP2 -> LP1 minute refresh, LP2 -> ON wake, and LP2 -> OFF full blank.

```bash
adb root
adb shell 'echo 1 > /sys/module/mdss_dsi_panel/parameters/lp_mode_enable'
adb shell setprop persist.vendor.display.doze_suspend_enable 1
adb shell settings --user current put secure doze_always_on 1

adb shell input keyevent KEYCODE_SLEEP
sleep 10
adb shell cat /sys/class/graphics/fb0/show_blank_event    # Expect: panel_power_on = 3 (LP2)
adb shell dumpsys display | grep -Ei 'mScreenState|DOZE'  # Expect: DOZE_SUSPEND

# Wait for minute tick (LP2 -> LP1 -> LP2):
sleep 65
adb shell cat /sys/class/graphics/fb0/show_blank_event    # Expect: panel_power_on = 3 (LP2)

# Wake back to ON (LP2 -> ON):
adb shell input keyevent KEYCODE_WAKEUP
sleep 2
adb shell cat /sys/class/graphics/fb0/show_blank_event    # Expect: panel_power_on = 1 (ON)
adb shell logcat -d -b system -b main -t 500 | grep -Ei 'hwcomposer|FBIOBLANK|Doze|LP2'
adb shell dmesg | grep -Ei 'mdss|dsi|lp_on|lp_off|falling back|underflow|TE timeout' | tail -60
```

**Pass criteria:**
- `show_blank_event` reaches `panel_power_on = 3` (LP2) with the clock still held cleanly in panel GRAM.
- Clock minute updates without visual corruption or TE timeouts.
- Waking to ON restores full colour, touch responsiveness, and brightness control.
- Turning `doze_always_on` to `0` and sleeping reaches `panel_power_on = 0` (OFF) cleanly.

**Way back (instant):**
```bash
adb shell setprop persist.vendor.display.doze_suspend_enable 0
adb shell settings --user current put secure doze_always_on 0
adb shell 'echo 0 > /sys/module/mdss_dsi_panel/parameters/lp_mode_enable'
```

---

## Stage 4 — Stress, Sensors, Battery Saver, and Unplugged Power Measurement

1. **20-cycle stability test:** Run 20 cycles of `ON -> LP1 -> LP2 -> wake ON`, including:
   - Incoming notification pulse during LP2.
   - Covering and uncovering the proximity sensor (`QPDS-T900`) during Glance (verify pocket-off blanks display and uncovering restores or wakes cleanly).
   - Enabling Android Battery Saver (verify AOD turns off cleanly to `panel_power_on = 0`).
   - Full `reboot` and verifying clean boot with defaults.
2. **Unplugged power measurement (compare OFF vs. Stock LP1 vs. Patched LP2):**
   Run on the phone shell (with USB disconnected right after launching) for 3 separate runs: (A) `doze_always_on=0` (OFF), (B) `doze_always_on=1` with `lp_mode_enable=0` & `doze_suspend_enable=0` (baseline LP1), (C) `doze_always_on=1` with `lp_mode_enable=1` & `doze_suspend_enable=1` (LP2 + panel idle/partial):
   ```sh
   (
       sleep 30
       for i in $(seq 1 90); do
           printf '%s ' "$(date +%s)"
           for p in /sys/class/power_supply/battery/current_now \
                    /sys/class/power_supply/bms/current_now \
                    /sys/class/power_supply/battery/voltage_now; do
               [ -r "$p" ] && printf '%s=%s ' "$p" "$(cat "$p")"
           done
           printf '\n'
           sleep 1
       done
   ) > /data/local/tmp/glance-power-run.txt 2>&1 &
   ```
   Compute the median power (`current_now * voltage_now`) over the final 60 samples of each run to verify real battery savings before considering making opt-in flags persistent.

**Way back:**
```bash
adb shell setprop persist.vendor.display.doze_suspend_enable 0
adb shell settings --user current put secure doze_always_on 0
adb shell 'echo 0 > /sys/module/mdss_dsi_panel/parameters/lp_mode_enable'
```
