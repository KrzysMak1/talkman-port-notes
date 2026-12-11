#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import unittest

BUILD = Path(os.environ["TALKMAN_TEST_DIR"])
BINARY = BUILD / "fake_efs_ims_set"
DIAG_STATUS = BUILD / ".diag-status"
DIAG_TABLE = BUILD / ".diag-table"
APPROVAL = ("--i-have-owner-approval", "20261206-ims-minimal")


class EfsTest(unittest.TestCase):
    def run_tool(self, scenario, expected_rc, expected_state, *args, enabled=True):
        env = dict(os.environ, EFS_TEST_SCENARIO=scenario, EFS_TEST_ENABLE=str(int(enabled)))
        DIAG_STATUS.write_text(f"logging_mode: {2 if scenario == 'busy' else 1}\n"
                               f"usb_connected: {int(scenario == 'usb')}\n")
        table = ["Client ids: Modem: 0, LPASS: 1, WCNSS: 2, APPS: 3",
                 "i: 0, cmd_code: ff, subsys_id: 13, client: 0, "
                 "cmd_code_lo: 2, cmd_code_hi: 26, process_id: -1"]
        if scenario != "spc_unrouted":
            table.append("i: 1, cmd_code: ff, subsys_id: ff, client: 0, "
                         "cmd_code_lo: 41, cmd_code_hi: 41, process_id: -1")
        if scenario == "spc_duplicate":
            table.append("i: 2, cmd_code: 41, subsys_id: 30, client: 0, "
                         "cmd_code_lo: 3030, cmd_code_hi: 3030, process_id: -1")
        DIAG_TABLE.write_text("\n".join(table) + "\n")
        proc = subprocess.run([BINARY, *args], env=env, text=True, capture_output=True, timeout=30)
        self.assertEqual(proc.returncode, expected_rc, (proc.stdout, proc.stderr))
        self.assertEqual(proc.stderr.strip(), expected_state)
        events = [json.loads(line) for line in proc.stdout.splitlines()]
        self.assertTrue(events)
        for event in events:
            if event.get("readback") is not None:
                self.assertEqual(event["sha256"],
                                 hashlib.sha256(bytes.fromhex(event["readback"])).hexdigest())
        return events

    def apply(self, scenario, rc, state, *flags):
        return self.run_tool(scenario, rc, state, "--apply", *flags, *APPROVAL)

    def test_status(self):
        events = self.run_tool("status", 0, "bytes=00000002 spc=0 put=0 open=0 write=0",
                               "--status", enabled=False)
        self.assertEqual([e["readback"] for e in events if e["event"] == "status"],
                         ["00", "00", "00", "02"])

    def test_gate_and_no_arbitrary_inputs(self):
        for args in (("--apply",), ("--restore",), ("--status", "--with-opmode"),
                     ("--apply", *APPROVAL, "/nv/item_files/ims/IMS_enable"),
                     ("--apply", *APPROVAL, "--spc", "000001"),
                     ("--apply", "--i-have-owner-approval", "wrong")):
            with self.subTest(args=args):
                self.run_tool("no_diag", 2, "", *args)
        self.run_tool("no_diag", 2, "", "--apply", *APPROVAL, enabled=False)

    def test_spc_failures_do_not_send_writes(self):
        for scenario, outcome, reply in (
            ("spc_rejected", "rejected", "4100"),
            ("spc_lockout", "locked", "42"),
            ("spc_security", "locked", "47"),
            ("spc_malformed", "malformed", None),
            ("spc_silent", "unanswered", None),
        ):
            with self.subTest(scenario=scenario):
                events = self.apply(scenario, 1, "bytes=00000002 spc=1 put=0 open=0 write=0")
                spc = [e for e in events if e["event"] == "spc"]
                self.assertEqual([(e["outcome"], e["reply"]) for e in spc], [(outcome, reply)])

    def test_spc_requires_unique_modem_route(self):
        for scenario in ("spc_unrouted", "spc_duplicate"):
            with self.subTest(scenario=scenario):
                events = self.apply(scenario, 1, "bytes=00000002 spc=0 put=0 open=0 write=0")
                self.assertIn("diag_write_route_unverified",
                              [e.get("transport") for e in events])

    def test_incomplete_rollback_has_distinct_exit(self):
        self.apply("rollback_fail", 3, "bytes=00__0002 spc=1 put=3 open=2 write=2")

    def test_regular_file_never_uses_put(self):
        self.apply("regular", 0, "bytes=01030102 spc=1 put=2 open=1 write=1")

    def test_both_methods_when_put_works(self):
        events = self.apply("both", 0, "bytes=01030102 spc=1 put=1 open=2 write=2")
        proved = [e["method"] for e in events if e["event"] == "write_method" and
                  e["outcome"] == "verified"]
        self.assertEqual(proved, ["put", "open_write_close", "open_write_close"])

    def test_put_silent_and_alternative_open_on_item(self):
        events = self.apply("put_silent", 0, "bytes=01030105 spc=1 put=1 open=4 write=4",
                            "--with-opmode")
        steps = [(e["method"], e["outcome"]) for e in events if e["event"] == "write_method"]
        self.assertEqual(steps, [("put", "unchanged")] + [("open_write_close", "verified")] * 4)
        self.assertTrue(any(e.get("error") == "no_matching_reply" and e["op"] == 38
                            for e in events))

    def test_neither_method(self):
        events = self.apply("no_methods", 1, "bytes=00000002 spc=1 put=1 open=1 write=0")
        self.assertEqual([e["outcome"] for e in events if e["event"] == "write_method"],
                         ["unchanged", "unchanged"])

    def test_open_timeout_does_not_reuse_uncorrelatable_open(self):
        self.apply("open_silent", 3, "bytes=00000002 spc=1 put=1 open=1 write=0")

    def test_rollback_after_truncation_in_reverse_order(self):
        events = self.apply("short_write", 1, "bytes=00000002 spc=1 put=2 open=2 write=2")
        restored = [e["path"] for e in events if e["event"] == "rollback_readback" and
                    e["readback"] == "00"]
        self.assertEqual(restored, ["/nv/item_files/modem/mmode/voice_domain_pref",
                                    "/nv/item_files/ims/IMS_enable"])

    def test_write_timeout_uses_put_to_recover_truncated_item(self):
        self.apply("write_silent", 1, "bytes=00000002 spc=1 put=3 open=1 write=1")

    def test_close_error_and_bad_readback_roll_back(self):
        for scenario in ("close_fail", "bad_readback"):
            with self.subTest(scenario=scenario):
                self.apply(scenario, 1, "bytes=00000002 spc=1 put=2 open=2 write=2")

    def test_put_error_is_reported_before_fallback(self):
        events = self.apply("item_refused", 0, "bytes=01030102 spc=1 put=1 open=3 write=3")
        errors = [(e["op"], e["code"]) for e in events if e["event"] == "protocol_error"]
        self.assertIn((38, 0x13), errors)

    def test_lost_put_ack_changed_item_without_trying_forward_open(self):
        self.apply("lost_put_ack", 1, "bytes=00000002 spc=1 put=2 open=0 write=0")

    def test_restore_and_skip_old(self):
        self.run_tool("restore", 0, "bytes=00000002 spc=1 put=1 open=2 write=2",
                      "--restore", "--with-opmode", *APPROVAL)
        self.run_tool("both", 0, "bytes=00000002 spc=0 put=0 open=0 write=0",
                      "--restore", *APPROVAL)

    def test_preflight_has_no_side_effects(self):
        for scenario, prior in (("mismatch", "00000902"), ("already", "01030102"),
                                ("wide", "00000702"), ("missing", "0000--02"),
                                ("open_read_fail", "00000002"), ("read_fail", "00000002")):
            with self.subTest(scenario=scenario):
                self.apply(scenario, 1, f"bytes={prior} spc=0 put=0 open=0 write=0")

    def test_existing_diag_users_keep_their_mode(self):
        for scenario in ("busy", "usb"):
            with self.subTest(scenario=scenario):
                events = self.run_tool(scenario, 2, "", "--status")
                self.assertEqual(events[0]["event"], "diag_not_idle")
        self.run_tool("switch_failed", 2, "bytes=00000002 spc=0 put=0 open=0 write=0", "--status")

    def test_second_instance_sends_nothing(self):
        with BINARY.with_name(".session.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            events = self.run_tool("no_diag", 2, "", "--status")
            self.assertEqual(events, [{"event": "session_setup_failed"}])


if __name__ == "__main__":
    unittest.main(verbosity=2)
