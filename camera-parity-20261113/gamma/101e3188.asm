101e3188: push.w       {r4, r5, r6, r7, fp, lr}
101e318c: add.w        fp, sp, #0x10
101e3190: sub          sp, #0x18
101e3192: mov          r6, r0
101e3194: ldr          r5, [r6, #0x34]
101e3196: movs         r4, #0
101e3198: mov          r7, r1
101e319a: cbz          r5, #0x101e31b4
101e319c: movs         r1, #1
101e319e: mov          r0, r5
101e31a0: bl           #0x100a7ef8
101e31a4: cbz          r0, #0x101e31b4
101e31a6: ldrb.w       r3, [r5, #0x28]
101e31aa: mov          r4, r5
101e31ac: cbz          r3, #0x101e31b4
101e31ae: ldr          r3, [r5, #0x10]
101e31b0: adds         r3, r3, #1
101e31b2: str          r3, [r5, #0x10]
101e31b4: ldrb         r3, [r7, #4]
101e31b6: strb.w       r3, [r6, #0xec]
101e31ba: ldrb         r3, [r7, #5]
101e31bc: strb.w       r3, [r6, #0xed]
101e31c0: ldrb         r3, [r7, #6]
101e31c2: strb.w       r3, [r6, #0xee]
101e31c6: ldrb         r3, [r7, #7]
101e31c8: strb.w       r3, [r6, #0xef]
101e31cc: ldrh         r3, [r7, #8]
101e31ce: strh.w       r3, [r6, #0xf0]
101e31d2: ldrh         r3, [r7, #0xa]
101e31d4: strh.w       r3, [r6, #0xf2]
101e31d8: ldrh         r3, [r7, #0xc]
101e31da: strh.w       r3, [r6, #0xf4]
101e31de: ldrh         r3, [r7, #0xe]
101e31e0: strh.w       r3, [r6, #0xf6]
101e31e4: ldr          r0, [r6, #0x34]
101e31e6: cbz          r0, #0x101e320a
101e31e8: ldrb.w       r3, [r0, #0x28]
101e31ec: cbz          r3, #0x101e320a
101e31ee: movs         r3, #0
101e31f0: str          r3, [sp, #0x10]
101e31f2: movs         r3, #2
101e31f4: str          r3, [sp, #0xc]
101e31f6: movs         r3, #0x10
101e31f8: str          r3, [sp, #4]
101e31fa: movs         r3, #0xb
101e31fc: str          r3, [sp]
101e31fe: movs         r3, #2
101e3200: movs         r2, #0xa
101e3202: movs         r1, #1
101e3204: str          r7, [sp, #8]
101e3206: bl           #0x100a6ed8
101e320a: cbz          r4, #0x101e3220
101e320c: ldrb.w       r3, [r4, #0x28]
101e3210: cbz          r3, #0x101e3218
101e3212: ldr          r3, [r4, #0x10]
101e3214: subs         r3, r3, #1
101e3216: str          r3, [r4, #0x10]
101e3218: movs         r0, #0
101e321a: add          sp, #0x18
101e321c: pop.w        {r4, r5, r6, r7, fp, pc}
101e3220: movs         r0, #0
101e3222: add          sp, #0x18
101e3224: pop.w        {r4, r5, r6, r7, fp, pc}
