100cf448: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100cf44c: add.w        fp, sp, #0x1c
100cf450: bl           #0x10036108
100cf454: sub          sp, #0x68
100cf456: ldr          r4, [r0, #0x54]
100cf458: ldr          r6, [sp, #0xa0]
100cf45a: mov          r5, r3
100cf45c: cmp          r4, #0
100cf45e: mov          r7, r2
100cf460: mov          sl, r1
100cf462: mov          r8, r0
100cf464: bne          #0x100cf4f8
100cf466: movs         r3, #0
100cf468: strb.w       r3, [sp, #0x50]
100cf46c: str.w        r3, [sp, #0x51]
100cf470: str.w        r3, [sp, #0x55]
100cf474: str.w        r3, [sp, #0x59]
100cf478: str.w        r3, [sp, #0x5d]
100cf47c: strh.w       r3, [sp, #0x61]
100cf480: strb.w       r3, [sp, #0x63]
100cf484: movw         r3, #0x60d4
100cf488: movt         r3, #0x1024
100cf48c: movw         r2, #0x7694
100cf490: movt         r2, #0x102d
100cf494: movs         r1, #0x14
100cf496: ldr          r3, [r3]
100cf498: add          r0, sp, #0x50
100cf49a: blx          r3
100cf49c: ldr.w        r3, [r8, #4]
100cf4a0: mvn          r5, #0x106
100cf4a4: cbz          r3, #0x100cf4ec
100cf4a6: mov          r0, r3
100cf4a8: ldr          r3, [r3]
100cf4aa: ldr          r3, [r3, #4]
100cf4ac: blx          r3
100cf4ae: cbz          r0, #0x100cf4ec
100cf4b0: ldr.w        r3, [r8, #4]
100cf4b4: mov          r0, r3
100cf4b6: ldr          r3, [r3]
100cf4b8: ldr          r3, [r3, #4]
100cf4ba: blx          r3
100cf4bc: ldr          r4, [r0, #4]
100cf4be: cbz          r4, #0x100cf4ec
100cf4c0: add          r3, sp, #0x50
100cf4c2: mov          r0, r4
100cf4c4: ldr          r4, [r4]
100cf4c6: str          r3, [sp, #8]
100cf4c8: movw         r3, #0x95c8
100cf4cc: movt         r3, #0x102d
100cf4d0: movw         r2, #0x9460
100cf4d4: movt         r2, #0x102d
100cf4d8: movw         r1, #0x76e8
100cf4dc: movt         r1, #0x102d
100cf4e0: ldr          r4, [r4, #0xc]
100cf4e2: str          r3, [sp]
100cf4e4: movw         r3, #0x226
100cf4e8: str          r5, [sp, #4]
100cf4ea: blx          r4
100cf4ec: mov          r0, r5
100cf4ee: add          sp, #0x68
100cf4f0: bl           #0x10036120
100cf4f4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100cf4f8: mul          r3, r7, r5
100cf4fc: ldr          r4, [sp, #0x90]
100cf4fe: ldr.w        r0, [r8, #0x5c]
100cf502: adds         r3, #0x80
100cf504: lsrs         r3, r3, #8
100cf506: str          r3, [sp, #0x48]
100cf508: mul          r3, r3, r4
100cf50c: ldr          r2, [sp, #0x98]
100cf50e: ldrb.w       r1, [sp, #0x94]
100cf512: adds         r3, #0x80
100cf514: lsr.w        sb, r3, #8
100cf518: movs         r3, #0
100cf51a: strb.w       r3, [sp, #0x28]
100cf51e: add.w        r3, r6, #0x18
100cf522: bl           #0x100ed9dc
100cf526: ldr.w        r2, [r8, #0x54]
100cf52a: add          r3, sp, #0x28
100cf52c: str          r3, [sp, #0x20]
100cf52e: ldr          r3, [r2, #0x5c]
100cf530: mov          r1, r7
100cf532: str          r3, [sp, #0x1c]
100cf534: ldr          r3, [r2, #0x64]
100cf536: str          r3, [sp, #0x18]
100cf538: ldr          r3, [r2, #0x60]
100cf53a: str          r3, [sp, #0x14]
100cf53c: ldrb.w       r3, [r2, #0x58]
100cf540: str          r3, [sp, #0x10]
100cf542: ldrb.w       r3, [r2, #0x5a]
100cf546: str          r3, [sp, #0xc]
100cf548: ldrb.w       r3, [r2, #0x59]
100cf54c: str          r3, [sp, #8]
100cf54e: ldr.w        r3, [r2, #0x344]
100cf552: str          r3, [sp, #4]
100cf554: ldr.w        r3, [r2, #0x334]
100cf558: str          r3, [sp]
100cf55a: mul          r3, r5, r4
100cf55e: adds         r3, #0x80
100cf560: lsrs         r2, r3, #8
100cf562: mov          r3, sl
100cf564: bl           #0x100ed4ac
100cf568: ldrb.w       r3, [sp, #0x28]
100cf56c: str          r3, [r6, #4]
100cf56e: movs         r3, #0
100cf570: strb.w       r3, [sp, #0x28]
100cf574: cmp.w        sb, #0
100cf578: beq          #0x100cf598
100cf57a: ldr.w        r1, [r8, #0x54]
100cf57e: add          r3, sp, #0x28
100cf580: str          r3, [sp]
100cf582: ldr.w        r3, [r1, #0x398]
100cf586: ldr.w        r2, [r1, #0x36c]
100cf58a: ldrb.w       r1, [r1, #0x368]
100cf58e: mov          r0, sb
100cf590: bl           #0x100ed1f8
100cf594: ldrb.w       r3, [sp, #0x28]
100cf598: cmp          r3, #3
100cf59a: bls          #0x100cf59e
100cf59c: movs         r3, #0
100cf59e: str          r3, [r6]
100cf5a0: add.w        r3, r6, #0x94
100cf5a4: str          r3, [sp, #4]
100cf5a6: ldr          r1, [sp, #0x9c]
100cf5a8: add.w        r3, r6, #0x84
100cf5ac: str          r3, [sp]
100cf5ae: add.w        r3, r6, #0x74
100cf5b2: mov          r2, r6
100cf5b4: mov          r0, sb
100cf5b6: bl           #0x100cfa9c
100cf5ba: movs         r3, #0
100cf5bc: strd         r3, r3, [sp, #0x30]
100cf5c0: strd         r3, r3, [sp, #0x38]
100cf5c4: add          r3, sp, #0x38
100cf5c6: str          r3, [sp, #4]
100cf5c8: ldr          r7, [sp, #0x98]
100cf5ca: ldr          r4, [sp, #0x48]
100cf5cc: add          r3, sp, #0x30
100cf5ce: ldr.w        r0, [r8, #0x5c]
100cf5d2: str          r3, [sp]
100cf5d4: ldrb.w       r3, [sp, #0x94]
100cf5d8: mov          r2, r7
100cf5da: mov          r1, r4
100cf5dc: bl           #0x100ecc18
100cf5e0: movs         r3, #0
100cf5e2: str          r3, [sp, #0x2c]
100cf5e4: add          r3, sp, #0x2c
100cf5e6: str          r3, [sp]
100cf5e8: ldr          r3, [r6, #4]
100cf5ea: ldr          r1, [sp, #0x30]
100cf5ec: ldr          r2, [sp, #0x38]
100cf5ee: uxtb         r3, r3
100cf5f0: mov          r0, r4
100cf5f2: strd         r1, r2, [r6, #0x2c]
100cf5f6: bl           #0x100ecba0
100cf5fa: movs         r3, #0
100cf5fc: strd         r3, r3, [sp, #0x40]
100cf600: str          r3, [sp, #0x4c]
100cf602: str          r3, [sp, #0x38]
100cf604: add          r3, sp, #0x38
100cf606: str          r3, [sp, #8]
100cf608: add          r3, sp, #0x4c
100cf60a: str          r3, [sp, #4]
100cf60c: ldr.w        r0, [r8, #0x5c]
100cf610: ldr          r2, [sp, #0x2c]
100cf612: add          r3, sp, #0x40
100cf614: str          r3, [sp]
100cf616: add          r3, sp, #0x44
100cf618: mov          r1, sb
100cf61a: bl           #0x100eca08
100cf61e: ldr.w        r3, [r8, #0x54]
100cf622: mov          r2, r0
100cf624: str          r2, [sp, #0x2c]
100cf626: ldr.w        r3, [r3, #0x3a0]
100cf62a: cbz          r3, #0x100cf630
100cf62c: movs         r1, #1
100cf62e: b            #0x100cf632
100cf630: movs         r1, #0
100cf632: ldr          r3, [r6]
100cf634: movs         r5, #0
100cf636: str          r1, [sp, #0x30]
100cf638: cmp          r3, #0
100cf63a: beq          #0x100cf6c0
100cf63c: mov          sl, r6
100cf63e: add          r3, sp, #0x28
100cf640: ldr          r7, [r6, #4]
100cf642: mov          r4, r7
100cf644: cbz          r1, #0x100cf67c
100cf646: cbz          r5, #0x100cf67c
100cf648: movs         r4, #0
100cf64a: strb.w       r4, [sp, #0x28]
100cf64e: cmp.w        sb, #0
100cf652: beq          #0x100cf678
100cf654: ldr.w        r2, [r8, #0x54]
100cf658: str          r3, [sp]
100cf65a: mov          r0, sb
100cf65c: ldrb.w       r1, [r2, #0x368]
100cf660: ldr.w        r3, [r2, #0x3a0]
100cf664: ldr.w        r2, [r2, #0x36c]
100cf668: mla          r3, r1, r5, r3
100cf66c: bl           #0x100ed1f8
100cf670: ldrb.w       r4, [sp, #0x28]
100cf674: str          r0, [sp, #0x2c]
100cf676: b            #0x100cf67c
100cf678: ldr          r3, [pc, #0xd0] ; 0xfffffefa
100cf67a: str          r3, [sp, #0x2c]
100cf67c: movs         r0, #0
100cf67e: cbz          r7, #0x100cf68c
100cf680: lsls         r1, r4, #7
100cf682: mov          r0, r7
100cf684: cbnz         r0, #0x100cf688
100cf686: .byte        0xf9, 0xde
100cf688: bl           #0x10035cb0
100cf68c: ldr          r3, [sp, #0x4c]
100cf68e: ldr          r2, [sp, #0x44]
100cf690: mov          r1, r0
100cf692: str          r3, [sp]
100cf694: ldr          r3, [sp, #0x40]
100cf696: mov          r0, r5
100cf698: str          r6, [sp, #4]
100cf69a: bl           #0x100cfb68
100cf69e: ldr          r2, [sp, #0x38]
100cf6a0: adds         r5, r5, #1
100cf6a2: ldr          r1, [sp, #0x30]
100cf6a4: mul          r3, r4, r2
100cf6a8: lsrs         r2, r3, #7
100cf6aa: str.w        r2, [sl, #0x34]
100cf6ae: ldr          r3, [r6]
100cf6b0: add.w        sl, sl, #4
100cf6b4: cmp          r5, r3
100cf6b6: add          r3, sp, #0x28
100cf6b8: blo          #0x100cf640
100cf6ba: ldr          r2, [sp, #0x2c]
100cf6bc: ldr          r4, [sp, #0x48]
100cf6be: ldr          r7, [sp, #0x98]
100cf6c0: cbnz         r2, #0x100cf6e8
100cf6c2: movs         r3, #0
100cf6c4: ldr.w        r0, [r8, #0x5c]
100cf6c8: strb.w       r3, [sp, #0x28]
100cf6cc: strb.w       r3, [sp, #0x29]
100cf6d0: add.w        r3, sp, #0x29
100cf6d4: add          r2, sp, #0x28
100cf6d6: mov          r1, sb
100cf6d8: bl           #0x100ec870
100cf6dc: ldrb.w       r2, [sp, #0x28]
100cf6e0: str          r2, [r6, #8]
100cf6e2: ldrb.w       r2, [sp, #0x29]
100cf6e6: str          r2, [r6, #0xc]
100cf6e8: mov          r3, r6
100cf6ea: mov          r2, r4
100cf6ec: mov          r0, r8
100cf6ee: bl           #0x100cfbfc
100cf6f2: ldr.w        r0, [r8, #0x5c]
100cf6f6: ldrb.w       r3, [sp, #0x94]
100cf6fa: add.w        r2, r6, #0x10
100cf6fe: str          r2, [sp]
100cf700: sxtb         r2, r7
100cf702: mov          r1, r4
100cf704: bl           #0x100ec91c
100cf708: movs         r3, #0x80
100cf70a: str          r3, [r6, #0x14]
100cf70c: ldr.w        r1, [r8, #0x54]
100cf710: ldr.w        r3, [r1, #0x3a4]
100cf714: cbz          r3, #0x100cf742
100cf716: movs         r2, #0
100cf718: strb.w       r2, [sp, #0x29]
100cf71c: cmp.w        sb, #0
100cf720: beq          #0x100cf73c
100cf722: add.w        r2, sp, #0x29
100cf726: str          r2, [sp]
100cf728: ldr.w        r2, [r1, #0x36c]
100cf72c: ldrb.w       r1, [r1, #0x368]
100cf730: mov          r0, sb
100cf732: bl           #0x100ed1f8
100cf736: ldrb.w       r2, [sp, #0x29]
100cf73a: b            #0x100cf73e
100cf73c: ldr          r0, [pc, #0xc] ; 0xfffffefa
100cf73e: cbnz         r0, #0x100cf742
100cf740: str          r2, [r6, #0x14]
100cf742: add          sp, #0x68
100cf744: bl           #0x10036120
100cf748: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
