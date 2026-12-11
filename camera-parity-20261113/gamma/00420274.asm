00420274: push.w       {r4, r5, r6, fp, lr}
00420278: add.w        fp, sp, #0xc
0042027c: bl           #0x4018dc
00420280: sub          sp, #0x20
00420282: mov          r6, r0
00420284: ldr          r3, [r6, #0x10]
00420286: mov          r5, r1
00420288: cbnz         r3, #0x42028e
0042028a: ldr          r0, [pc, #0x98] ; 0xfffffefe
0042028c: b            #0x420316
0042028e: movs         r2, #0x30
00420290: movs         r1, #0
00420292: mov          r0, r5
00420294: bl           #0x401040
00420298: movs         r4, #1
0042029a: str          r4, [r5]
0042029c: ldr          r3, [r6, #0x10]
0042029e: add          r1, sp, #8
004202a0: mov          r0, r3
004202a2: ldr          r3, [r3]
004202a4: ldr.w        r3, [r3, #0x6b0]
004202a8: blx          r3
004202aa: cbnz         r0, #0x420314
004202ac: ldrh.w       r3, [sp, #0xa]
004202b0: ldr          r0, [pc, #0x6c] ; 0x10624dd3
004202b2: strb         r4, [r5, #4]
004202b4: lsls         r1, r3, #8
004202b6: mov.w        r4, #0x100
004202ba: smull        r3, r2, r1, r0
004202be: str          r4, [r5, #0x10]
004202c0: asrs         r3, r2, #6
004202c2: strd         r3, r4, [r5, #0x14]
004202c6: ldrh.w       r3, [sp, #0xe]
004202ca: lsls         r2, r3, #8
004202cc: smull        r3, r1, r2, r0
004202d0: asrs         r3, r1, #6
004202d2: str          r3, [r5, #0x1c]
004202d4: ldr          r3, [sp, #0x10]
004202d6: mov          r1, sp
004202d8: str          r3, [r5, #8]
004202da: ldr          r3, [sp, #0x14]
004202dc: str          r3, [r5, #0xc]
004202de: mov.w        r3, #0x7d00
004202e2: str          r3, [r5, #0x20]
004202e4: movs         r3, #0x64
004202e6: str          r3, [sp]
004202e8: ldr          r3, [r6, #0x10]
004202ea: mov          r0, r3
004202ec: ldr          r3, [r3]
004202ee: ldr.w        r3, [r3, #0x7b0]
004202f2: blx          r3
004202f4: ldr          r3, [sp]
004202f6: add.w        r1, r5, #0x28
004202fa: str          r3, [r5, #0x24]
004202fc: ldr          r3, [r6, #0x10]
004202fe: mov          r0, r3
00420300: ldr          r3, [r3]
00420302: ldr.w        r3, [r3, #0x6b8]
00420306: blx          r3
00420308: ldrb.w       r3, [r5, #0x28]
0042030c: cbz          r3, #0x420314
0042030e: mov.w        r3, #0x7d0
00420312: str          r3, [r5, #0x2c]
00420314: movs         r0, #0
00420316: add          sp, #0x20
00420318: bl           #0x4018f4
0042031c: pop.w        {r4, r5, r6, fp, pc}
