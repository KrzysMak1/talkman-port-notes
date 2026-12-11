004af5f0: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004af5f4: add.w        fp, sp, #0x20
004af5f8: ldrb.w       r6, [sp, #0x34]
004af5fc: vldr         s6, [pc, #0x1b8]
004af600: ldr          r5, [sp, #0x2c]
004af602: mov          sb, r3
004af604: mov          sl, r2
004af606: mov          r8, r1
004af608: mov          lr, r0
004af60a: cbnz         r6, #0x4af62a
004af60c: vldr         s1, [r5, #8]
004af610: vldr         s0, [r5, #0x14]
004af614: vsub.f32     s4, s1, s0
004af618: vcvt.s32.f32 s4, s4
004af61c: vmov         r4, s4
004af620: str          r4, [r0]
004af622: cmp          r4, #0
004af624: bge          #0x4af62a
004af626: movs         r3, #0
004af628: str          r3, [r0]
004af62a: ldr          r2, [sp, #0x28]
004af62c: vldr         s5, [r5]
004af630: subs         r3, r2, #1
004af632: vmov         s4, r3
004af636: vcvt.f32.s32 s4, s4
004af63a: vcmpe.f32    s5, s4
004af63e: vmrs         apsr_nzcv, fpscr
004af642: bge          #0x4af65e
004af644: vmov         s4, r2
004af648: vcvt.f32.s32 s4, s4
004af64c: vcmpe.f32    s5, s4
004af650: vmrs         apsr_nzcv, fpscr
004af654: bge          #0x4af65e
004af656: vmov.f32     s0, s6
004af65a: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004af65e: vmov         s0, r2
004af662: vldr         s1, [pc, #0x150]
004af666: ldr          r7, [sp, #0x30]
004af668: movs         r4, #0
004af66a: vcvt.f32.s32 s0, s0
004af66e: vmul.f32     s0, s0, s1
004af672: vcvt.s32.f32 s0, s0
004af676: vmov         r3, s0
004af67a: cmp          r7, r3
004af67c: blt          #0x4af694
004af67e: subs         r3, r7, r3
004af680: adds         r0, r3, #1
004af682: add.w        r1, sb, r7, lsl #2
004af686: ldr          r2, [r1], #-4
004af68a: ldr          r3, [r1]
004af68c: subs         r3, r2, r3
004af68e: add          r4, r3
004af690: subs         r0, r0, #1
004af692: bne          #0x4af686
004af694: vldr         s4, [pc, #0x118]
004af698: ldrb.w       r3, [sp, #0x38]
004af69c: movs         r2, #0
004af69e: cbnz         r6, #0x4af6be
004af6a0: cbnz         r3, #0x4af6be
004af6a2: vldr         s1, [r5, #0x14]
004af6a6: vldr         s0, [pc, #0x104]
004af6aa: vsub.f32     s5, s0, s1
004af6ae: vcmpe.f32    s5, s4
004af6b2: vmrs         apsr_nzcv, fpscr
004af6b6: bhs          #0x4af6cc
004af6b8: vmov.f32     s5, s4
004af6bc: b            #0x4af6cc
004af6be: vldr         s5, [pc, #0xe8]
004af6c2: movs         r2, #1
004af6c4: cbnz         r3, #0x4af6c8
004af6c6: cbz          r6, #0x4af724
004af6c8: vldr         s5, [pc, #0xd8]
004af6cc: cbz          r6, #0x4af724
004af6ce: ldr.w        r3, [lr]
004af6d2: vldr         s2, [r5, #8]
004af6d6: vldr         s1, [r5, #0x14]
004af6da: vldr         s3, [pc, #0xc4]
004af6de: vmov         s0, r3
004af6e2: vsub.f32     s1, s2, s1
004af6e6: vcvt.f32.s32 s2, s0
004af6ea: vmul.f32     s0, s2, s3
004af6ee: vsub.f32     s1, s1, s2
004af6f2: vsub.f32     s0, s0, s2
004af6f6: vdiv.f32     s1, s1, s0
004af6fa: vcmpe.f32    s1, #0
004af6fe: vmrs         apsr_nzcv, fpscr
004af702: blt          #0x4af714
004af704: vcmpe.f32    s1, s4
004af708: vmrs         apsr_nzcv, fpscr
004af70c: bls          #0x4af718
004af70e: vmov.f32     s1, s4
004af712: b            #0x4af718
004af714: vmov.f32     s1, s6
004af718: vldr         s0, [pc, #0x80]
004af71c: vsub.f32     s4, s4, s1
004af720: vmla.f32     s4, s1, s0
004af724: ldr.w        r3, [sb, r7, lsl #2]
004af728: subs         r3, r3, r4
004af72a: cmp          r3, #1
004af72c: bhi          #0x4af730
004af72e: movs         r3, #1
004af730: vmov         s0, r4
004af734: vmov         s1, r3
004af738: vcvt.f32.s32 s0, s0
004af73c: vcvt.f32.s32 s1, s1
004af740: vmul.f32     s0, s0, s5
004af744: vmul.f32     s0, s0, s4
004af748: vdiv.f32     s1, s0, s1
004af74c: cbz          r2, #0x4af766
004af74e: vmov         s0, r8
004af752: vcvt.f32.s32 s0, s0
004af756: vcmpe.f32    s1, s0
004af75a: vmrs         apsr_nzcv, fpscr
004af75e: ble          #0x4af766
004af760: vmov.f32     s1, s0
004af764: b            #0x4af780
004af766: vmov         s0, r8
004af76a: vcvt.f32.s32 s0, s0
004af76e: vcmpe.f32    s1, s0
004af772: vmrs         apsr_nzcv, fpscr
004af776: ble          #0x4af780
004af778: vmov         s0, sl
004af77c: vcvt.f32.s32 s1, s0
004af780: vcmpe.f32    s1, #0
004af784: vmrs         apsr_nzcv, fpscr
004af788: ble          #0x4af792
004af78a: vmov.f32     s0, s1
004af78e: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004af792: vmov.f32     s0, s6
004af796: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
