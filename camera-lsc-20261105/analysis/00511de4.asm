00511de4: push.w       {r4, r5, fp, lr}
00511de8: add.w        fp, sp, #8
00511dec: mov          r5, r0
00511dee: movs         r0, #0
00511df0: cmp          r1, #4
00511df2: bge          #0x511e30
00511df4: rsb          r3, r1, r1, lsl #6
00511df8: add.w        r4, r5, r3, lsl #4
00511dfc: movw         r3, #0x4ef0
00511e00: add          r3, r4
00511e02: str          r3, [r2]
00511e04: rsb          r3, r1, r1, lsl #6
00511e08: add.w        r1, r5, r3, lsl #5
00511e0c: add.w        r3, r1, #0xff0
00511e10: str          r3, [r2, #4]
00511e12: add.w        r3, r4, #0x30
00511e16: str          r3, [r2, #8]
00511e18: movw         r3, #0x2f70
00511e1c: add          r3, r1
00511e1e: str          r3, [r2, #0xc]
00511e20: ldrd         r3, r1, [r5, #0x20]
00511e24: mul          r3, r1, r3
00511e28: str          r3, [r2, #0x14]
00511e2a: movs         r3, #1
00511e2c: strb         r3, [r2, #0x10]
00511e2e: b            #0x511e32
00511e30: movs         r0, #0xe
00511e32: pop.w        {r4, r5, fp, pc}
