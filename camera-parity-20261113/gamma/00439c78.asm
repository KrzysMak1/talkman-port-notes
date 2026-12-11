00439c78: push.w       {r3, r4, fp, lr}
00439c7c: add.w        fp, sp, #8
00439c80: mov          r4, r0
00439c82: cbz          r4, #0x439c94
00439c84: ldr          r3, [r4]
00439c86: movs         r1, #0
00439c88: ldr          r3, [r3, #0x4c]
00439c8a: blx          r3
00439c8c: mov          r1, r4
00439c8e: movs         r0, #0x5c
00439c90: bl           #0x426a8c
00439c94: pop.w        {r3, r4, fp, pc}
