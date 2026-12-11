#!/usr/bin/env python3
"""Uruchamia tel2/gaps test-phones.py bez terminala: numery z plików prywatnych,
a przy braku Infinixa pomija jego zrzut ustawień (tylko dla prób jednego telefonu)."""
import getpass, importlib.util, os, subprocess, sys
W = '$WORK'
spec = importlib.util.spec_from_file_location('tp', W + '/tel2-20261206/gaps/tests/test-phones.py')
tp = importlib.util.module_from_spec(spec); sys.argv = ['test-phones.py'] + sys.argv[1:]; spec.loader.exec_module(tp)
LF = os.path.expanduser('~/Lumia950/projekt/work/android-19-port/telephony-20261206/.lumia_num')
nums = {'Lumii': open(LF).read().strip() if os.path.exists(LF) else '', 'Infinixa': '<PHONE>'}
getpass.getpass = lambda prompt='': next(v for k, v in nums.items() if k in prompt)
sys.stdin.isatty = lambda: True
present = subprocess.run(['adb', 'devices'], capture_output=True, text=True).stdout
if tp.INFINIX not in present:
    orig = tp.snapshot
    tp.snapshot = lambda d: None if d == tp.INFINIX else orig(d)
tp.main()
