import json
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import talkman_regress as r


class Parsers(unittest.TestCase):
    def test_identity_and_boot(self):
        self.assertTrue(r.is_root("uid=0(root) gid=0(root) groups=3009(readproc)"))
        self.assertFalse(r.is_root("uid=2000(shell) gid=0(root)"))
        self.assertEqual(r.parse_uptime("123.50 700.10\n"), 123.5)
        self.assertIsNone(r.parse_uptime("nan 200.00\n"))
        self.assertEqual(r.init_seconds("1234000000"), 1.234)

    def test_tombstones_since_boot(self):
        sample = ("1699999999\tCmdline: old\n1700000000\tCmdline: /vendor/bin/rild\n"
                  "1700000010\tCmdline: /vendor/bin/rild --arg\n"
                  "1700000020\tCmdline: /vendor/bin/rild\n1700000021\t\n")
        self.assertEqual(r.parse_tombstones(sample, 1700000000.4),
                         ({"/vendor/bin/rild": 3}, 1))

    def test_vendor_services(self):
        sample = ("[init.svc.vendor.configstore-hal]: [stopped]\n"
                  "[init.svc.vendor.cnd]: [stopped]\n[init.svc.cnd]: [stopped]\n"
                  "[init.svc.vendor.camera-provider]: [stopped]\n"
                  "[init.svc.zygote]: [restarting]\n[init.svc.adbd]: [running]\n")
        self.assertEqual(r.parse_services({key[len("init.svc."):]: value
                                          for key, value in r.parse_properties(sample).items()}), (
            ["zygote"], ["cnd", "vendor.camera-provider", "vendor.cnd", "vendor.configstore-hal"],
            ["vendor.camera-provider"],
        ))

    def test_avc_groups_and_current_boot(self):
        line = ("avc: denied { read } path=/data/user/private scontext=u:r:hal_nfc:s0 "
                "tcontext=u:object_r:vendor_file:s0 tclass=file permissive=0")
        logs = "1699999999.600 100 100 W old: " + line + "\n"
        logs += "1700000001.100 100 100 W audit: " + line + "\n"
        dmesg = "[  17.22] " + line + "\n"
        current = [entry[4] for entry in r.log_entries(logs, 1700000000)]
        groups = r.avc_groups(dmesg.splitlines() + current)
        key = "u:r:hal_nfc:s0 u:object_r:vendor_file:s0 file"
        self.assertEqual(groups, {key: 2})
        sources = {"dmesg": groups, "logcat": groups}
        self.assertEqual(r.new_avc_groups(sources, {"status": "PASS", "value": {"groups": {}}}), [key])
        self.assertEqual(r.new_avc_groups(sources, {"status": "PASS", "value": {"groups": {key: 1}}}), [])
        self.assertIsNone(r.new_avc_groups(sources, None))

    def test_subsystems(self):
        self.assertEqual(r.parse_subsystems("modem\tONLINE\nadsp\tONLINE\nAR6320\tOFFLINE\n"),
                         {"modem": "ONLINE", "adsp": "ONLINE", "AR6320": "OFFLINE"})

    def test_scheduler(self):
        sample = ("android (133)\nse.exec_start: 222233.123\npolicy : 0\n"
                  "policy                          : 1\npolicy : 10\npolicy : 1\n")
        self.assertEqual(r.fifo_count(sample), 2)

    def test_cpuacct(self):
        sample = "none /acct cgroup rw,nosuid,nodev,cpuacct 0 0\n"
        self.assertTrue(r.has_cpuacct(sample))
        self.assertFalse(r.has_cpuacct("none /acct cgroup rw,cpu 0 0\n"))

    def test_colour_display_and_pcc(self):
        sample = ("  calibration: true\n  Display white balance:\n    Not available\n"
                  "  Reduce bright colors:\n    Activated: false\n"
                  "  Other control:\n    Not available\n")
        self.assertEqual(r.parse_colour(sample), (True, True))
        self.assertEqual(r.parse_colour("Reduce bright colors:\n    Not available\n"),
                         (None, False))
        self.assertEqual(r.parse_colour("Reduce bright colors: Not available"), (None, False))
        v19 = ("Reduce bright colors:\nLumia color profile:\n    Available: true, calibration: true\n"
               "    State: profile=0 T=6500\n    Activated: false\n    mStrength = 40\nColor mode: 1\n")
        self.assertEqual(r.parse_colour(v19), (True, True))
        self.assertEqual(r.parse_colour("Reduce bright colors:\nLumia color profile:\n    Activated: true\n"
                                        "    Not available\nColor mode: 1\n")[1], False)
        self.assertEqual(r.parse_colour("Display white balance:\n  Not available"), (None, None))
        self.assertEqual(r.parse_matrix("r: 0x8000 0 0\ng: 0 32768 0\nb: 0 0 32768"),
                         [32768, 0, 0, 0, 32768, 0, 0, 0, 32768])
        self.assertEqual(r.parse_matrix("0 0 0\n0 0 0\n0 0 0"), [0] * 9)
        self.assertIsNone(r.parse_matrix("0 0 0"))

    def test_composition(self):
        prefix = "statsStart = 1700000000\n"
        sample = (prefix + "totalFrames = 200\nmissedFrames = 10\nclientCompositionFrames = 102\n"
                  "layerName = com.example\n totalFrames = 100\n")
        first = dict(statsStart=1700000000, totalFrames=0, missedFrames=0, clientCompositionFrames=0)
        self.assertEqual(r.frame_delta(first, r.parse_timestats(sample)),
                         {"totalFrames": 200, "missedFrames": 10, "clientCompositionFrames": 102,
                          "missed_pct": 5.0, "client_pct": 51.0})
        self.assertIsNone(r.parse_timestats(sample.replace("totalFrames = 200\n", "")))
        self.assertIsNone(r.parse_timestats(sample.replace(prefix, prefix * 2)))
        self.assertIsNone(r.frame_delta(first, {**first, "missedFrames": 2})["missed_pct"])
        self.assertIsNone(r.frame_delta(first, {**first, "statsStart": 1700000001}))
        self.assertIsNone(r.frame_delta(first, {**first, "clientCompositionFrames": 1}))

    def test_bluetooth_state(self):
        sample = "Bluetooth Status\n  enabled: true\n  state: ON\n  address: 00:11:22:33:44:55"
        self.assertEqual(r.bluetooth_state(sample), "ENABLED")
        self.assertEqual(r.bluetooth_state("  state: OFF\n"), "DISABLED")
        self.assertIsNone(r.bluetooth_state("Bluetooth Status\n"))

    def test_bluetooth_crashes(self):
        sample = ("1699999999.200 15 15 F DEBUG: com.android.bluetooth: Check failed\n"
                  "1700000000.200 45 45 F DEBUG: Cmdline: com.android.bluetooth\n"
                  "1700000000.201 46 46 F DEBUG: Abort message: 'Check failed: unrelated'\n"
                  "1700000000.202 45 45 F DEBUG: Abort message: 'Check failed: native crash'\n"
                  "1700000001.000 54 54 E AndroidRuntime: Process: com.android.bluetooth, PID: 54\n"
                  "1700000001.010 54 54 E AndroidRuntime: java.lang.Error: Check failed\n"
                  "1700000002.000 45 45 F DEBUG: *** *** ***\n"
                  "1700000002.100 45 45 F DEBUG: Abort message: 'Check failed: different crash'\n")
        entries = r.log_entries(sample, 1700000000)
        self.assertEqual(len(r.bluetooth_crashes(entries)), 2)

    def test_nfc(self):
        self.assertEqual(r.nfc_states("  mState=3\n  mState=ON\n  mStateForScreen=2\n"),
                         ["3", "ON"])

    def test_wifi_extracts_only_metrics(self):
        sample = ('Wi-Fi is enabled\nmWifiInfo SSID: "secret", BSSID: 00:11:22:33:44:55, '
                  'IP: 192.0.2.10, RSSI: -44, Link speed: 433Mbps, '
                  'Tx Link speed: 350Mbps, Frequency: 5180MHz')
        self.assertEqual(r.wifi_metrics(sample),
                         {"rssi_dbm": -44, "link_mbps": 433, "frequency_mhz": 5180})
        self.assertEqual(r.ra_filter("#gRAFilterEnable=0\ngRAFilterEnable = 1\n"), 1)

    def test_wifi_ignores_metrics_embedded_in_quoted_ssid(self):
        sample = ('mWifiInfo SSID: "guest RSSI: 99, Link speed: 999Mbps", BSSID: <none>, '
                  'RSSI: -50, Link speed: 52Mbps, Frequency: 2462MHz')
        self.assertEqual(r.wifi_metrics(sample),
                         {"rssi_dbm": -50, "link_mbps": 52, "frequency_mhz": 2462})

    def test_drm(self):
        sample = ("DM,FC Y android.hardware.drm@1.4::IDrmFactory/clearkey 123\n"
                  "X android.hardware.drm@1.0::IDrmFactory/default 456\n")
        self.assertEqual(r.drm_factories(sample),
                         ["android.hardware.drm@1.0::IDrmFactory/default",
                          "android.hardware.drm@1.4::IDrmFactory/clearkey"])

    def test_thermal_and_power(self):
        sample = ("1699999999.000 91 91 W thermal-engine: lockup\n"
                  "1700000001.000 91 91 W thermal-engine: lockup 1\n"
                  "1700000002.000 11 11 W unrelated: lockup 2\n"
                  "1700000003.000 91 91 W ThermalEngine: lockup 3\n")
        self.assertEqual(len(r.thermal_lockups(r.log_entries(sample, 1700000000))), 2)
        self.assertEqual(r.thermal_zones("msm_therm\t28000\ntsens_tz_sensor1\t39\nbattery\t32"),
                         {"msm_therm": 28000, "tsens_tz_sensor1": 39})
        self.assertEqual(r.battery_metrics("  level: 80\n  scale: 100\n  temperature: 321\n"),
                         {"level": 80, "temperature_tenths_c": 321})

    def test_storage(self):
        sample = ("/system\nFilesystem Size Used Avail Use% Mounted on\n"
                  "/dev/block/dm-0 2.5G 2.0G 0.5G 80% /system/apex/config\n"
                  "/data\n/dev/block/sda10 21G 10G 11G 48% /data_mirror/ref_profiles\n")
        self.assertEqual(r.storage_rows(sample)[1],
                         {"mount": "/data", "size": "21G", "used": "10G",
                          "available": "11G", "used_pct": 48})
        self.assertEqual(r.storage_rows(sample)[0]["mount"], "/system")

    def test_privacy_recognizes_sensitive_text(self):
        secrets = [
            "email contact@example.invalid", "00:11:22:33:44:55",
            "AA-BB-CC-DD-EE-FF", "IPv4 192.0.2.1", "IPv6 [2001:db8::1]",
            "::ffff:192.0.2.1", "link-local fe80::1%wlan0", "raw 12345678901234",
            "raw 123456789012345", "caller +48 501 234 567", "caller 501234567",
            "IMEI: hidden", "MEID: C2000000000000", "[ro.boot.serialno]: [hidden]",
            "transport fakeSerial", "SSID: Home", "BSSID=some-value",
            "Account {name=Alice, type=example}", "latitude=52.123", "GPS 52.123, 21.123",
            "AA11BB22CC33", "A1122233344455", "501 22 33 44",
            "contact%40example.invalid", "52.12;21.34", "ip [::1]",
        ]
        for item in secrets:
            with self.subTest(item=item):
                self.assertIsNone(r.scrub_value(item, "fakeSerial"))
        self.assertEqual(r.scrub_value({"key": "u:r:thermal-engine:s0"}, "fakeSerial"),
                         {"key": "u:r:thermal-engine:s0"})
        self.assertIsNone(r.scrub_value(1234567890123456789, "fakeSerial"))

    def test_baseline_comparison_and_privacy(self):
        old = {"checks": [
            {"name": "bluetooth", "status": "PASS",
             "value": {"state": "DISABLED", "serial": "PRIVATE", "imei": 123456789012345}},
            {"name": "ril", "status": "PASS", "value": "ABSENT"},
            {"name": "colour", "status": "WARN", "value": 10},
        ]}
        rows = [{"name": "bluetooth", "status": "WARN"}, {"name": "ril", "status": "SKIP"},
                {"name": "colour", "status": "FAIL"}, {"name": "composition", "status": "FAIL"}]
        result = r.compare_baseline(rows, r.index_baseline(old, "fakeSerial"))
        self.assertEqual([row["regression"] for row in result], [True, False, True, False])
        self.assertEqual(result[0]["baseline"], {"status": "PASS"})
        self.assertNotIn("baseline", rows[0])
        self.assertIn("REGRESJA", r.render_markdown([{
            **result[0], "value": {}, "expected": "a | b", "evidence": "timing"
        }], True))
        self.assertNotIn("PRIVATE", json.dumps(result))


class AdbSafety(unittest.TestCase):
    def test_wrapper_selects_serial_and_sets_timeout(self):
        with patch.object(r.subprocess, "run", return_value=subprocess.CompletedProcess(
                args=[], returncode=0, stdout="1\n", stderr="")) as run:
            self.assertEqual(r.adb("fakeSerial", "getprop sys.boot_completed", 1.25), "1\n")
        self.assertEqual(run.call_args.args[0],
                         ["adb", "-s", "fakeSerial", "shell", "getprop sys.boot_completed"])
        self.assertEqual(run.call_args.kwargs["timeout"], 1.25)

    def test_device_error_does_not_expose_serial(self):
        with patch.object(r.subprocess, "run", return_value=subprocess.CompletedProcess(
                args=[], returncode=1, stdout="", stderr="adb: error: device 'fakeSerial' not found")):
            with self.assertRaises(r.DeviceUnavailable) as error:
                r.adb("fakeSerial", "id")
        self.assertNotIn("fakeSerial", str(error.exception))

    def test_composition_uses_only_read_commands_and_handles_timeout(self):
        sample = ("statsStart = 1700000000\ntotalFrames = 200\nmissedFrames = 10\n"
                  "clientCompositionFrames = 20\n")
        with patch.object(r, "adb", side_effect=[sample, subprocess.TimeoutExpired("adb", 40)]) as adb:
            with patch.object(r.time, "sleep"):
                row = r.Host("fakeSerial").run("composition")
        self.assertEqual((row["status"], row["evidence"]), ("FAIL", "timeout"))
        self.assertEqual([call.args[1:] for call in adb.call_args_list],
                         [("dumpsys SurfaceFlinger --timestats -dump -maxlayers 0", 40)] * 2)
        with patch.object(r, "adb", return_value=""), patch.object(r.time, "sleep") as sleep:
            self.assertEqual(r.Host("fakeSerial").run("composition")["status"], "SKIP")
            sleep.assert_not_called()

    def test_nonroot_and_timeout_continue(self):
        host = r.Host("fakeSerial")
        with patch.object(r, "adb", side_effect=[subprocess.TimeoutExpired("adb", 30),
                                                "example/lineage_talkman/talkman:12/ID/build:userdebug/test-keys",
                                                "Mon Nov 2 14:00:00 UTC 2026", "19.1-TEST"]) as adb:
            self.assertEqual(host.run("tombstones")["status"], "SKIP")
            self.assertEqual(host.run("surfaceflinger_fifo")["status"], "SKIP")
            self.assertEqual(host.run("nfc")["evidence"], "timeout")
            self.assertEqual(host.run("build")["status"], "PASS")
        self.assertEqual(adb.call_count, 4)

    def test_wifi_raw_uses_only_metrics(self):
        host = r.Host("fakeSerial")
        with patch.object(r, "adb", side_effect=[
            'mWifiInfo SSID: "secret", BSSID: <none>, RSSI: -44, Link speed: 433Mbps, Frequency: 5180MHz',
            "gRAFilterEnable=1",
        ]):
            row = host.run("wifi")
        self.assertEqual(row["status"], "PASS")
        self.assertNotIn("secret", json.dumps(row))

    def test_main_completes_all_checks_and_writes_private_reports(self):
        responses = {
            "getprop sys.boot_completed": "1\n",
            "id": "uid=0(root) gid=0(root)\n",
            "date +%s.%N && cat /proc/uptime": "1700000050.000000000\n50.00 100.00\n",
            "getprop ro.boottime.init": "1000000000\n",
            "getprop ro.build.fingerprint": "example/lineage_talkman/talkman:12/ID/build:userdebug/test-keys\n",
            "getprop ro.build.date": "Mon Nov 2 14:00:00 UTC 2026\n",
            "getprop ro.lineage.version": "19.1-TEST\n",
            r.TOMBSTONES: "",
            "getprop": "\n".join(f"[{key}]: [{value}]" for key, value in {
                **r.CAMERA_18_1, "init.svc.vendor.cnd": "stopped", **{"init.svc." + name: "running" for name in r.CAMERA_SERVICES},
                "private": "private@example.invalid",
            }.items()),
            "dumpsys media.camera": "Number of camera devices: 2\n",
            "dumpsys package " + r.CAMERA_PACKAGE: "    versionCode=9652 minSdk=21",
            "pm path " + r.CAMERA_PACKAGE: "package:/system/app/AparatLumia/AparatLumia.apk\n",
            "getenforce": "Permissive\n",
            "dmesg": "",
            "logcat -d -b all -v threadtime -v epoch": (
                "1700000010.101 4 4 W audit: avc: denied { read } name=private@example.invalid "
                "scontext=u:r:a:s0 tcontext=u:object_r:b:s0 tclass=file\n"
                "1700000011.101 5 5 W unrelated: definitely not for raw logcat\n"
            ),
            r.SUBSYSTEMS: "modem\tONLINE\nadsp\tONLINE\nAR6320\tONLINE\n",
            "getprop gsm.version.baseband": "BASEBAND\n",
            "getprop init.svc.vendor.ril-daemon": "running\n",
            "getprop gsm.sim.state": "ABSENT\n",
            r.SCHEDULERS: "policy : 1\n",
            "cat /proc/mounts": "none /acct cgroup rw,cpuacct 0 0\n",
            r.ACCT_DIRS: "4\n",
            "dumpsys color_display": "  calibration: true\n  Reduce bright colors:\n    IsActivated: false\n",
            "cat /sys/class/graphics/fb0/pcc_matrix": "1 0 0\n0 1 0\n0 0 1\n",
            "if [ -e /sys/class/graphics/fb0/pcc_format": "twos\n",
            "dumpsys SurfaceFlinger --timestats -dump -maxlayers 0": iter([
                "statsStart = 1700000000\ntotalFrames = 200\nmissedFrames = 10\nclientCompositionFrames = 20\n",
                "statsStart = 1700000000\ntotalFrames = 220\nmissedFrames = 11\nclientCompositionFrames = 24\n",
            ]),
            "dumpsys bluetooth_manager": "  enabled: false\n  address: 00:11:22:33:44:55",
            "dumpsys nfc": "  mState=3\n",
            "dumpsys wifi": 'mWifiInfo SSID: "secret", BSSID: <none>, RSSI: -44, Link speed: 433Mbps, Frequency: 5180MHz',
            "cat /vendor/firmware/wlan/qca_cld/WCNSS_qcom_cfg.ini": "gRAFilterEnable=1\n",
            "lshal": "\n".join(r.DRM_EXPECTED),
            "getprop init.svc.vendor.drm-clearkey-hal-1-4": "running\n",
            "if [ -f /data/local/tmp/wvcheck.dex": "1\n",
            "getprop init.svc.thermal-engine": "running\n",
            "if [ -e /sys/module/msm_thermal/parameters/enabled": "Y\n",
            r.THERMAL_ZONES: "msm_therm\t32\n",
            "cat /sys/module/lpm_levels/parameters/sleep_disabled": "N\n",
            "dumpsys battery": "  level: 80\n  temperature: 321\n",
            r.STORAGE: "".join(f"{mount}\n/dev/block/dm-0 2G 1G 1G 50% /\n"
                               for mount in r.STORAGE_PATHS),
        }
        outputs = {}

        def fake_adb(serial, command, timeout=30):
            self.assertEqual(serial, "fakeSerial")
            for prefix, response in responses.items():
                if command == prefix or (prefix != "getprop" and command.startswith(prefix)):
                    return response if isinstance(response, str) else next(response)
            self.fail("Unexpected adb command: " + command)

        def save(path, text, **_):
            outputs[path.name] = text

        with patch.object(r, "adb", side_effect=fake_adb), patch.object(r.time, "sleep"), \
                patch.object(r.time, "time", return_value=1700000050), \
                patch.object(r.Path, "mkdir"), patch.object(r.Path, "write_text", save):
            self.assertEqual(r.main(["--serial", "fakeSerial", "--out", "unused"]), 0)
        result = json.loads(outputs["result.json"])["checks"]
        self.assertEqual(len(result), 24)
        self.assertEqual({item["status"] for item in result}, {"PASS"})
        self.assertEqual(len(outputs), 26)
        self.assertIn("u:r:a:s0 u:object_r:b:s0 file", outputs["selinux.txt"])
        self.assertEqual(next(row["value"]["totalFrames"] for row in result
                              if row["name"] == "composition"), 20)
        persisted = "\n".join(outputs.values())
        for secret in ("fakeSerial", "private@example.invalid", "whole logcat",
                       "definitely not for raw logcat", "00:11:22:33:44:55", "secret"):
            self.assertNotIn(secret, persisted)

    def test_device_missing_after_successful_boot_returns_two(self):
        host = r.Host("fakeSerial")
        with patch.object(r, "adb", side_effect=[
            "1", r.DeviceUnavailable("ADB nie ma dostępu do wybranego telefonu.")
        ]):
            rows, code, message = r.collect(host, 180, 0)
        self.assertEqual(code, 2)
        self.assertEqual({row["status"] for row in rows}, {"SKIP"})
        self.assertIn("telefonu", message)


class CameraChecks(unittest.TestCase):
    def test_camera_count_and_package_parsers(self):
        self.assertEqual(r.camera_count("  Number of camera devices: 2\n"
                                        "Number of normal camera devices: 2"), 2)
        self.assertIsNone(r.camera_count("Number of normal camera devices: 2"))
        self.assertEqual(r.camera_package("    versionCode=9652 minSdk=21 targetSdk=33",
                                         "package:/system/app/AparatLumia/AparatLumia.apk\n"),
                         {"versionCode": 9652, "apk": "/system/app"})

    def test_baseline_and_ab(self):
        expected = r.CAMERA_18_1
        self.assertEqual(expected["persist.camera.talkman.windowsae"], "2")
        self.assertEqual(expected["persist.camera.talkman.windowsarc"], "1")
        props = {**expected, "persist.camera.talkman.afhpf": "1"}
        dump = "\n".join(f"[{key}]: [{value}]" for key, value in props.items())
        with patch.object(r, "adb", return_value=dump) as adb:
            host = r.Host("fakeSerial")
            self.assertEqual(host.run("camera_props")["status"], "PASS")
            self.assertEqual(host.run("camera_ab")["status"], "FAIL")
            self.assertEqual(r.Host("fakeSerial", expect_ab=True).run("camera_ab")["status"], "PASS")
        self.assertTrue(all(call.args[1] == "getprop" for call in adb.call_args_list))
        altered = dump.replace("[persist.camera.talkman.windowsarc]: [1]",
                               "[persist.camera.talkman.windowsarc]: [0]")
        with patch.object(r, "adb", return_value=altered):
            self.assertEqual(r.Host("fakeSerial").run("camera_props")["status"], "FAIL")

    def test_services_and_switches_read_from_getprop(self):
        services = {f"init.svc.{name}": "running" for name in r.CAMERA_SERVICES}
        switches = dict.fromkeys(r.CAMERA_AB, "0")

        def dump():
            return "\n".join(f"[{key}]: [{value}]" for key, value in {**services, **switches}.items())

        with patch.object(r, "adb", return_value=dump()) as adb:
            host = r.Host("fakeSerial")
            self.assertEqual(host.run("camera_services")["status"], "PASS")
            self.assertEqual(host.run("camera_ab")["status"], "PASS")
            adb.assert_called_once_with("fakeSerial", "getprop", 30)
        services["init.svc.talkman-icarosd"] = "stopped"
        switches = dict.fromkeys(r.CAMERA_AB, "1")
        with patch.object(r, "adb", return_value=dump()):
            host = r.Host("fakeSerial")
            self.assertEqual(host.run("camera_services")["status"], "FAIL")
            row = host.run("camera_ab")
            self.assertEqual(row["status"], "FAIL")
            self.assertEqual(row["value"]["aktywne"], switches)


class ReviewRegressions(unittest.TestCase):
    def test_boot_probe_timeout_can_recover(self):
        host = r.Host("fakeSerial")
        with patch.object(r, "adb", side_effect=[
            subprocess.TimeoutExpired("adb", 1), "1", "uid=0(root)",
            "1700000050.500000000\n50.25 90.00", "1000000000",
        ]), patch.object(r.time, "sleep"):
            self.assertTrue(host.wait_for_boot(180))
            self.assertEqual(host.run("boot_time")["status"], "PASS")
        self.assertEqual(host.boot_epoch, 1700000000.25)

    def test_boot_timeout_or_remote_error_returns_one_with_rows(self):
        for error in (subprocess.TimeoutExpired("adb", 1), r.AdbError("błąd odczytu")):
            with self.subTest(error=type(error)), patch.object(r, "adb", side_effect=error), \
                    patch.object(r.time, "sleep"), \
                    patch.object(r.time, "monotonic", side_effect=[0, 0, 1, 1]):
                rows, code, _ = r.collect(r.Host("fakeSerial"), 1, 0)
                self.assertEqual(code, 1)
                self.assertEqual({row["name"] for row in rows if row["status"] == "FAIL"},
                                 {"boot_time"})

    def test_boot_rejects_malformed_clock_and_id_timeout_is_a_failure(self):
        for replies in (
            ["uid=0(root)", "broken clock\n10.00 11.00", "10"],
            [subprocess.TimeoutExpired("adb", 30), "1700000000.0\n10.00 11.00", "10"],
        ):
            with self.subTest(replies=replies), patch.object(r, "adb", side_effect=replies):
                self.assertEqual(r.Host("fakeSerial").run("boot_time")["status"], "FAIL")

    def test_transport_and_shell_failures_differ(self):
        for message, cls in (
            ("error: device offline", r.DeviceUnavailable),
            ("adb: error: failed to get feature set: device offline", r.DeviceUnavailable),
            ("error: invalid shell option", r.AdbError),
        ):
            with self.subTest(message=message), patch.object(
                    r.subprocess, "run", return_value=subprocess.CompletedProcess([], 1, "", message)):
                with self.assertRaises(cls) as failure:
                    r.adb("fakeSerial", "id")
                self.assertIs(type(failure.exception), cls)
        with patch.object(r.subprocess, "run", return_value=subprocess.CompletedProcess(
                [], 0, "*** SERVICE 'nfc' DUMP TIMEOUT (10000ms) EXPIRED ***", "")):
            with self.assertRaises(r.AdbError):
                r.adb("fakeSerial", "dumpsys nfc")

    def test_invalid_baseline_fails_before_device_access(self):
        row = {"name": "ril", "status": "PASS"}
        for rows in ([row, row], [], [{"name": "ril", "status": "PSS"}]):
            with self.subTest(rows=rows), patch.object(r.Path, "read_text", return_value=json.dumps(
                    {"checks": rows})), patch.object(r, "adb") as adb, patch.object(r.sys, "stderr"):
                code = r.main(["--serial", "fakeSerial", "--out", "unused", "--baseline", "base.json"])
                self.assertEqual(code, 2)
                adb.assert_not_called()

    def test_avc_baseline_coverage_and_invalid_group_data(self):
        first = "u:r:a:s0 u:object_r:b:s0 file"
        second = "u:r:c:s0 u:object_r:d:s0 file"
        base = {"checks": [{"name": "selinux", "status": "PASS", "value": {
            "groups": {}, "by_source": {"logcat": {}, "dmesg": None},
        }}]}
        old = r.index_baseline(base)["selinux"]
        self.assertEqual(r.new_avc_groups({"dmesg": {first: 1}, "logcat": {second: 1}}, old), [second])
        self.assertIsNone(r.new_avc_groups({"dmesg": {first: 1}, "logcat": None}, old))
        base["checks"][0]["value"]["groups"] = {"private data": 1}
        self.assertIsNone(r.new_avc_groups({"logcat": {second: 1}}, r.index_baseline(base)["selinux"]))

    def test_missing_avc_source_in_current_capture_does_not_pass(self):
        old = {"selinux": {"status": "PASS", "value": {
            "groups": {}, "by_source": {"dmesg": {}, "logcat": {}},
        }}}
        host = r.Host("fakeSerial", old)
        host.boot_epoch = 1700000000
        host.current_logs = []
        with patch.object(r, "adb", return_value="Permissive"):
            self.assertEqual(host.run("selinux")["status"], "SKIP")

    def test_read_only_storage_requires_all_three_paths(self):
        with patch.object(r, "adb", return_value="/vendor\n/sda 1G 1G 0 100% /vendor\n"):
            self.assertEqual(r.Host("fakeSerial").run("storage")["status"], "FAIL")

    def test_pcc_cpuacct_and_empty_reduce_bright_colors(self):
        self.assertIsNone(r.parse_matrix("ERROR 1 0 0 0 1 0 0 0 1"))
        self.assertIsNone(r.parse_matrix("1 0 0 0 1 0 0 0 1e-2"))
        self.assertFalse(r.has_cpuacct("none /acct tmpfs rw,cpuacct 0 0"))
        self.assertEqual(r.parse_colour("Reduce bright colors:\nOther control:\n"), (None, None))

    def test_wifi_quoted_and_unescaped_ssid_and_duplicate_ra(self):
        text = ('other section RSSI: -7\n'
                'mWifiInfo SSID: "a"b, BSSID: bogus, RSSI: -13", BSSID: <none>, '
                'RSSI: -50, Link speed: 54Mbps, Frequency: 2462MHz')
        self.assertEqual(r.wifi_metrics(text),
                         {"rssi_dbm": -50, "link_mbps": 54, "frequency_mhz": 2462})
        self.assertIsNone(r.ra_filter("gRAFilterEnable=1.5"))
        self.assertIsNone(r.ra_filter("gRAFilterEnable=1\ngRAFilterEnable=0"))

    def test_empty_check_data_can_never_supply_pass(self):
        host = r.Host("fakeSerial")
        host.boot_epoch = 1700000000
        with patch.object(r, "adb", return_value=""):
            for name in ("crash_loops", "nfc", "bluetooth", "thermal", "storage", "camera_ab"):
                self.assertNotEqual(host.run(name)["status"], "PASS", name)

    def test_clear_key_requires_running_service_and_unknown_baseband_fails(self):
        host = r.Host("fakeSerial")
        with patch.object(r, "adb", side_effect=["\n".join(r.DRM_EXPECTED), "stopped", ""]):
            self.assertEqual(host.run("drm")["status"], "FAIL")
        with patch.object(r, "adb", side_effect=["unknown", "running", "READY"]):
            self.assertEqual(host.run("ril")["status"], "FAIL")

    def test_bluetooth_ignores_package_mentioned_inside_unrelated_crash(self):
        log = ("1700000000.200 45 45 F DEBUG: Cmdline: com.android.notbluetooth\n"
               "1700000000.201 45 45 F DEBUG: Abort message: 'Check failed: com.android.bluetooth'\n"
               "1700000000.202 46 46 I Other: com.android.bluetooth Check failed")
        self.assertEqual(r.bluetooth_crashes(r.log_entries(log, 1700000000)), [])
        self.assertEqual(r.bluetooth_state("enabled: false\nstate: BLE_ON"), "BLE_ON")
        self.assertEqual(r.nfc_states("mState=on\nmState=ON\nmState=9\nmState=turning off"),
                         ["ON", "TURNING_OFF"])

    def test_camera_does_not_use_hidden_system_package_and_masks_path(self):
        paths = "package:/data/app/~~private/device-serial/base.apk"
        dump = "Hidden system packages:\n  versionCode=9652 minSdk=21\n"
        self.assertEqual(r.camera_package(dump, paths), {"versionCode": None, "apk": "/data/app"})
        self.assertEqual(r.camera_package("  versionCode=9652.8\n", paths)["versionCode"], None)

    def test_report_outputs_do_not_echo_opaque_device_or_baseline_data(self):
        opaque = ["House Upstairs", "DeviceOtherSerial", "52.12,21.34", "AA11BB22CC33",
                  "123456789012345", "12345678901234", "user@example.invalid", "192.0.2.1",
                  "fe80::a", "501 22 33 44", "00:11:22:33:44:55"]
        baseline = r.index_baseline({"checks": [{"name": "camera_ab", "status": "PASS",
                                                  "value": opaque}]})
        secret_output = "\n".join(f"[{key}]: [{secret}]" for key, secret in zip(r.CAMERA_AB, opaque))
        host = r.Host("fakeSerial")
        with patch.object(r, "adb", side_effect=[
            secret_output, "mWifiInfo SSID: \"House Upstairs\", BSSID: <none>, RSSI: -60",
            "gRAFilterEnable=1", " versionCode=9652 minSdk=21",
            "package:/data/app/~~DeviceOtherSerial/AA11BB22CC33/base.apk",
            "/data\nDeviceOtherSerial 2G 1G 1G 50% /House-Upstairs",
        ]):
            rows = r.compare_baseline([host.run(name) for name in
                                       ("camera_ab", "wifi", "camera_package", "storage")], baseline)
        files = {}

        def save(path, text, **kwargs):
            files[path.name] = text

        with patch.object(r.Path, "mkdir"), patch.object(r.Path, "write_text", save):
            r.write_reports(r.Path("unused"), rows, True)
        self.assertEqual(len(files), 6)
        for marker in opaque:
            self.assertNotIn(marker, "\n".join(files.values()))
        self.assertIn("REGRESJA", files["result.md"])

    def test_tombstones_fail_on_unavailable_directory_or_malformed_list(self):
        with tempfile.TemporaryDirectory() as directory:
            folder = r.Path(directory) / "tombstones"
            command = r.TOMBSTONES.replace("/data/tombstones", str(folder))
            self.assertNotEqual(subprocess.run(["sh", "-c", command], capture_output=True).returncode, 0)
            folder.mkdir()
            empty = subprocess.run(["sh", "-c", command], capture_output=True, text=True, check=True)
            self.assertEqual(r.parse_tombstones(empty.stdout, 1700000000), ({}, 0))
        with self.assertRaises(r.AdbError):
            r.parse_tombstones("unrecognized report", 1700000000)

    def test_acct_counts_only_numeric_uid_directories(self):
        with tempfile.TemporaryDirectory() as directory:
            folder = r.Path(directory)
            (folder / "uid_1000").mkdir()
            (folder / "uid_media").mkdir()
            (folder / "uid_").mkdir()
            (folder / "uid_2000").touch()
            count = subprocess.check_output(["sh", "-c", r.ACCT_DIRS.replace("/acct", str(folder))],
                                            text=True)
            self.assertEqual(count, "1\n")
