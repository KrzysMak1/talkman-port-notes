#!/usr/bin/env python3
"""golden-check.py LumiaHwJpegTest.java <hex from C> <zoom hex from C>: both golden strings of the JUnit test equal the
bytes of struct talkman_hwjpeg_params printed by the C host test."""
import re, sys
t = open(sys.argv[1]).read()
body = t.split('paramsMatchTheCStruct')[1].split('unscaledWindowsGoToTheEngine')[0]
asserts = re.findall(r'assertEquals\(("48574a50".*?),\s*hex\((\w)\)\)', body, re.S)
gold = [''.join(re.findall(r'"([0-9a-f]{8})"', a)) for a, _ in asserts]
print('java goldens:', len(gold)); sys.exit(0 if gold == [sys.argv[2], sys.argv[3]] else 1)
