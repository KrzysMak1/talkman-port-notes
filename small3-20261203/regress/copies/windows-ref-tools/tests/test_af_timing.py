import sys
import unittest
from dataclasses import asdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from af_timing import elapsed_ms, parse_scans, table


# Wybrane wpisy z flash-exp/logcat.txt, w kolejności z pliku.
EXCERPT = """11-29 15:49:01.703   660 20818 I TalkmanWindowsAF: ORIGINAL_AF_BEGIN mode=single controls=1 frame=11 physical=901 ROI=1122/842/2745/2059 grid=14x14 pixels=28616 generation=11 touch=0 requested=0/0/0/0 aux=measured-global-histogram-when-matched
11-29 15:49:02.123   660 20818 I TalkmanWindowsAF: ORIGINAL_LENS_ACK frame=17 physical=860 settling_ms=20 native_index=721
11-29 15:49:02.123   660 20818 I TalkmanWindowsAF: ORIGINAL_AF_STATE mode=single frame=17 state=2 physical=860 inputAccepted=1 generation=11
11-29 15:49:05.184   660 20818 I TalkmanWindowsAF: ORIGINAL_LENS_ACK frame=63 physical=1265 settling_ms=20 native_index=250
11-29 15:49:05.185   660 20818 I TalkmanWindowsAF: ORIGINAL_AF_STATE mode=single frame=63 state=4 physical=1265 inputAccepted=1 generation=11
11-29 15:49:07.884   660 20818 I TalkmanWindowsAF: ORIGINAL_LENS_ACK frame=103 physical=901 settling_ms=20 native_index=673
11-29 15:49:07.884   660 20818 I TalkmanWindowsAF: ORIGINAL_AF_BEGIN mode=single controls=1 frame=103 physical=901 ROI=1122/842/2745/2059 grid=14x14 pixels=28616 generation=103 touch=0 requested=0/0/0/0 aux=measured-global-histogram-when-matched
11-29 15:49:11.582   660 20818 I TalkmanWindowsAF: ORIGINAL_LENS_ACK frame=186 physical=1371 settling_ms=20 native_index=127
11-29 15:49:11.660   660 20818 I TalkmanWindowsAF: ORIGINAL_AF_STATE mode=single frame=189 state=5 physical=1371 inputAccepted=1 generation=103"""


class AfTimingTest(unittest.TestCase):
    def test_same_and_later_terminal_frame(self):
        first, second = parse_scans(EXCERPT.splitlines())
        self.assertEqual(first.start, '11-29 15:49:01.703')
        self.assertEqual((first.moves, first.final_dac, first.final_state, first.duration_ms),
                         (2, 1265, 4, 3482))
        self.assertTrue(first.same_frame)
        self.assertEqual(first.status, 'completed')
        self.assertIsNone(first.abort_reason)
        self.assertEqual((second.moves, second.final_dac, second.final_state, second.duration_ms),
                         (1, 1371, 5, 3776))
        self.assertFalse(second.same_frame)

    def test_truncated_log_without_terminal(self):
        first, = parse_scans(EXCERPT.splitlines()[:3])
        self.assertEqual(first.moves, 1)
        self.assertEqual(first.final_dac, 860)
        self.assertEqual(asdict(first)['status'], 'truncated')
        self.assertIn('truncated', table([first]))
        self.assertIsNone(first.final_state)
        self.assertIsNone(first.duration_ms)
        self.assertIsNone(first.same_frame)

    def test_other_thread_and_stale_generation_ignored(self):
        lines = EXCERPT.splitlines()
        first, = parse_scans([lines[0], lines[1].replace('20818', '20819'),
                              lines[4].replace('generation=11', 'generation=9'), lines[4]])
        self.assertEqual(first.moves, 0)
        self.assertEqual(first.final_dac, 1265)
        self.assertIsNone(first.same_frame)

    def test_year_rollover(self):
        self.assertEqual(elapsed_ms('12-31 23:59:59.999', '01-01 00:00:00.002'), 3)

    def test_restore_aborts_only_its_stream_and_ignores_later_ack(self):
        lines = EXCERPT.splitlines()
        restore = lines[2].split("ORIGINAL_AF_STATE")[0] + "RESTORE_NATIVE"
        other = lines[0].replace("20818", "20819")
        first, second = parse_scans([lines[0], other, lines[1], restore, lines[3], lines[4]])
        self.assertEqual((first.status, first.abort_reason, first.moves, first.final_state),
                         ('aborted', 'RESTORE_NATIVE', 1, None))
        self.assertEqual(second.status, 'truncated')
        self.assertIn('aborted', table([first]))

    def test_new_begin_aborts_old_scan_ack_has_no_generation(self):
        lines = EXCERPT.splitlines()
        first, second = parse_scans([lines[0], lines[6], lines[4], lines[7], lines[8]])
        self.assertEqual((first.status, first.abort_reason, first.moves),
                         ('aborted', 'ORIGINAL_AF_BEGIN', 0))
        self.assertEqual((second.generation, second.status, second.moves, second.final_state),
                         (103, 'completed', 1, 5))

    def test_begin_with_incomplete_payload_stops_the_previous_scan(self):
        lines = EXCERPT.splitlines()
        malformed = lines[6].split("mode=")[0]
        first, = parse_scans([lines[0], malformed, lines[1], lines[4]])
        self.assertEqual((first.status, first.moves, first.final_state), ('aborted', 0, None))
