101e3ebc: push.w       {r3, r4, fp, lr}
101e3ec0: add.w        fp, sp, #8
101e3ec4: mov          r4, r0
101e3ec6: subs         r2, r1, #1
101e3ec8: movs         r0, #0
101e3eca: cmp          r2, #3
101e3ecc: bhi          #0x101e3ee2
101e3ece: tbb          [pc, r2]
101e3ed2: lsls         r2, r0, #8
101e3ed4: lsls         r2, r0, #0x14
101e3ed6: movs         r0, #0
101e3ed8: pop.w        {r3, r4, fp, pc}
101e3edc: mov          r0, r4
101e3ede: bl           #0x101e3f50
101e3ee2: pop.w        {r3, r4, fp, pc}
