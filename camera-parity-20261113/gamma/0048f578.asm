0048f578: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
0048f57c: add.w        fp, sp, #0x18
0048f580: mov          r6, r1
0048f582: addw         r1, r0, #0xc18
0048f586: mov          r5, r0
0048f588: adds         r0, #8
0048f58a: mov          r8, r3
0048f58c: mov          r7, r2
0048f58e: bl           #0x43f8fc
0048f592: movw         r4, #0x1828
0048f596: movs         r3, #0
0048f598: add.w        lr, r5, r4
0048f59c: str.w        r3, [r5, #0xbe8]
0048f5a0: ldr.w        r4, [lr, #4]
0048f5a4: cmp          r4, r6
0048f5a6: mov          r1, r4
0048f5a8: it           lo
0048f5aa: movlo        r1, r6
0048f5ac: cmp          r1, r7
0048f5ae: bhi          #0x48f5b8
0048f5b0: cmp          r4, r6
0048f5b2: bhs          #0x48f5ba
0048f5b4: mov          r4, r6
0048f5b6: b            #0x48f5ba
0048f5b8: mov          r4, r7
0048f5ba: str          r4, [r5, #0x14]
0048f5bc: ldr.w        r3, [lr, #4]
0048f5c0: ldrh.w       r2, [lr, #0xc]
0048f5c4: ldrh.w       r1, [lr, #0x10]
0048f5c8: vldr         s4, [pc, #0xec]
0048f5cc: vmov         s0, r3
0048f5d0: vmov         s1, r2
0048f5d4: vcvt.f32.u32 s3, s0
0048f5d8: vcvt.f32.s32 s0, s1
0048f5dc: vmov         s2, r1
0048f5e0: vldr         s5, [pc, #0xd0]
0048f5e4: vmul.f32     s1, s0, s3
0048f5e8: vcvt.f32.s32 s0, s2
0048f5ec: vmul.f32     s0, s1, s0
0048f5f0: vmul.f32     s0, s0, s4
0048f5f4: vdiv.f32     s0, s0, s3
0048f5f8: vmul.f32     s1, s0, s5
0048f5fc: vcmpe.f32    s1, s5
0048f600: vmrs         apsr_nzcv, fpscr
0048f604: blt          #0x48f60c
0048f606: vmov.f32     s2, s1
0048f60a: b            #0x48f610
0048f60c: vmov.f32     s2, s5
0048f610: vmov         s0, r8
0048f614: vcvt.f32.s32 s0, s0
0048f618: vcmpe.f32    s2, s0
0048f61c: vmrs         apsr_nzcv, fpscr
0048f620: bhi          #0x48f636
0048f622: vcmpe.f32    s1, s5
0048f626: vmrs         apsr_nzcv, fpscr
0048f62a: blt          #0x48f632
0048f62c: vmov.f32     s0, s1
0048f630: b            #0x48f636
0048f632: vmov.f32     s0, s5
0048f636: vcvt.u32.f32 s0, s0
0048f63a: vmov         r3, s0
0048f63e: uxth         r3, r3
0048f640: strh         r3, [r5, #0x1c]
0048f642: vmov         s0, r3
0048f646: vcvt.f32.s32 s0, s0
0048f64a: vdiv.f32     s0, s1, s0
0048f64e: vmul.f32     s1, s0, s5
0048f652: vcmpe.f32    s1, s5
0048f656: vmrs         apsr_nzcv, fpscr
0048f65a: blt          #0x48f662
0048f65c: vmov.f32     s2, s1
0048f660: b            #0x48f666
0048f662: vmov.f32     s2, s5
0048f666: ldr          r3, [sp, #0x20]
0048f668: vmov         s0, r3
0048f66c: vcvt.f32.s32 s0, s0
0048f670: vcmpe.f32    s2, s0
0048f674: vmrs         apsr_nzcv, fpscr
0048f678: bhi          #0x48f69c
0048f67a: vcmpe.f32    s1, s5
0048f67e: vmrs         apsr_nzcv, fpscr
0048f682: bge          #0x48f6a0
0048f684: vcvt.u32.f32 s0, s5
0048f688: vmov.f32     s1, s5
0048f68c: vmov         r3, s0
0048f690: strh         r3, [r5, #0x20]
0048f692: mov.w        r3, #0x100
0048f696: strh         r3, [r5, #0x24]
0048f698: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
0048f69c: vmov.f32     s1, s0
0048f6a0: vcvt.u32.f32 s0, s1
0048f6a4: vmov         r3, s0
0048f6a8: strh         r3, [r5, #0x20]
0048f6aa: mov.w        r3, #0x100
0048f6ae: strh         r3, [r5, #0x24]
0048f6b0: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
