101e336c: push.w       {r4, r5, r6, r7, fp, lr}
101e3370: add.w        fp, sp, #0x10
101e3374: sub          sp, #0x18
101e3376: mov          r6, r0
101e3378: ldr          r5, [r6, #0x34]
101e337a: movs         r4, #0
101e337c: mov          r7, r1
101e337e: cbz          r5, #0x101e3398
101e3380: movs         r1, #1
101e3382: mov          r0, r5
101e3384: bl           #0x100a7ef8
101e3388: cbz          r0, #0x101e3398
101e338a: ldrb.w       r3, [r5, #0x28]
101e338e: mov          r4, r5
101e3390: cbz          r3, #0x101e3398
101e3392: ldr          r3, [r5, #0x10]
101e3394: adds         r3, r3, #1
101e3396: str          r3, [r5, #0x10]
101e3398: ldrh         r3, [r7, #4]
101e339a: strh.w       r3, [r6, #0x9c]
101e339e: ldrh         r3, [r7, #6]
101e33a0: strh.w       r3, [r6, #0x9e]
101e33a4: ldrh         r3, [r7, #8]
101e33a6: strh.w       r3, [r6, #0xa0]
101e33aa: ldrh         r3, [r7, #0xa]
101e33ac: strh.w       r3, [r6, #0xa2]
101e33b0: ldr          r3, [r7, #0xc]
101e33b2: str.w        r3, [r6, #0xa4]
101e33b6: ldr          r0, [r6, #0x34]
101e33b8: cbz          r0, #0x101e33dc
101e33ba: ldrb.w       r3, [r0, #0x28]
101e33be: cbz          r3, #0x101e33dc
101e33c0: movs         r3, #0
101e33c2: str          r3, [sp, #0x10]
101e33c4: movs         r3, #2
101e33c6: str          r3, [sp, #0xc]
101e33c8: movs         r3, #0x10
101e33ca: str          r3, [sp, #4]
101e33cc: movs         r3, #0xb
101e33ce: str          r3, [sp]
101e33d0: movs         r3, #2
101e33d2: movs         r2, #0xc
101e33d4: movs         r1, #1
101e33d6: str          r7, [sp, #8]
101e33d8: bl           #0x100a6ed8
101e33dc: cbz          r4, #0x101e33f2
101e33de: ldrb.w       r3, [r4, #0x28]
101e33e2: cbz          r3, #0x101e33ea
101e33e4: ldr          r3, [r4, #0x10]
101e33e6: subs         r3, r3, #1
101e33e8: str          r3, [r4, #0x10]
101e33ea: movs         r0, #0
101e33ec: add          sp, #0x18
101e33ee: pop.w        {r4, r5, r6, r7, fp, pc}
101e33f2: movs         r0, #0
101e33f4: add          sp, #0x18
101e33f6: pop.w        {r4, r5, r6, r7, fp, pc}
