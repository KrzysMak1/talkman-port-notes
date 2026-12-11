0048f1b8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0048f1bc: add.w        fp, sp, #0x1c
0048f1c0: sub          sp, #0x1c
0048f1c2: mov          r7, r1
0048f1c4: ldrd         r6, r3, [r7]
0048f1c8: mov          lr, r2
0048f1ca: str          r2, [sp, #0x10]
0048f1cc: movs         r2, #1
0048f1ce: lsl.w        r3, r2, r3
0048f1d2: subs         r3, r3, #1
0048f1d4: vldr         d4, [pc, #0x23c]
0048f1d8: vmov         s0, r3
0048f1dc: movs         r4, #0
0048f1de: str          r7, [sp]
0048f1e0: vcvt.f64.s32 d0, s0
0048f1e4: vdiv.f64     d5, d4, d0
0048f1e8: cbz          r6, #0x48f222
0048f1ea: vldr         d3, [pc, #0x220]
0048f1ee: mov          r5, lr
0048f1f0: ldr          r3, [r7, #8]
0048f1f2: vmov.f64     d2, d3
0048f1f6: ldrb         r0, [r3, r4]
0048f1f8: vmov         s0, r0
0048f1fc: vcvt.f64.u32 d1, s0
0048f200: vmla.f64     d2, d1, d5
0048f204: vcvt.u32.f64 s1, d2
0048f208: vmov         r3, s1
0048f20c: strh.w       r3, [r5, #0x738]
0048f210: ldr          r2, [r7, #0xc]
0048f212: ldrh.w       r1, [r2, r4, lsl #1]
0048f216: adds         r4, r4, #1
0048f218: strh.w       r1, [r5, #0x938]
0048f21c: adds         r5, r5, #2
0048f21e: cmp          r4, r6
0048f220: blo          #0x48f1f0
0048f222: movs         r0, #0
0048f224: movs         r4, #0xff
0048f226: movs         r2, #0
0048f228: cbz          r6, #0x48f258
0048f22a: ldr          r5, [r7, #8]
0048f22c: subs         r7, r6, #1
0048f22e: subs         r1, r6, #1
0048f230: add.w        lr, r5, #1
0048f234: ldrb         r3, [r5, r2]
0048f236: cmp          r3, #0
0048f238: add.w        r3, lr, r1
0048f23c: ldrb         r3, [r3, #-0x1]
0048f240: it           eq
0048f242: moveq        r0, r2
0048f244: cmp          r3, r7
0048f246: it           eq
0048f248: moveq        r4, r1
0048f24a: adds         r2, r2, #1
0048f24c: subs         r1, r1, #1
0048f24e: cmp          r2, r6
0048f250: blo          #0x48f234
0048f252: ldr          r7, [sp]
0048f254: ldr.w        lr, [sp, #0x10]
0048f258: subs         r5, r4, #1
0048f25a: adds         r1, r0, #1
0048f25c: strd         r5, r1, [sp, #0x14]
0048f260: cmp          r1, r5
0048f262: bge.w        #0x48f3fe
0048f266: subs         r3, r6, #2
0048f268: cmp          r0, r3
0048f26a: bge.w        #0x48f3fe
0048f26e: cmp          r4, #1
0048f270: ble.w        #0x48f3fe
0048f274: subs         r6, r1, r0
0048f276: subs         r3, r0, #1
0048f278: sub.w        r8, r4, r1
0048f27c: vldr         d3, [pc, #0x184]
0048f280: strd         r8, r3, [sp, #8]
0048f284: mov          sb, r1
0048f286: str          r6, [sp, #4]
0048f288: add.w        sl, lr, r1, lsl #1
0048f28c: cmp          r6, r8
0048f28e: mov          r3, r6
0048f290: it           gt
0048f292: movgt        r3, r8
0048f294: cmp          r3, #0xf
0048f296: it           ge
0048f298: movge        r2, #0xf
0048f29a: bge          #0x48f2a4
0048f29c: cmp          r6, r8
0048f29e: mov          r2, r6
0048f2a0: it           gt
0048f2a2: movgt        r2, r8
0048f2a4: ldr          r3, [r7, #8]
0048f2a6: mov.w        lr, #1
0048f2aa: cmp          r2, #1
0048f2ac: ldrb.w       r4, [r3, sb]
0048f2b0: ble          #0x48f2ea
0048f2b2: mov          r5, r3
0048f2b4: ldr          r3, [sp, #0xc]
0048f2b6: adds         r0, r6, r1
0048f2b8: adds         r1, r3, r6
0048f2ba: subs         r7, r2, #1
0048f2bc: cmp          r1, #0
0048f2be: it           le
0048f2c0: movle        r3, #0
0048f2c2: it           gt
0048f2c4: movgt        r3, r1
0048f2c6: ldrb         r3, [r5, r3]
0048f2c8: add.w        lr, lr, #2
0048f2cc: adds         r2, r3, r4
0048f2ce: cmp          r0, #0xff
0048f2d0: it           ge
0048f2d2: movge        r3, #0xff
0048f2d4: it           lt
0048f2d6: movlt        r3, r0
0048f2d8: ldrb         r3, [r5, r3]
0048f2da: subs         r1, r1, #1
0048f2dc: adds         r0, r0, #1
0048f2de: adds         r4, r3, r2
0048f2e0: subs         r7, r7, #1
0048f2e2: bne          #0x48f2bc
0048f2e4: ldr          r7, [sp]
0048f2e6: ldrd         r5, r1, [sp, #0x14]
0048f2ea: asr.w        r3, lr, #2
0048f2ee: vmov         s0, r4
0048f2f2: vmov         s1, r3
0048f2f6: vcvt.f64.s32 d1, s0
0048f2fa: vcvt.f64.s32 d2, s1
0048f2fe: vmov         s0, lr
0048f302: vmla.f64     d2, d1, d5
0048f306: vcvt.f64.s32 d0, s0
0048f30a: vdiv.f64     d0, d2, d0
0048f30e: vcmpe.f64    d0, #0
0048f312: vmrs         apsr_nzcv, fpscr
0048f316: bls          #0x48f328
0048f318: vcmpe.f64    d4, d0
0048f31c: vmrs         apsr_nzcv, fpscr
0048f320: bhi          #0x48f328
0048f322: vmov.f64     d0, d4
0048f326: b            #0x48f336
0048f328: vcmpe.f64    d0, #0
0048f32c: vmrs         apsr_nzcv, fpscr
0048f330: bhi          #0x48f336
0048f332: vmov.f64     d0, d3
0048f336: vcvt.u32.f64 s0, d0
0048f33a: add.w        sb, sb, #1
0048f33e: vmov         r3, s0
0048f342: adds         r6, r6, #1
0048f344: sub.w        r8, r8, #1
0048f348: cmp          sb, r5
0048f34a: strh.w       r3, [sl, #0x738]
0048f34e: add.w        sl, sl, #2
0048f352: ble          #0x48f28c
0048f354: ldrd         r7, r6, [sp, #4]
0048f358: ldr.w        sl, [sp]
0048f35c: mov          r8, r1
0048f35e: movw         sb, #0xffff
0048f362: cmp          r7, r6
0048f364: mov          r3, r7
0048f366: it           gt
0048f368: movgt        r3, r6
0048f36a: cmp          r3, #0xf
0048f36c: it           ge
0048f36e: movge        r0, #0xf
0048f370: bge          #0x48f37a
0048f372: cmp          r7, r6
0048f374: mov          r0, r7
0048f376: it           gt
0048f378: movgt        r0, r6
0048f37a: ldr.w        r3, [sl, #0xc]
0048f37e: movs         r5, #1
0048f380: cmp          r0, #1
0048f382: ldrh.w       r4, [r3, r8, lsl #1]
0048f386: ble          #0x48f3c0
0048f388: mov          r6, r3
0048f38a: ldr          r3, [sp, #0xc]
0048f38c: add          r1, r7
0048f38e: adds         r2, r3, r7
0048f390: subs         r7, r0, #1
0048f392: cmp          r2, #0
0048f394: it           le
0048f396: movle        r3, #0
0048f398: it           gt
0048f39a: movgt        r3, r2
0048f39c: ldrh.w       r3, [r6, r3, lsl #1]
0048f3a0: adds         r0, r3, r4
0048f3a2: cmp          r1, #0xff
0048f3a4: it           ge
0048f3a6: movge        r3, #0xff
0048f3a8: it           lt
0048f3aa: movlt        r3, r1
0048f3ac: ldrh.w       r3, [r6, r3, lsl #1]
0048f3b0: adds         r5, r5, #2
0048f3b2: subs         r2, r2, #1
0048f3b4: adds         r4, r3, r0
0048f3b6: adds         r1, r1, #1
0048f3b8: subs         r7, r7, #1
0048f3ba: bne          #0x48f392
0048f3bc: ldrd         r7, r6, [sp, #4]
0048f3c0: add.w        r1, r4, r5, asr #2
0048f3c4: mov          r0, r5
0048f3c6: cbnz         r0, #0x48f3ca
0048f3c8: .byte        0xf9, 0xde
0048f3ca: bl           #0x4015ec
0048f3ce: cmp          r0, #0
0048f3d0: ble          #0x48f3de
0048f3d2: cmp          r0, sb
0048f3d4: it           ge
0048f3d6: movge        r0, sb
0048f3d8: bge          #0x48f3e0
0048f3da: cmp          r0, #0
0048f3dc: bgt          #0x48f3e0
0048f3de: movs         r0, #0
0048f3e0: ldr          r3, [sp, #0x10]
0048f3e2: adds         r7, r7, #1
0048f3e4: subs         r6, r6, #1
0048f3e6: add.w        r3, r3, r8, lsl #1
0048f3ea: strh.w       r0, [r3, #0x938]
0048f3ee: ldrd         r3, r1, [sp, #0x14]
0048f3f2: add.w        r8, r8, #1
0048f3f6: strd         r7, r6, [sp, #4]
0048f3fa: cmp          r8, r3
0048f3fc: ble          #0x48f362
0048f3fe: add          sp, #0x1c
0048f400: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
