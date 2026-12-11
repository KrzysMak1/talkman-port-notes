0046a310: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0046a314: add.w        fp, sp, #0x1c
0046a318: sub          sp, #0x74
0046a31a: mov          r2, r1
0046a31c: ldr          r3, [r2, #4]
0046a31e: mov          r6, r0
0046a320: str          r6, [sp, #8]
0046a322: cmp          r3, #4
0046a324: bne.w        #0x46a568
0046a328: ldr          r3, [r2, #0x10]
0046a32a: cmp          r3, #0
0046a32c: beq.w        #0x46a568
0046a330: ldr          r3, [r2, #8]
0046a332: cmp          r3, #0
0046a334: beq.w        #0x46a568
0046a338: vldr         s0, [pc, #0x234]
0046a33c: mvn          r1, #0
0046a340: strd         r1, r1, [sp, #0x10]
0046a344: strd         r1, r1, [sp, #0x18]
0046a348: str          r1, [sp, #0x20]
0046a34a: movs         r3, #0
0046a34c: strd         r1, r1, [sp, #0x30]
0046a350: add          r1, sp, #0x10
0046a352: mov          r0, r2
0046a354: vstr         s0, [sp, #0x28]
0046a358: vstr         s0, [sp, #0x2c]
0046a35c: vstr         s0, [sp, #0x38]
0046a360: strb.w       r3, [sp, #0x24]
0046a364: strd         r3, r3, [sp, #0x3c]
0046a368: strd         r3, r3, [sp, #0x44]
0046a36c: bl           #0x45b7b8
0046a370: cmp          r0, #0
0046a372: bne.w        #0x46a568
0046a376: ldr          r4, [r6]
0046a378: movw         r5, #0xdaf4
0046a37c: movt         r5, #0x57
0046a380: movw         r2, #0xdb00
0046a384: movt         r2, #0x57
0046a388: ldr          r4, [r4, #0x28]
0046a38a: ldrb.w       r1, [sp, #0x24]
0046a38e: mov          r3, r5
0046a390: mov          r0, r6
0046a392: blx          r4
0046a394: ldr          r4, [r6]
0046a396: movw         r2, #0xdb10
0046a39a: movt         r2, #0x57
0046a39e: ldr          r1, [sp, #0x10]
0046a3a0: ldr          r4, [r4, #0x3c]
0046a3a2: str          r0, [sp, #0x64]
0046a3a4: mov          r3, r5
0046a3a6: mov          r0, r6
0046a3a8: blx          r4
0046a3aa: ldr          r4, [r6]
0046a3ac: movw         r2, #0xdb28
0046a3b0: movt         r2, #0x57
0046a3b4: ldr          r1, [sp, #0x14]
0046a3b6: ldr          r4, [r4, #0x3c]
0046a3b8: str          r0, [sp, #0x5c]
0046a3ba: mov          r3, r5
0046a3bc: mov          r0, r6
0046a3be: blx          r4
0046a3c0: ldr          r4, [r6]
0046a3c2: movw         r2, #0xdb40
0046a3c6: movt         r2, #0x57
0046a3ca: ldr          r1, [sp, #0x18]
0046a3cc: ldr          r4, [r4, #0x3c]
0046a3ce: str          r0, [sp, #0x54]
0046a3d0: mov          r3, r5
0046a3d2: mov          r0, r6
0046a3d4: blx          r4
0046a3d6: ldr          r4, [r6]
0046a3d8: movw         r2, #0xdb5c
0046a3dc: movt         r2, #0x57
0046a3e0: ldr          r1, [sp, #0x1c]
0046a3e2: ldr          r4, [r4, #0x40]
0046a3e4: str          r0, [sp, #0x50]
0046a3e6: mov          r3, r5
0046a3e8: mov          r0, r6
0046a3ea: blx          r4
0046a3ec: ldr          r4, [r6]
0046a3ee: movw         r2, #0xdb68
0046a3f2: movt         r2, #0x57
0046a3f6: ldr          r1, [sp, #0x20]
0046a3f8: ldr          r4, [r4, #0x40]
0046a3fa: str          r0, [sp, #0x4c]
0046a3fc: mov          r3, r5
0046a3fe: mov          r0, r6
0046a400: blx          r4
0046a402: ldr          r3, [r6]
0046a404: movw         r1, #0xdb74
0046a408: movt         r1, #0x57
0046a40c: vldr         s0, [sp, #0x28]
0046a410: ldr          r3, [r3, #0x4c]
0046a412: str          r0, [sp, #0x58]
0046a414: mov          r2, r5
0046a416: mov          r0, r6
0046a418: blx          r3
0046a41a: ldr          r3, [r6]
0046a41c: movw         r1, #0xdb88
0046a420: movt         r1, #0x57
0046a424: vldr         s0, [sp, #0x2c]
0046a428: ldr          r3, [r3, #0x4c]
0046a42a: str          r0, [sp, #0x60]
0046a42c: mov          r2, r5
0046a42e: mov          r0, r6
0046a430: blx          r3
0046a432: ldr          r4, [r6]
0046a434: movw         r2, #0xdba4
0046a438: movt         r2, #0x57
0046a43c: ldr          r1, [sp, #0x30]
0046a43e: ldr          r4, [r4, #0x3c]
0046a440: str          r0, [sp, #0x6c]
0046a442: mov          r3, r5
0046a444: mov          r0, r6
0046a446: blx          r4
0046a448: ldr          r4, [r6]
0046a44a: movw         r2, #0xdbb4
0046a44e: movt         r2, #0x57
0046a452: ldr          r1, [sp, #0x34]
0046a454: ldr          r4, [r4, #0x3c]
0046a456: str          r0, [sp, #0x68]
0046a458: mov          r3, r5
0046a45a: mov          r0, r6
0046a45c: blx          r4
0046a45e: mov          sl, r0
0046a460: ldr          r3, [r6]
0046a462: movw         r1, #0xdbc4
0046a466: movt         r1, #0x57
0046a46a: vldr         s0, [sp, #0x38]
0046a46e: ldr          r3, [r3, #0x4c]
0046a470: mov          r2, r5
0046a472: mov          r0, r6
0046a474: blx          r3
0046a476: ldr          r4, [r6]
0046a478: movw         r2, #0xdbdc
0046a47c: movt         r2, #0x57
0046a480: mov          sb, r0
0046a482: ldr          r4, [r4, #0x38]
0046a484: mov          r3, r5
0046a486: movs         r1, #0x64
0046a488: mov          r0, r6
0046a48a: blx          r4
0046a48c: movw         r3, #0xa568
0046a490: movt         r3, #0x57
0046a494: ldr          r4, [r6]
0046a496: ldr          r2, [sp, #0x20]
0046a498: str          r3, [sp]
0046a49a: ldr          r3, [sp, #0x1c]
0046a49c: ldr          r1, [sp, #0x3c]
0046a49e: ldr.w        r4, [r4, #0x88]
0046a4a2: mov          r8, r0
0046a4a4: uxth         r3, r3
0046a4a6: uxth         r2, r2
0046a4a8: mov          r0, r6
0046a4aa: str          r5, [sp, #4]
0046a4ac: blx          r4
0046a4ae: movw         r3, #0xa570
0046a4b2: movt         r3, #0x57
0046a4b6: ldr          r4, [r6]
0046a4b8: ldr          r2, [sp, #0x20]
0046a4ba: str          r3, [sp]
0046a4bc: ldr          r3, [sp, #0x1c]
0046a4be: ldr          r1, [sp, #0x40]
0046a4c0: ldr.w        r4, [r4, #0x88]
0046a4c4: mov          r7, r0
0046a4c6: uxth         r3, r3
0046a4c8: uxth         r2, r2
0046a4ca: mov          r0, r6
0046a4cc: str          r5, [sp, #4]
0046a4ce: blx          r4
0046a4d0: ldr          r4, [sp, #8]
0046a4d2: movw         r3, #0xa574
0046a4d6: movt         r3, #0x57
0046a4da: mov          r6, r0
0046a4dc: mov          r0, r4
0046a4de: ldr          r4, [r4]
0046a4e0: ldr          r2, [sp, #0x20]
0046a4e2: str          r3, [sp]
0046a4e4: ldr          r3, [sp, #0x1c]
0046a4e6: ldr.w        r4, [r4, #0x88]
0046a4ea: ldr          r1, [sp, #0x48]
0046a4ec: uxth         r3, r3
0046a4ee: uxth         r2, r2
0046a4f0: str          r5, [sp, #4]
0046a4f2: blx          r4
0046a4f4: movw         r3, #0xdaf4
0046a4f8: movt         r3, #0x57
0046a4fc: ldr          r4, [sp, #8]
0046a4fe: mov          r5, r0
0046a500: str          r3, [sp, #4]
0046a502: movw         r3, #0xa578
0046a506: movt         r3, #0x57
0046a50a: mov          r0, r4
0046a50c: ldr          r4, [r4]
0046a50e: ldr          r2, [sp, #0x20]
0046a510: str          r3, [sp]
0046a512: ldr          r3, [sp, #0x1c]
0046a514: ldr          r1, [sp, #0x44]
0046a516: ldr.w        r4, [r4, #0x88]
0046a51a: uxth         r3, r3
0046a51c: uxth         r2, r2
0046a51e: blx          r4
0046a520: and.w        r3, r0, r5
0046a524: ands         r3, r6
0046a526: ands         r3, r7
0046a528: and.w        r3, r3, r8
0046a52c: ldr          r2, [sp, #0x68]
0046a52e: and.w        r3, r3, sb
0046a532: and.w        r3, r3, sl
0046a536: ands         r3, r2
0046a538: ldr          r2, [sp, #0x6c]
0046a53a: ands         r3, r2
0046a53c: ldr          r2, [sp, #0x60]
0046a53e: ands         r3, r2
0046a540: ldr          r2, [sp, #0x58]
0046a542: ands         r3, r2
0046a544: ldr          r2, [sp, #0x4c]
0046a546: ands         r3, r2
0046a548: ldr          r2, [sp, #0x50]
0046a54a: ands         r3, r2
0046a54c: ldr          r2, [sp, #0x54]
0046a54e: ands         r3, r2
0046a550: ldr          r2, [sp, #0x5c]
0046a552: ands         r3, r2
0046a554: ldr          r2, [sp, #0x64]
0046a556: ands         r3, r2
0046a558: tst.w        r3, #1
0046a55c: bne          #0x46a568
0046a55e: mvn          r0, #0x104
0046a562: add          sp, #0x74
0046a564: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046a568: movs         r0, #0
0046a56a: add          sp, #0x74
0046a56c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
