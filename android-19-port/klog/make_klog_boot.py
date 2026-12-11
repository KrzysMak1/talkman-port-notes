#!/usr/bin/env python3
"""Copy a boot.img (header v0) adding `talkman_klog=1` to its cmdline; recompute the header id
exactly like mkbootimg (SHA-1 over kernel,size,ramdisk,size,second,size,dt-size 0). Nothing else changes.
Usage: make_klog_boot.py IN OUT"""
import hashlib, struct, sys
d = bytearray(open(sys.argv[1], 'rb').read())
assert d[:8] == b'ANDROID!'
ks, ka, rs, ra, ss, sa, ta, ps = struct.unpack_from('<8I', d, 8)
assert struct.unpack_from('<I', d, 40)[0] == 0, 'expected header version 0'
cmd = bytes(d[64:576]).split(b'\0')[0]
assert b'talkman_klog' not in cmd
new = cmd + b' talkman_klog=1'
assert len(new) <= 510, len(new)           # [511] must stay NUL (lk2nd), see BoardConfig m190
d[64:576] = new.ljust(512, b'\0')
pg = lambda n: (n + ps - 1) // ps * ps
k = d[ps:ps + ks]; r = d[ps + pg(ks):ps + pg(ks) + rs]; s2 = d[ps + pg(ks) + pg(rs):ps + pg(ks) + pg(rs) + ss]
h = hashlib.sha1()
for blob, n in ((k, ks), (r, rs), (s2, ss)):
    h.update(blob); h.update(struct.pack('<I', n))
h.update(struct.pack('<I', 0))                # empty dt (mkbootimg update_sha(None)), as in v11/18.1
old_id = bytes(d[576:608])
d[576:608] = h.digest().ljust(32, b'\0')
open(sys.argv[2], 'wb').write(d)
print('cmdline', new.decode()); print('old id matches recomputed scheme:', old_id[:20] == h.digest())
