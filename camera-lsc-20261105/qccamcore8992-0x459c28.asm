00459c28: push.w       {r4, r5, fp, lr}
00459c2c: add.w        fp, sp, #8
00459c30: mov          r5, r1
00459c32: ldr          r3, [r5]
00459c34: mov          r4, r0
00459c36: movs         r2, #4
00459c38: ldr          r3, [r3]
00459c3a: adds         r1, r4, #4
00459c3c: mov          r0, r5
00459c3e: blx          r3
00459c40: ldr          r3, [r5]
00459c42: movs         r2, #4
00459c44: add.w        r1, r4, #8
00459c48: ldr          r3, [r3]
00459c4a: mov          r0, r5
00459c4c: blx          r3
00459c4e: ldr          r3, [r5]
00459c50: movs         r2, #4
00459c52: add.w        r1, r4, #0xc
00459c56: ldr          r3, [r3]
00459c58: mov          r0, r5
00459c5a: blx          r3
00459c5c: ldr          r3, [r5]
00459c5e: movs         r2, #4
00459c60: add.w        r1, r4, #0x10
00459c64: ldr          r3, [r3]
00459c66: mov          r0, r5
00459c68: blx          r3
00459c6a: ldr          r3, [r5]
00459c6c: movs         r2, #4
00459c6e: add.w        r1, r4, #0x14
00459c72: ldr          r3, [r3]
00459c74: mov          r0, r5
00459c76: blx          r3
00459c78: ldr          r3, [r5]
00459c7a: movs         r2, #4
00459c7c: add.w        r1, r4, #0x18
00459c80: ldr          r3, [r3]
00459c82: mov          r0, r5
00459c84: blx          r3
00459c86: ldr          r3, [r5]
00459c88: mov          r0, r5
00459c8a: ldr          r3, [r3, #4]
00459c8c: blx          r3
00459c8e: pop.w        {r4, r5, fp, pc}
