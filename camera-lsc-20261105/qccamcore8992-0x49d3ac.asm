0049d3ac: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049d3b0: add.w        fp, sp, #0x1c
0049d3b4: vpush        {d8, d9}
0049d3b8: sub          sp, #0x6c
0049d3ba: mov          r5, r0
0049d3bc: movs         r6, #0
0049d3be: str          r5, [sp, #0x60]
0049d3c0: str          r6, [sp, #0x20]
0049d3c2: str          r2, [sp, #0x68]
0049d3c4: cmp          r1, #0
0049d3c6: beq.w        #0x49ecc4
0049d3ca: ldrh.w       r3, [r1, #0xa6]
0049d3ce: cmp          r3, #0
0049d3d0: beq.w        #0x49ecc4
0049d3d4: ldrb.w       r4, [r1, #0x62]
0049d3d8: mov          r0, r6
0049d3da: strb         r4, [r5, #5]
0049d3dc: ldrh.w       r3, [r1, #0xa6]
0049d3e0: add.w        sl, r3, r1
0049d3e4: ldrb.w       r3, [sl, #6]
0049d3e8: str.w        sl, [sp, #0x64]
0049d3ec: lsls         r1, r4, #2
0049d3ee: strb         r3, [r5]
0049d3f0: ldrb.w       r3, [sl, #7]
0049d3f4: strb         r3, [r5, #1]
0049d3f6: ldrb.w       r3, [sl, #8]
0049d3fa: strb         r3, [r5, #2]
0049d3fc: beq          #0x49d410
0049d3fe: movw         r3, #0x2030
0049d402: movt         r3, #0x5a
0049d406: ldr          r2, [pc, #0x33c]
0049d408: mov.w        r0, #0x200
0049d40c: ldr          r3, [r3]
0049d40e: blx          r3
0049d410: str          r0, [r5, #8]
0049d412: mvn          r7, #0x102
0049d416: cbz          r0, #0x49d45e
0049d418: ldrb         r3, [r5, #5]
0049d41a: movs         r4, #0
0049d41c: cbz          r3, #0x49d462
0049d41e: movw         r8, #0x2030
0049d422: movt         r8, #0x5a
0049d426: ldrb         r2, [r5, #1]
0049d428: ldrb         r3, [r5]
0049d42a: mov.w        r0, #0
0049d42e: mul          r3, r2, r3
0049d432: lsls         r1, r3, #3
0049d434: beq          #0x49d442
0049d436: ldr          r2, [pc, #0x30c]
0049d438: ldr.w        r3, [r8]
0049d43c: mov.w        r0, #0x200
0049d440: blx          r3
0049d442: ldr          r3, [r5, #8]
0049d444: str.w        r0, [r3, r4, lsl #2]
0049d448: ldr          r3, [r5, #8]
0049d44a: ldr.w        r3, [r3, r4, lsl #2]
0049d44e: cmp          r3, #0
0049d450: ldrb         r3, [r5, #5]
0049d452: it           eq
0049d454: orreq        r6, r7
0049d456: adds         r4, r4, #1
0049d458: cmp          r4, r3
0049d45a: blt          #0x49d426
0049d45c: b            #0x49d460
0049d45e: mov          r6, r7
0049d460: str          r6, [sp, #0x20]
0049d462: ldrb         r3, [r5, #5]
0049d464: mov.w        r0, #0
0049d468: lsls         r1, r3, #2
0049d46a: beq          #0x49d47e
0049d46c: movw         r3, #0x2030
0049d470: movt         r3, #0x5a
0049d474: ldr          r2, [pc, #0x2cc]
0049d476: mov.w        r0, #0x200
0049d47a: ldr          r3, [r3]
0049d47c: blx          r3
0049d47e: str          r0, [r5, #0xc]
0049d480: cbz          r0, #0x49d4c8
0049d482: ldrb         r3, [r5, #5]
0049d484: movs         r4, #0
0049d486: cbz          r3, #0x49d4cc
0049d488: movw         r8, #0x2030
0049d48c: movt         r8, #0x5a
0049d490: ldrb         r2, [r5, #1]
0049d492: ldrb         r3, [r5]
0049d494: mov.w        r0, #0
0049d498: mul          r3, r2, r3
0049d49c: lsls         r1, r3, #4
0049d49e: beq          #0x49d4ac
0049d4a0: ldr          r2, [pc, #0x2a0]
0049d4a2: ldr.w        r3, [r8]
0049d4a6: mov.w        r0, #0x200
0049d4aa: blx          r3
0049d4ac: ldr          r3, [r5, #0xc]
0049d4ae: str.w        r0, [r3, r4, lsl #2]
0049d4b2: ldr          r3, [r5, #0xc]
0049d4b4: ldr.w        r3, [r3, r4, lsl #2]
0049d4b8: cmp          r3, #0
0049d4ba: ldrb         r3, [r5, #5]
0049d4bc: it           eq
0049d4be: orreq        r6, r7
0049d4c0: adds         r4, r4, #1
0049d4c2: cmp          r4, r3
0049d4c4: blt          #0x49d490
0049d4c6: b            #0x49d4ca
0049d4c8: orrs         r6, r7
0049d4ca: str          r6, [sp, #0x20]
0049d4cc: ldrb         r3, [r5, #5]
0049d4ce: mov.w        r0, #0
0049d4d2: lsls         r1, r3, #3
0049d4d4: beq          #0x49d4e8
0049d4d6: movw         r3, #0x2030
0049d4da: movt         r3, #0x5a
0049d4de: ldr          r2, [pc, #0x264]
0049d4e0: mov.w        r0, #0x200
0049d4e4: ldr          r3, [r3]
0049d4e6: blx          r3
0049d4e8: ldrb         r3, [r5, #5]
0049d4ea: str          r0, [r5, #0x10]
0049d4ec: mov.w        r0, #0
0049d4f0: lsls         r1, r3, #2
0049d4f2: beq          #0x49d506
0049d4f4: movw         r3, #0x2030
0049d4f8: movt         r3, #0x5a
0049d4fc: ldr          r2, [pc, #0x244]
0049d4fe: mov.w        r0, #0x200
0049d502: ldr          r3, [r3]
0049d504: blx          r3
0049d506: ldrb         r3, [r5, #5]
0049d508: str          r0, [r5, #0x1c]
0049d50a: mov.w        r0, #0
0049d50e: lsls         r1, r3, #2
0049d510: beq          #0x49d524
0049d512: movw         r3, #0x2030
0049d516: movt         r3, #0x5a
0049d51a: ldr          r2, [pc, #0x228]
0049d51c: mov.w        r0, #0x200
0049d520: ldr          r3, [r3]
0049d522: blx          r3
0049d524: ldrb         r3, [r5, #5]
0049d526: str          r0, [r5, #0x20]
0049d528: mov.w        r0, #0
0049d52c: lsls         r1, r3, #2
0049d52e: beq          #0x49d542
0049d530: movw         r3, #0x2030
0049d534: movt         r3, #0x5a
0049d538: ldr          r2, [pc, #0x208]
0049d53a: mov.w        r0, #0x200
0049d53e: ldr          r3, [r3]
0049d540: blx          r3
0049d542: ldrb         r3, [r5, #5]
0049d544: str          r0, [r5, #0x24]
0049d546: mov.w        r0, #0
0049d54a: lsls         r1, r3, #2
0049d54c: beq          #0x49d560
0049d54e: movw         r3, #0x2030
0049d552: movt         r3, #0x5a
0049d556: ldr          r2, [pc, #0x1ec]
0049d558: mov.w        r0, #0x200
0049d55c: ldr          r3, [r3]
0049d55e: blx          r3
0049d560: ldrb         r3, [r5, #5]
0049d562: str          r0, [r5, #0x28]
0049d564: mov.w        r0, #0
0049d568: lsls         r1, r3, #2
0049d56a: beq          #0x49d57e
0049d56c: movw         r3, #0x2030
0049d570: movt         r3, #0x5a
0049d574: ldr          r2, [pc, #0x1cc]
0049d576: mov.w        r0, #0x200
0049d57a: ldr          r3, [r3]
0049d57c: blx          r3
0049d57e: str          r0, [r5, #0x2c]
0049d580: mov.w        sb, #0
0049d584: cmp          r6, #0
0049d586: bne.w        #0x49ecd0
0049d58a: ldr          r3, [r5, #8]
0049d58c: cmp          r3, #0
0049d58e: beq.w        #0x49ed16
0049d592: ldr          r3, [r5, #0xc]
0049d594: cmp          r3, #0
0049d596: beq.w        #0x49ecd0
0049d59a: ldr          r3, [r5, #0x10]
0049d59c: cmp          r3, #0
0049d59e: beq.w        #0x49ecd0
0049d5a2: ldr          r3, [r5, #0x1c]
0049d5a4: cmp          r3, #0
0049d5a6: beq.w        #0x49ecd0
0049d5aa: ldr          r3, [r5, #0x20]
0049d5ac: cmp          r3, #0
0049d5ae: beq.w        #0x49ecd0
0049d5b2: ldr          r3, [r5, #0x24]
0049d5b4: cmp          r3, #0
0049d5b6: beq.w        #0x49ecd0
0049d5ba: ldr          r3, [r5, #0x28]
0049d5bc: cmp          r3, #0
0049d5be: beq.w        #0x49ecd0
0049d5c2: cmp          r0, #0
0049d5c4: beq.w        #0x49ecd0
0049d5c8: ldrb.w       r3, [sl, #9]
0049d5cc: str.w        sb, [sp, #0x40]
0049d5d0: strb         r3, [r5, #3]
0049d5d2: ldrb.w       r3, [sl, #0xa]
0049d5d6: strb         r3, [r5, #4]
0049d5d8: ldrb         r3, [r5, #5]
0049d5da: cmp          r3, #0
0049d5dc: beq.w        #0x49ec98
0049d5e0: movs         r7, #0
0049d5e2: vldr         s16, [pc, #0x15c]
0049d5e6: ldr          r6, [pc, #0x14c]
0049d5e8: vldr         d9, [pc, #0x14c]
0049d5ec: str          r7, [sp, #0x44]
0049d5ee: mov          r4, sl
0049d5f0: ldrh         r3, [r4, #2]
0049d5f2: ldr          r2, [r5, #0x1c]
0049d5f4: mov.w        lr, #0
0049d5f8: vmov         s0, r3
0049d5fc: add.w        r3, r2, sb, lsl #2
0049d600: vcvt.f32.s32 s1, s0
0049d604: vdiv.f32     s2, s1, s16
0049d608: vstr         s2, [r3]
0049d60c: ldrh         r1, [r4, #4]
0049d60e: ldr          r3, [r5, #0x20]
0049d610: vmov         s0, r1
0049d614: add.w        r2, r3, sb, lsl #2
0049d618: vcvt.f32.s32 s1, s0
0049d61c: vdiv.f32     s2, s1, s16
0049d620: vstr         s2, [r2]
0049d624: ldrb         r0, [r4, #0xb]
0049d626: ldr          r1, [r5, #0x28]
0049d628: str.w        r0, [r1, sb, lsl #2]
0049d62c: ldrb         r2, [r4, #0xc]
0049d62e: ldr          r3, [r5, #0x2c]
0049d630: str.w        r2, [r3, sb, lsl #2]
0049d634: ldrb         r0, [r5, #1]
0049d636: ldrb         r3, [r5]
0049d638: ldrh         r2, [r4], #0xe
0049d63c: str          r3, [sp]
0049d63e: mul          r8, r3, r0
0049d642: movs         r3, #1
0049d644: adds         r1, r2, r7
0049d646: str          r3, [sp, #8]
0049d648: strh.w       r3, [sp, #0x38]
0049d64c: ldr          r3, [r5, #8]
0049d64e: movs         r7, #1
0049d650: str          r7, [sp, #0x1c]
0049d652: strh.w       r7, [sp, #0x3a]
0049d656: str          r7, [sp, #4]
0049d658: strh.w       r7, [sp, #0x3c]
0049d65c: str          r7, [sp, #0x2c]
0049d65e: strh.w       r7, [sp, #0x3e]
0049d662: ldr.w        r7, [r3, sb, lsl #2]
0049d666: str          r4, [sp, #0x5c]
0049d668: add.w        r4, r1, sl
0049d66c: add.w        r1, r7, r8, lsl #1
0049d670: add.w        sl, r1, r8, lsl #1
0049d674: add.w        r3, sl, r8, lsl #1
0049d678: str          r3, [sp, #0x10]
0049d67a: movs         r3, #0
0049d67c: str          r3, [sp, #0xc]
0049d67e: str          r7, [sp, #0x24]
0049d680: str          r1, [sp, #0x18]
0049d682: str.w        sl, [sp, #0x34]
0049d686: cmp          r0, #0
0049d688: ble          #0x49d748
0049d68a: ldr          r0, [sp, #0x10]
0049d68c: add.w        r3, r1, r8, lsl #1
0049d690: subs         r3, r3, r1
0049d692: str          r3, [sp, #0x14]
0049d694: subs         r3, r0, r1
0049d696: mov          r2, r1
0049d698: sub.w        sl, r7, r1
0049d69c: ldr          r1, [sp, #0xc]
0049d69e: str          r3, [sp, #0x30]
0049d6a0: str          r2, [sp, #0x1c]
0049d6a2: ldrb         r3, [r5]
0049d6a4: movs         r7, #0
0049d6a6: cbz          r3, #0x49d6fc
0049d6a8: mov          r6, r2
0049d6aa: ldrh         r0, [r4, #4]
0049d6ac: ldrh         r1, [r4, #6]
0049d6ae: ldrh         r2, [r4, #2]
0049d6b0: ldrh         r3, [r4], #8
0049d6b4: strh.w       r0, [sp, #0x54]
0049d6b8: strh.w       r2, [sl, r6]
0049d6bc: strh.w       r3, [sp, #0x52]
0049d6c0: strh         r3, [r6]
0049d6c2: ldr          r3, [sp, #0x14]
0049d6c4: strh.w       r1, [sp, #0x56]
0049d6c8: strh.w       r2, [sp, #0x50]
0049d6cc: strh         r0, [r3, r6]
0049d6ce: ldr          r3, [sp, #0x30]
0049d6d0: cmp.w        lr, r8, asr #1
0049d6d4: strh         r1, [r3, r6]
0049d6d6: bne          #0x49d6ea
0049d6d8: ldr          r3, [r5, #0x10]
0049d6da: ldrd         r1, r2, [sp, #0x50]
0049d6de: add.w        r3, r3, sb, lsl #3
0049d6e2: str          r1, [r3]
0049d6e4: str          r2, [r3, #4]
0049d6e6: strd         r1, r2, [sp, #0x38]
0049d6ea: ldrb         r3, [r5]
0049d6ec: adds         r7, r7, #1
0049d6ee: adds         r6, r6, #2
0049d6f0: cmp          r7, r3
0049d6f2: add.w        lr, lr, #1
0049d6f6: blt          #0x49d6aa
0049d6f8: ldr          r2, [sp, #0x1c]
0049d6fa: ldr          r1, [sp, #0xc]
0049d6fc: ldr          r3, [sp]
0049d6fe: adds         r1, r1, #1
0049d700: str          r1, [sp, #0xc]
0049d702: add.w        r2, r2, r3, lsl #1
0049d706: ldrb         r3, [r5, #1]
0049d708: str          r2, [sp, #0x1c]
0049d70a: cmp          r1, r3
0049d70c: blt          #0x49d6a2
0049d70e: ldrh.w       r3, [sp, #0x3e]
0049d712: ldrh.w       r0, [sp, #0x38]
0049d716: ldr          r6, [pc, #0x1c]
0049d718: str          r3, [sp, #0x2c]
0049d71a: ldrh.w       r3, [sp, #0x3c]
0049d71e: ldr          r1, [sp, #0x18]
0049d720: ldr          r7, [sp, #0x24]
0049d722: strd         r3, r0, [sp, #4]
0049d726: ldrh.w       r3, [sp, #0x3a]
0049d72a: ldr.w        sl, [sp, #0x34]
0049d72e: str          r3, [sp, #0x1c]
0049d730: b            #0x49d74a
0049d732: trap         
0049d734: strh         r7, [r3, #0x28]
0049d736: str          r3, [r5, r7]
0049d738: movs         r0, r0
0049d73a: movs         r0, r0
0049d73c: movs         r0, r0
0049d73e: subs         r7, #0xe0
0049d740: movs         r0, r0
0049d742: add          r2, pc
0049d744: ldr          r6, [r1, #0x14]
0049d746: strb         r0, [r6, #0xd]
0049d748: movs         r0, #1
0049d74a: ldrb         r2, [r5, #4]
0049d74c: ldrb         r3, [r5, #3]
0049d74e: cmp          r3, r2
0049d750: beq          #0x49d81c
0049d752: ldrb         r3, [r5, #1]
0049d754: movs         r4, #0
0049d756: mov.w        lr, #0
0049d75a: cmp          r3, #0
0049d75c: str          r4, [sp, #0xc]
0049d75e: beq          #0x49d81c
0049d760: mov          r2, r1
0049d762: str          r2, [sp, #0x28]
0049d764: sub.w        sb, r7, r1
0049d768: sub.w        sl, sl, r1
0049d76c: ldrb         r3, [r5]
0049d76e: movs         r7, #0
0049d770: cmp          r3, #0
0049d772: beq          #0x49d802
0049d774: mov          r4, r2
0049d776: cmp.w        lr, r8, asr #1
0049d77a: beq          #0x49d7ee
0049d77c: ldrh.w       r3, [r4, sb]
0049d780: mul          r2, r0, r3
0049d784: add.w        r0, r2, #0x64
0049d788: smull        r1, r3, r0, r6
0049d78c: asrs         r3, r3, #6
0049d78e: add.w        r2, r3, r3, lsr #31
0049d792: ldr          r3, [sp, #0x1c]
0049d794: strh.w       r2, [r4, sb]
0049d798: ldrh         r1, [r4]
0049d79a: mul          r0, r3, r1
0049d79e: add.w        r2, r0, #0x64
0049d7a2: smull        r3, r1, r2, r6
0049d7a6: asrs         r2, r1, #6
0049d7a8: add.w        r1, r2, r2, lsr #31
0049d7ac: ldr          r2, [sp, #4]
0049d7ae: strh         r1, [r4]
0049d7b0: ldrh.w       r3, [r4, sl]
0049d7b4: mul          r0, r3, r2
0049d7b8: add.w        r1, r0, #0x64
0049d7bc: smull        r2, r3, r1, r6
0049d7c0: asrs         r3, r3, #6
0049d7c2: ldr          r0, [sp, #0x10]
0049d7c4: add.w        r1, r3, r3, lsr #31
0049d7c8: ldr          r3, [sp, #0x18]
0049d7ca: strh.w       r1, [r4, sl]
0049d7ce: subs         r2, r0, r3
0049d7d0: ldrh         r2, [r4, r2]
0049d7d2: ldr          r3, [sp, #0x2c]
0049d7d4: mul          r0, r2, r3
0049d7d8: add.w        r1, r0, #0x64
0049d7dc: smull        r3, r2, r1, r6
0049d7e0: asrs         r2, r2, #6
0049d7e2: ldr          r0, [sp, #0x18]
0049d7e4: add.w        r1, r2, r2, lsr #31
0049d7e8: ldr          r2, [sp, #0x10]
0049d7ea: subs         r3, r2, r0
0049d7ec: strh         r1, [r4, r3]
0049d7ee: ldrb         r3, [r5]
0049d7f0: adds         r7, r7, #1
0049d7f2: ldr          r0, [sp, #8]
0049d7f4: adds         r4, r4, #2
0049d7f6: cmp          r7, r3
0049d7f8: add.w        lr, lr, #1
0049d7fc: blt          #0x49d776
0049d7fe: ldr          r2, [sp, #0x28]
0049d800: ldr          r4, [sp, #0xc]
0049d802: ldr          r3, [sp]
0049d804: adds         r4, r4, #1
0049d806: ldr          r0, [sp, #8]
0049d808: add.w        r2, r2, r3, lsl #1
0049d80c: ldrb         r3, [r5, #1]
0049d80e: str          r4, [sp, #0xc]
0049d810: str          r2, [sp, #0x28]
0049d812: cmp          r4, r3
0049d814: blt          #0x49d76c
0049d816: ldr          r1, [sp, #0x18]
0049d818: ldr.w        sb, [sp, #0x40]
0049d81c: ldrb         r6, [r5]
0049d81e: ldr          r7, [sp, #0x24]
0049d820: movs         r2, #0
0049d822: movs         r0, #0
0049d824: movs         r4, #0
0049d826: movs         r3, #0
0049d828: ldrb.w       lr, [r5, #1]
0049d82c: str          r6, [sp, #0xc]
0049d82e: str          r2, [sp, #0x1c]
0049d830: strd         r0, r4, [sp, #0x28]
0049d834: str          r3, [sp, #0x58]
0049d836: cbz          r7, #0x49d862
0049d838: cmp          r6, #0
0049d83a: blt          #0x49d862
0049d83c: cmp.w        lr, #0
0049d840: blt          #0x49d862
0049d842: mov          sl, r7
0049d844: mul          r7, r6, lr
0049d848: cbz          r7, #0x49d85c
0049d84a: ldrh         r6, [sl], #2
0049d84e: cmp          r6, r2
0049d850: it           hi
0049d852: movhi        r2, r6
0049d854: subs         r7, r7, #1
0049d856: bne          #0x49d84a
0049d858: ldr          r6, [sp, #0xc]
0049d85a: str          r2, [sp, #0x1c]
0049d85c: mov.w        sl, #0
0049d860: b            #0x49d866
0049d862: mvn          sl, #0x104
0049d866: ldr          r7, [sp, #0x20]
0049d868: orr.w        r7, r7, sl
0049d86c: str          r7, [sp, #0x14]
0049d86e: cbz          r1, #0x49d89a
0049d870: cmp          r6, #0
0049d872: blt          #0x49d89a
0049d874: cmp.w        lr, #0
0049d878: blt          #0x49d89a
0049d87a: mul          r7, r6, lr
0049d87e: mov          sl, r1
0049d880: cbz          r7, #0x49d894
0049d882: ldrh         r6, [sl], #2
0049d886: cmp          r6, r0
0049d888: it           hi
0049d88a: movhi        r0, r6
0049d88c: subs         r7, r7, #1
0049d88e: bne          #0x49d882
0049d890: ldr          r6, [sp, #0xc]
0049d892: str          r0, [sp, #0x28]
0049d894: ldr          r7, [sp, #0x14]
0049d896: movs         r0, #0
0049d898: b            #0x49d89e
0049d89a: mvn          r0, #0x104
0049d89e: orr.w        sl, r0, r7
0049d8a2: add.w        r7, r1, r8, lsl #1
0049d8a6: cbz          r7, #0x49d8d0
0049d8a8: cmp          r6, #0
0049d8aa: blt          #0x49d8d0
0049d8ac: cmp.w        lr, #0
0049d8b0: blt          #0x49d8d0
0049d8b2: mul          r6, r6, lr
0049d8b6: cbz          r6, #0x49d8c8
0049d8b8: ldrh         r0, [r7], #2
0049d8bc: cmp          r0, r4
0049d8be: it           hi
0049d8c0: movhi        r4, r0
0049d8c2: subs         r6, r6, #1
0049d8c4: bne          #0x49d8b8
0049d8c6: str          r4, [sp, #0x2c]
0049d8c8: movs         r0, #0
0049d8ca: add.w        r7, r1, r8, lsl #1
0049d8ce: b            #0x49d8d4
0049d8d0: mvn          r0, #0x104
0049d8d4: orr.w        r0, r0, sl
0049d8d8: add.w        sl, r7, r8, lsl #1
0049d8dc: cmp.w        sl, #0
0049d8e0: str          r0, [sp, #0x14]
0049d8e2: beq          #0x49d90c
0049d8e4: ldr          r0, [sp, #0xc]
0049d8e6: cmp          r0, #0
0049d8e8: blt          #0x49d90c
0049d8ea: cmp.w        lr, #0
0049d8ee: blt          #0x49d90c
0049d8f0: mul          r4, r0, lr
0049d8f4: mov          r6, sl
0049d8f6: cbz          r4, #0x49d908
0049d8f8: ldrh         r0, [r6], #2
0049d8fc: cmp          r0, r3
0049d8fe: it           hi
0049d900: movhi        r3, r0
0049d902: subs         r4, r4, #1
0049d904: bne          #0x49d8f8
0049d906: str          r3, [sp, #0x58]
0049d908: movs         r3, #0
0049d90a: b            #0x49d910
0049d90c: mvn          r3, #0x104
0049d910: ldr          r0, [sp, #0x14]
0049d912: movs         r6, #0
0049d914: str          r6, [sp, #0x30]
0049d916: orrs         r3, r0
0049d918: str          r3, [sp, #0x20]
0049d91a: movs         r3, #8
0049d91c: strb         r3, [r5, #0x14]
0049d91e: movs         r3, #0x80
0049d920: str          r3, [r5, #0x18]
0049d922: ldr          r3, [r5, #0xc]
0049d924: cmp.w        lr, #0
0049d928: ldr.w        r4, [r3, sb, lsl #2]
0049d92c: add.w        r3, r4, r8, lsl #2
0049d930: add.w        r0, r3, r8, lsl #2
0049d934: strd         r0, r3, [sp, #0xc]
0049d938: add.w        r0, r0, r8, lsl #2
0049d93c: strd         r4, r0, [sp, #4]
0049d940: ble.w        #0x49da4a
0049d944: mov          r4, r3
0049d946: ldr          r3, [sp, #0x24]
0049d948: sub.w        lr, sl, r1
0049d94c: ldr.w        sl, [sp]
0049d950: subs         r0, r3, r1
0049d952: subs         r7, r7, r1
0049d954: str          r7, [sp, #0x48]
0049d956: str          r4, [sp, #0x14]
0049d958: str          r0, [sp, #0x24]
0049d95a: str.w        lr, [sp, #0x34]
0049d95e: ldrb         r3, [r5]
0049d960: mov.w        r8, #0
0049d964: cmp          r3, #0
0049d966: beq          #0x49da2a
0049d968: mov          r6, r4
0049d96a: mov          r4, r1
0049d96c: ldrh         r3, [r4, r0]
0049d96e: cmp          r3, #1
0049d970: it           ls
0049d972: movls        r3, #1
0049d974: mov          r0, r3
0049d976: ldrh         r3, [r4]
0049d978: cmp          r3, #1
0049d97a: it           ls
0049d97c: movls        r3, #1
0049d97e: mov          sl, r3
0049d980: ldrh         r3, [r4, r7]
0049d982: ldrh.w       r7, [r4, lr]
0049d986: cmp          r3, #1
0049d988: it           ls
0049d98a: movls        r3, #1
0049d98c: cmp          r7, #1
0049d98e: it           ls
0049d990: movls        r7, #1
0049d992: mov          sb, r3
0049d994: lsrs         r3, r0, #1
0049d996: add.w        r1, r3, r2, lsl #8
0049d99a: cbnz         r0, #0x49d99e
