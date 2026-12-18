#!/usr/bin/env python3
"""Relative paths whose content differs (or exists on one side only) between two trees, sorted."""
import os, sys, filecmp
a, b = sys.argv[1:3]
out = []
def walk(rel=''):
    d = filecmp.dircmp(os.path.join(a, rel), os.path.join(b, rel))
    out.extend(os.path.join(rel, n) for n in d.diff_files + d.left_only + d.right_only + d.funny_files)
    for s in d.common_dirs: walk(os.path.join(rel, s))
walk()
print('\n'.join(sorted(out)))
