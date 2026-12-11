00511d10: push.w       {r3, r4, fp, lr}
00511d14: add.w        fp, sp, #8
00511d18: adds         r0, #0x10
00511d1a: ldr          r3, [r0, #8]
00511d1c: movs         r4, #0
00511d1e: cbnz         r3, #0x511d2a
00511d20: ldr          r3, [sp, #0x10]
00511d22: strd         r1, r2, [r0, #4]
00511d26: str          r0, [r3]
00511d28: b            #0x511d2c
00511d2a: movs         r4, #0x20
00511d2c: mov          r0, r4
00511d2e: pop.w        {r3, r4, fp, pc}
