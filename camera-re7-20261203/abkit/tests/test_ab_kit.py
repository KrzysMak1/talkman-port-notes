import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch, Mock
import xml.etree.ElementTree as ET

import numpy as np
from PIL import Image

import ab_kit as kit


class Metrics(unittest.TestCase):
    def test_slanted_edge(self):
        y, x = np.indices((180, 120))
        sigma = 1.5
        d = (x - 60 - (y - 90) * 0.1) / np.hypot(1, 0.1)
        erf = np.vectorize(__import__("math").erf)
        edge = 0.2 + 0.6 * (1 + erf(d / (np.sqrt(2) * sigma))) / 2
        reference = np.sqrt(np.log(2) / 2) / (np.pi * sigma)
        result = kit.slanted_edge(edge)
        self.assertAlmostEqual(result["MTF50_cykl_px"], reference, delta=0.012)
        self.assertLess(result["overshoot_pct"], 0.1)
        self.assertGreater(kit.slanted_edge(edge + 0.15 * np.exp(-((d - 4) ** 2)))["overshoot_pct"], 15)
        with self.assertRaises(ValueError):
            kit.slanted_edge(np.ones_like(edge))

    def test_grey_noise_and_ev(self):
        rng = np.random.default_rng(42)
        monochrome = np.repeat((0.5 + rng.normal(0, 0.01, (128, 128)))[..., None], 3, axis=2)
        result = kit.flat_metrics(monochrome, monochrome)
        self.assertAlmostEqual(result["sigma_Y_255"], 2.55, delta=0.07)
        self.assertAlmostEqual(result["sigma_Cb_255"], 0)
        self.assertAlmostEqual(result["sigma_Cr_255"], 0)
        self.assertAlmostEqual(result["WB_deltaE00"], 0, places=4)
        self.assertAlmostEqual(result["EV_wzgledem_18pct"], np.log2(0.5 / 0.18), places=3)
        monochrome[..., 0] += 0.1
        self.assertGreater(kit.flat_metrics(monochrome, monochrome)["WB_deltaE00"], 2)

    def test_jpeg_and_report(self):
        with tempfile.TemporaryDirectory(dir=kit.KIT) as temp:
            path = Path(temp)
            image = path / "sample.jpg"
            Image.new("RGB", (160, 160), (120, 120, 120)).save(image)
            result = kit.image_metrics(image, (0.25, 0.25, 0.5, 0.5), None)
            self.assertAlmostEqual(result["pomiary"]["Y_srednia_255"], 120)
            attempt = {"media": {image.name: result}, "log": kit.log_metrics([])}
            report = {"plan": "test", "stan": "koniec",
                      "przebiegi": {"cel": {"A": [attempt], "B": [attempt]}}}
            kit.report(path, report)
            saved = json.loads((path / "wyniki.json").read_text())
            comparison = saved["porownanie"]["cel"]["B"]["statystyki"]
            self.assertEqual(comparison["jpg/160_160/Y_srednia_255"]["delta_wobec_A"], 0)
            self.assertIn("Δ wobec A", (path / "raport.md").read_text())

    def test_log_markers(self):
        prefix = "12-03 12:00:00."
        fields = "mode=single generation=7 "
        log = [
            prefix + "100  11  12 I TalkmanWindowsAF: ORIGINAL_AF_BEGIN " + fields + "frame=1 physical=12",
            prefix + "200  11  12 I TalkmanWindowsAF: ORIGINAL_LENS_ACK frame=2 physical=24",
            prefix + "400  11  12 I TalkmanWindowsAF: ORIGINAL_AF_STATE " + fields
            + "frame=3 physical=24 state=4 inputAccepted=1",
            "CameraController2: LUMIA_FLASH_STILL frame=91 flash=4",
            "LumiaWindowsArc: RICH_PLAN camera=0 accepted=9",
            "CameraController2: LLF_REQUEST frames=[a,b]",
        ]
        result = kit.log_metrics(log)
        self.assertIsNone(result["flash_camera2_fired"])
        self.assertEqual(result["AF"][0]["duration_ms"], 300)
        self.assertEqual(result["AF"][0]["moves"], 1)
        self.assertIn("LLF", result["decyzje"])


class PhoneSafety(unittest.TestCase):
    def test_serial_and_quotes(self):
        phone = kit.Phone()
        with patch.object(kit.subprocess, "run") as run:
            run.return_value = Mock(returncode=0, stdout=b"\n")
            phone.set("persist.debug.lumia.llf", "")
            self.assertEqual(run.call_args_list[0].args[0],
                             ["adb", "-s", "<SERIAL>", "shell", "-T",
                              "setprop persist.debug.lumia.llf ''"])

    def test_finally_restores_on_interrupt(self):
        phone = Mock()
        original = b"<map />"
        with tempfile.TemporaryDirectory(dir=kit.KIT) as temp:
            directory = Path(temp)
            (directory / "prefs-before.xml").write_bytes(original)
            state = {"mode": "1000:1000 660", "properties": {"a": "", "b": "1"}, "temp": None,
                     "serial": kit.SERIAL, "restart": True, "pending": True}
            with patch.object(kit, "save_original", return_value=(original, state)), \
                 patch.object(kit, "execute_plan", side_effect=KeyboardInterrupt):
                with self.assertRaises(KeyboardInterrupt):
                    kit.run_session(phone, directory, kit.PLANS["af"], None, {})
            self.assertEqual([call.args for call in phone.set.call_args_list], [("a", ""), ("b", "1")])
            phone.install.assert_called_once_with(original, state["mode"])
            phone.restart.assert_called_once()
            self.assertFalse(json.loads((directory / "restore.json").read_text())["pending"])

    def test_bad_storage_blocks_shutter(self):
        phone = kit.Phone()
        with patch.object(phone, "sh") as shell, patch.object(phone, "prefs", return_value=b"<map/>"):
            with self.assertRaises(RuntimeError):
                phone.shutter()
            self.assertFalse(any("keyevent" in call.args[0] for call in shell.call_args_list))

    def test_capture_end_to_end_mock_adb(self):
        phone = kit.Phone()
        scene = kit.Case("scene", "", 1)
        options = {"suite": "af", "timeout": 12, "grey": (0.25, 0.25, 0.5, 0.5),
                   "edge": None, "video_time": 1}
        shot = {"media": {}, "uwagi": []}
        commands = []
        marks = []
        triggered = False

        def adb(*args, **kwargs):
            nonlocal triggered
            commands.append(args)
            if args[0] == "pull":
                self.assertEqual(args[1], kit.PHONE + "/IMG_new.jpg")
                Path(args[2]).write_bytes(jpeg_bytes)
                return b""
            if args[0] == "logcat":
                return ("\n".join(f"12-03 12:00:00.001  11  12 I LumiaABKit: {line}" for line in marks)
                        + "\n").encode()
            if args[0] == "exec-out":
                return kit.prepare_prefs(b"<map/>", scene, "A", "af")
            command = args[2]
            if command.startswith("dumpsys window"):
                return f"mCurrentFocus=Window{{1 u0 {kit.series.PKG}/net.sourceforge.opencamera.MainActivity}}".encode()
            if command.startswith("date"):
                return b"1796295600.123456789\n"
            if command.startswith("ls"):
                return b"IMG_old.jpg\nIMG_new.jpg\n" if triggered else b"IMG_old.jpg\n"
            if "stat -c %s" in command:
                return str(len(jpeg_bytes)).encode()
            if "KEYCODE_CAMERA" in command:
                triggered = True
            if command.startswith("log "):
                marks.append(kit.shlex.split(command)[-1])
            return b""

        with tempfile.TemporaryDirectory(dir=kit.KIT) as temp:
            directory = Path(temp)
            image = directory / "fixture.jpg"
            Image.new("RGB", (160, 160), (120, 120, 120)).save(image)
            jpeg_bytes = image.read_bytes()
            with (patch.object(phone, "adb", side_effect=adb), patch.object(kit, "ask"),
                  patch.object(kit.time, "sleep"),
                  patch.object(kit.time, "monotonic", side_effect=range(100))):
                kit.capture(phone, scene, directory, "sample", options, shot)
            self.assertEqual(shot["pliki"], ["IMG_new.jpg"])
            self.assertIn("log", shot)
            self.assertAlmostEqual(shot["media"]["IMG_new.jpg"]["pomiary"]["Y_srednia_255"], 120)
            self.assertTrue(all("/DCIM/LumiaCamera/" not in " ".join(args) for args in commands))

    def test_prefs(self):
        case = kit.Case("test", "", camera=1, mode="mp4", arc=False)
        root = ET.fromstring(kit.prepare_prefs(b"<map/>", case, "A", "gain"))
        values = {e.attrib["name"]: e.get("value", e.text) for e in root}
        self.assertEqual(values["preference_save_location"], "LumiaCameraTest")
        self.assertEqual(values["preference_camera_api"], "preference_camera_api_camera2")
        self.assertEqual(values["preference_using_saf"], "false")
        self.assertEqual(values["is_video"], "true")


if __name__ == "__main__":
    unittest.main()
