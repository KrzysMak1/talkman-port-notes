004db25c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004db260: add.w        fp, sp, #0x1c
004db264: sub          sp, #0x1c
004db266: mov          sb, r0
004db268: ldr          r0, [sp, #0x58]
004db26a: mov          r4, r3
004db26c: strd         r1, r2, [sp, #0x10]
004db270: movs         r3, #0
004db272: add          r2, sp, #8
004db274: movw         r1, #0xc741
004db278: str          r3, [sp, #8]
004db27a: bl           #0x4daf0c
004db27e: mov          sl, r0
004db280: cbnz         r0, #0x4db28c
004db282: mvn          r0, #0x104
004db286: add          sp, #0x1c
004db288: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004db28c: ldrb.w       r2, [sp, #0x54]
004db290: ldr          r3, [sp, #0x4c]
004db292: ldr          r1, [sp, #0x50]
004db294: str          r2, [sp, #4]
004db296: ldr.w        r2, [sb, #4]
004db29a: mul          r7, r3, r1
004db29e: add.w        r0, r2, #0xd8
004db2a2: ldr          r2, [sp, #0x48]
004db2a4: str          r1, [sp]
004db2a6: ldr          r1, [sp, #0x44]
004db2a8: bl           #0x4dbe50
004db2ac: ldr          r3, [sp, #8]
004db2ae: cmp          r0, r3
004db2b0: bls          #0x4db2ba
004db2b2: ldr          r0, [pc, #0x214] ; literal 0xfffffefa
004db2b4: add          sp, #0x1c
004db2b6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004db2ba: ldr.w        r3, [sb, #4]
004db2be: movs         r2, #4
004db2c0: mov          r0, sl
004db2c2: add.w        r1, r3, #0xd8
004db2c6: bl           #0x4010e0
004db2ca: ldr.w        r3, [sb, #4]
004db2ce: movs         r2, #0x10
004db2d0: add.w        r0, sl, #4
004db2d4: add.w        r1, r3, #0xdc
004db2d8: bl           #0x4010e0
004db2dc: ldr.w        r3, [sb, #4]
004db2e0: movs         r2, #0x48
004db2e2: add.w        r0, sl, #0x14
004db2e6: add.w        r1, r3, #0x120
004db2ea: bl           #0x4010e0
004db2ee: ldr.w        r3, [sb, #4]
004db2f2: movs         r2, #4
004db2f4: add.w        r0, sl, #0x5c
004db2f8: add.w        r1, r3, #0x240
004db2fc: bl           #0x4010e0
004db300: ldr.w        r3, [sb, #4]
004db304: add.w        r8, sl, #0x60
004db308: mov          r1, r4
004db30a: ldr.w        r2, [r3, #0x244]
004db30e: mov          r0, r8
004db310: bl           #0x4010e0
004db314: mov.w        r5, #0xff0000
004db318: mov.w        r6, #0xff00
004db31c: cbz          r7, #0x4db346
004db31e: mov          r4, r8
004db320: mov          lr, r7
004db322: ldr          r3, [r4]
004db324: and.w        r2, r3, r5
004db328: orr.w        r2, r2, r3, lsr #16
004db32c: str          r3, [sp, #0xc]
004db32e: mov          r1, r3
004db330: ands         r3, r6
004db332: orr.w        r1, r3, r1, lsl #16
004db336: lsls         r0, r1, #8
004db338: orr.w        r2, r0, r2, lsr #8
004db33c: str          r2, [r4], #4
004db340: subs.w       lr, lr, #1
004db344: bne          #0x4db322
004db346: ldr.w        r2, [sb, #4]
004db34a: ldr.w        r3, [r2, #0x244]
004db34e: add.w        r1, r2, #0xec
004db352: movs         r2, #0x10
004db354: add          r8, r3
004db356: mov          r0, r8
004db358: bl           #0x4010e0
004db35c: ldr.w        r3, [sb, #4]
004db360: movs         r2, #0x48
004db362: add.w        r0, r8, #0x10
004db366: add.w        r1, r3, #0x168
004db36a: bl           #0x4010e0
004db36e: ldr.w        r3, [sb, #4]
004db372: movs         r2, #4
004db374: add.w        r0, r8, #0x58
004db378: add.w        r1, r3, #0x240
004db37c: bl           #0x4010e0
004db380: ldr.w        r3, [sb, #4]
004db384: ldr          r1, [sp, #0x40]
004db386: add.w        r8, r8, #0x5c
004db38a: ldr.w        r2, [r3, #0x244]
004db38e: mov          r0, r8
004db390: bl           #0x4010e0
004db394: cbz          r7, #0x4db3be
004db396: mov          r4, r8
004db398: mov          lr, r7
004db39a: ldr          r3, [r4]
004db39c: and.w        r2, r3, r5
004db3a0: orr.w        r2, r2, r3, lsr #16
004db3a4: str          r3, [sp, #0xc]
004db3a6: mov          r1, r3
004db3a8: ands         r3, r6
004db3aa: orr.w        r1, r3, r1, lsl #16
004db3ae: lsls         r0, r1, #8
004db3b0: orr.w        r2, r0, r2, lsr #8
004db3b4: str          r2, [r4], #4
004db3b8: subs.w       lr, lr, #1
004db3bc: bne          #0x4db39a
004db3be: ldr.w        r2, [sb, #4]
004db3c2: ldr.w        r3, [r2, #0x244]
004db3c6: add.w        r1, r2, #0xfc
004db3ca: movs         r2, #0x10
004db3cc: add          r8, r3
004db3ce: mov          r0, r8
004db3d0: bl           #0x4010e0
004db3d4: ldr.w        r3, [sb, #4]
004db3d8: movs         r2, #0x48
004db3da: add.w        r0, r8, #0x10
004db3de: add.w        r1, r3, #0x1b0
004db3e2: bl           #0x4010e0
004db3e6: ldr.w        r3, [sb, #4]
004db3ea: movs         r2, #4
004db3ec: add.w        r0, r8, #0x58
004db3f0: add.w        r1, r3, #0x240
004db3f4: bl           #0x4010e0
004db3f8: ldr.w        r3, [sb, #4]
004db3fc: ldr          r1, [sp, #0x10]
004db3fe: add.w        r8, r8, #0x5c
004db402: ldr.w        r2, [r3, #0x244]
004db406: mov          r0, r8
004db408: bl           #0x4010e0
004db40c: cbz          r7, #0x4db436
004db40e: mov          r4, r8
004db410: mov          lr, r7
004db412: ldr          r3, [r4]
004db414: and.w        r2, r3, r5
004db418: orr.w        r2, r2, r3, lsr #16
004db41c: str          r3, [sp, #0x10]
004db41e: mov          r1, r3
004db420: ands         r3, r6
004db422: orr.w        r1, r3, r1, lsl #16
004db426: lsls         r0, r1, #8
004db428: orr.w        r2, r0, r2, lsr #8
004db42c: str          r2, [r4], #4
004db430: subs.w       lr, lr, #1
004db434: bne          #0x4db412
004db436: ldr.w        r2, [sb, #4]
004db43a: ldr.w        r3, [r2, #0x244]
004db43e: add.w        r1, r2, #0x10c
004db442: movs         r2, #0x10
004db444: add          r8, r3
004db446: mov          r0, r8
004db448: bl           #0x4010e0
004db44c: ldr.w        r3, [sb, #4]
004db450: movs         r2, #0x48
004db452: add.w        r0, r8, #0x10
004db456: add.w        r1, r3, #0x1f8
004db45a: bl           #0x4010e0
004db45e: ldr.w        r3, [sb, #4]
004db462: movs         r2, #4
004db464: add.w        r0, r8, #0x58
004db468: add.w        r1, r3, #0x240
004db46c: bl           #0x4010e0
004db470: ldr.w        r3, [sb, #4]
004db474: ldr          r1, [sp, #0x14]
004db476: add.w        r8, r8, #0x5c
004db47a: ldr.w        r2, [r3, #0x244]
004db47e: mov          r0, r8
004db480: bl           #0x4010e0
004db484: cbz          r7, #0x4db4aa
004db486: mov          r4, r8
004db488: ldr          r3, [r4]
004db48a: and.w        r2, r3, r5
004db48e: orr.w        r2, r2, r3, lsr #16
004db492: str          r3, [sp, #0x14]
004db494: mov          r1, r3
004db496: ands         r3, r6
004db498: orr.w        r1, r3, r1, lsl #16
004db49c: lsls         r0, r1, #8
004db49e: orr.w        r2, r0, r2, lsr #8
004db4a2: str          r2, [r4], #4
004db4a6: subs         r7, r7, #1
004db4a8: bne          #0x4db488
004db4aa: ldr.w        r3, [sb, #4]
004db4ae: ldr.w        r3, [r3, #0x244]
004db4b2: add.w        r2, r3, r8
004db4b6: ldr          r3, [sp, #8]
004db4b8: add          r3, sl
004db4ba: cmp          r2, r3
004db4bc: bhi.w        #0x4db282
004db4c0: movs         r0, #0
004db4c2: add          sp, #0x1c
004db4c4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
