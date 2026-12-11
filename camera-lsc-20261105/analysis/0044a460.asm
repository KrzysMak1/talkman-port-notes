0044a460: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
0044a464: add.w        fp, sp, #0x18
0044a468: ldrh         r5, [r2]
0044a46a: mov          r6, r0
0044a46c: ldrh         r4, [r2, #2]
0044a46e: cmp          r6, r5
0044a470: mov          r8, r3
0044a472: bhi          #0x44a47e
0044a474: ldr          r3, [sp, #0x20]
0044a476: movs         r0, #0
0044a478: strh         r4, [r3]
0044a47a: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
0044a47e: mov          r0, r4
0044a480: mov          r3, r5
0044a482: movs         r7, #0
0044a484: adds         r7, r7, #1
0044a486: adds         r2, r2, #4
0044a488: cmp          r7, r8
0044a48a: bge          #0x44a4b2
0044a48c: ldrh         r3, [r2]
0044a48e: ldrh         r0, [r2, #2]
0044a490: mov          lr, r3
0044a492: cmp          r3, r5
0044a494: blo          #0x44a49a
0044a496: cmp          r3, r1
0044a498: bls          #0x44a49e
0044a49a: mov          r0, r4
0044a49c: mov          r3, r1
0044a49e: cmp          r5, r6
0044a4a0: bhi          #0x44a4a6
0044a4a2: cmp          r3, r6
0044a4a4: bhs          #0x44a4b2
0044a4a6: cmp          r3, r1
0044a4a8: bhs          #0x44a4b2
0044a4aa: mov          r5, r3
0044a4ac: mov          r4, r0
0044a4ae: cmp          lr, r1
0044a4b0: blo          #0x44a484
0044a4b2: movs         r2, #0
0044a4b4: movs         r7, #1
0044a4b6: cmp          r6, r1
0044a4b8: bhi          #0x44a4be
0044a4ba: subs         r2, r3, r6
0044a4bc: subs         r7, r6, r5
0044a4be: mul          r3, r4, r2
0044a4c2: add          r2, r7
0044a4c4: mla          r3, r0, r7, r3
0044a4c8: vmov         s0, r2
0044a4cc: vmov         s1, r3
0044a4d0: vcvt.f32.s32 s2, s0
0044a4d4: ldr          r2, [sp, #0x20]
0044a4d6: vcvt.f32.s32 s0, s1
0044a4da: movs         r0, #0
0044a4dc: vldr         s1, [pc, #0x18]
0044a4e0: vdiv.f32     s0, s0, s2
0044a4e4: vadd.f32     s0, s0, s1
0044a4e8: vcvt.u32.f32 s0, s0
0044a4ec: vmov         r3, s0
0044a4f0: strh         r3, [r2]
0044a4f2: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
