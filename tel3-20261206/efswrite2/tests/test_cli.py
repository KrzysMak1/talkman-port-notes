#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import unittest

BINARY = Path(__file__).with_name("fake_efs_ims_set")
DIAG_STATUS = Path(__file__).with_name(".diag-status")
APPROVAL = ("--i-have-owner-approval", "20261206-ims-minimal")


class EfsTest(unittest.TestCase):
    def run_tool(self, scenario, expected_rc, expected_state, *args, enabled=True):
        env = dict(os.environ, EFS_TEST_SCENARIO=scenario, EFS_TEST_ENABLE=str(int(enabled)))
        mode = 2 if scenario == "busy" else 1
        usb = int(scenario == "usb")
        DIAG_STATUS.write_text(f"logging_mode: {mode}\nusb_connected: {usb}\n")
        proc = subprocess.run([BINARY, *args], env=env, text=True, capture_output=True, timeout=15)
        self.assertEqual(proc.returncode, expected_rc, (proc.stdout, proc.stderr))
        self.assertEqual(proc.stderr.strip(), expected_state)
        events = [json.loads(line) for line in proc.stdout.splitlines()]
        self.assertTrue(events)
        for event in events:
            if event.get("readback") is not None:
                self.assertEqual(event["sha256"],
                                 hashlib.sha256(bytes.fromhex(event["readback"])).hexdigest())
        return events

    def test_status(self):
        events = self.run_tool("status", 0, "bytes=00000002 writes=0", "--status", enabled=False)
        self.assertEqual([e["readback"] for e in events if e["event"] == "status"],
                         ["00", "00", "00", "02"])

    def test_bad_arguments_and_default_off(self):
        for args in (("--apply",), ("--restore",), ("--status", "--with-opmode"),
                     ("--apply", *APPROVAL, "/nv/item_files/ims/IMS_enable"),
                     ("--apply", "--i-have-owner-approval", "wrong")):
            with self.subTest(args=args):
                self.run_tool("no_diag", 2, "", *args)
        self.run_tool("no_diag", 2, "", "--apply", *APPROVAL, enabled=False)

    def test_apply_and_optional_mode(self):
        self.run_tool("apply", 0, "bytes=01030102 writes=3", "--apply", *APPROVAL)
        self.run_tool("apply_all", 0, "bytes=01030105 writes=4",
                      "--apply", "--with-opmode", *APPROVAL)

    def test_item_only_success_refusal_and_rollback(self):
        for scenario, rc, state in (
            ("all_items", 0, "bytes=01030102 writes=3"),
            ("item_refused", 1, "bytes=00000002 writes=1"),
            ("item_partial", 1, "bytes=00000002 writes=3"),
            ("item_late", 1, "bytes=00000002 writes=4"),
        ):
            with self.subTest(scenario=scenario):
                self.run_tool(scenario, rc, state, "--apply", *APPROVAL)

    def test_put_refusal_reports_firmware_error(self):
        events = self.run_tool("item_refused", 1, "bytes=00000002 writes=1",
                               "--apply", *APPROVAL)
        errors = [e for e in events if e["event"] == "protocol_error"]
        self.assertEqual([(e["op"], e["error"], e["code"]) for e in errors],
                         [(38, "diag_rejected", 0x13)])

    def test_logging_switch_failure_sends_nothing(self):
        events = self.run_tool("switch_failed", 2, "bytes=00000002 writes=0", "--status")
        self.assertEqual(events[0]["event"], "diag_switch_failed")

    def test_existing_diag_users_keep_their_mode(self):
        for scenario in ("busy", "usb"):
            with self.subTest(scenario=scenario):
                events = self.run_tool(scenario, 2, "", "--status")
                self.assertEqual(events[0]["event"], "diag_not_idle")

    def test_restore_and_skip_old(self):
        self.run_tool("restore", 0, "bytes=00000002 writes=3",
                      "--restore", "--with-opmode", *APPROVAL)
        self.run_tool("apply", 0, "bytes=00000002 writes=0", "--restore", *APPROVAL)

    def test_preflight_has_no_side_effects(self):
        for scenario, state, flag in (
            ("mismatch", "bytes=00000902 writes=0", "--apply"),
            ("mismatch", "bytes=00000902 writes=0", "--restore"),
            ("already", "bytes=01030102 writes=0", "--apply"),
            ("wide", "bytes=00000702 writes=0", "--apply"),
            ("missing", "bytes=0000--02 writes=0", "--apply"),
            ("open_read_fail", "bytes=00000002 writes=0", "--apply"),
            ("read_fail", "bytes=00000002 writes=0", "--apply"),
        ):
            with self.subTest(scenario=scenario, flag=flag):
                self.run_tool(scenario, 1, state, flag, *APPROVAL)

    def test_failure_after_an_earlier_write(self):
        for scenario, writes in (("open_fail", 2), ("short_write", 4),
                                 ("close_fail", 4), ("lost_put_ack", 6),
                                 ("put_errno", 5), ("bad_readback", 4)):
            with self.subTest(scenario=scenario):
                self.run_tool(scenario, 1, f"bytes=00000002 writes={writes}", "--apply", *APPROVAL)

    def test_incomplete_rollback_has_distinct_exit(self):
        self.run_tool("rollback_fail", 3, "bytes=00__0002 writes=4", "--apply", *APPROVAL)

    def test_restore_failure_only_writes_old(self):
        events = self.run_tool("restore_short", 1, "bytes=01000002 writes=3",
                               "--restore", *APPROVAL)
        recovered = [e["readback"] for e in events if e["event"] == "rollback_readback"]
        self.assertEqual(recovered, ["00"])

    def test_second_instance_sends_nothing(self):
        with BINARY.with_name(".session.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            events = self.run_tool("no_diag", 2, "", "--status")
            self.assertEqual(events, [{"event": "session_setup_failed"}])


if __name__ == "__main__":
    unittest.main(verbosity=2)
