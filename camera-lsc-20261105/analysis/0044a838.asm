0044a838: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0044a83c: add.w        fp, sp, #0x1c
0044a840: sub          sp, #0x14
0044a842: ldrb.w       r0, [sp, #0x44]
0044a846: mov          r5, r3
0044a848: mov          r3, r2
0044a84a: movs         r4, #2
0044a84c: str          r3, [sp, #0x10]
0044a84e: strd         r4, r1, [sp]
0044a852: cbz          r0, #0x44a858
0044a854: movs         r4, #0
0044a856: str          r4, [sp]
0044a858: vmov         s0, r3
0044a85c: vldr         d1, [pc, #0x198]
0044a860: vldr         d2, [pc, #0x18c]
0044a864: cmp          r1, #0
0044a866: vcvt.f64.u32 d0, s0
0044a86a: vmul.f64     d0, d0, d1
0044a86e: vdiv.f64     d0, d0, d2
0044a872: vcvt.s32.f64 s0, d0
0044a876: vmov         r1, s0
0044a87a: beq.w        #0x44a9da
0044a87e: ldr.w        r8, [sp, #0x38]
0044a882: cmp.w        r8, #0
0044a886: beq.w        #0x44a9da
0044a88a: ldr.w        sb, [sp, #0x3c]
0044a88e: cmp.w        sb, #0
0044a892: beq.w        #0x44a9da
0044a896: ldr.w        sl, [sp, #0x40]
0044a89a: cmp.w        sl, #0
0044a89e: beq.w        #0x44a9da
0044a8a2: vldr         s3, [pc, #0x148]
0044a8a6: movs         r3, #0
0044a8a8: movs         r2, #0
0044a8aa: movw         lr, #0xfff
0044a8ae: strh.w       lr, [sl, r3, lsl #1]
0044a8b2: strh.w       lr, [r8, r3, lsl #1]
0044a8b6: add.w        r3, sb, r3, lsl #2
0044a8ba: vstr         s3, [r3]
0044a8be: adds         r3, r2, #1
0044a8c0: uxtb         r3, r3
0044a8c2: mov          r2, r3
0044a8c4: cmp          r3, #8
0044a8c6: blo          #0x44a8ae
0044a8c8: strh.w       lr, [r8, r3, lsl #1]
0044a8cc: add.w        r3, sb, r3, lsl #2
0044a8d0: movs         r0, #0
0044a8d2: vstr         s3, [r3]
0044a8d6: lsl.w        r3, r5, r4
0044a8da: strh.w       r0, [r8]
0044a8de: movs         r2, #1
0044a8e0: movs         r7, #2
0044a8e2: subs         r1, r1, r3
0044a8e4: vstr         s3, [sb]
0044a8e8: ldr.w        lr, [sp, #4]
0044a8ec: strh.w       r3, [sl]
0044a8f0: strd         r3, r1, [sp, #8]
0044a8f4: strh.w       r0, [r8, #2]
0044a8f8: ldrb.w       r3, [lr, #0x299]
0044a8fc: adds         r7, r7, #1
0044a8fe: cmp          r3, r7
0044a900: blt          #0x44a97c
0044a902: adds         r2, r2, #1
0044a904: uxtb         r3, r2
0044a906: str          r3, [sp, #4]
0044a908: lsls         r5, r3, #1
0044a90a: ldr.w        r3, [lr, #0x29c]
0044a90e: subs         r4, r5, #2
0044a910: add.w        r6, r5, sl
0044a914: ldrh.w       r2, [r3, r4, lsl #1]
0044a918: mul          r0, r2, r1
0044a91c: ldr          r1, [pc, #0xc8] ; literal 0x80008001
0044a91e: umull        r1, r3, r0, r1
0044a922: ldr          r2, [sp, #8]
0044a924: add.w        r3, r2, r3, lsr #15
0044a928: strh         r3, [r6, #-0x2]
0044a92c: ldr.w        r2, [lr, #0x29c]
0044a930: ldr          r3, [pc, #0xb4] ; literal 0x80008001
0044a932: add.w        r1, r2, r4, lsl #1
0044a936: ldrh         r0, [r1, #2]
0044a938: rsb          r2, r0, r0, lsl #12
0044a93c: umull        r3, r1, r2, r3
0044a940: add.w        r0, r5, r8
0044a944: ldrh         r3, [r0, #-0x2]
0044a948: lsrs         r2, r1, #0xf
0044a94a: uxth         r1, r2
0044a94c: subs         r2, r1, r3
0044a94e: strh.w       r1, [r5, r8]
0044a952: ldrh         r1, [r6, #-0x4]
0044a956: ldrh         r3, [r6, #-0x2]
0044a95a: vmov         s0, r2
0044a95e: subs         r2, r3, r1
0044a960: ldr          r1, [sp, #0xc]
0044a962: vcvt.f32.s32 s2, s0
0044a966: vmov         s0, r2
0044a96a: ldr          r2, [sp, #4]
0044a96c: add.w        r3, sb, r2, lsl #2
0044a970: vcvt.f32.s32 s1, s0
0044a974: vdiv.f32     s2, s2, s1
0044a978: vstr         s2, [r3, #-4]
0044a97c: cmp          r7, #8
0044a97e: blt          #0x44a8f8
0044a980: adds         r3, r2, #1
0044a982: ldr          r0, [sp, #0x10]
0044a984: uxtb         r2, r3
0044a986: ldr          r3, [sp]
0044a988: add.w        r1, sl, r2, lsl #1
0044a98c: movw         lr, #0xfff
0044a990: lsl.w        r3, r0, r3
0044a994: strh         r3, [r1, #-0x2]
0044a998: add.w        r3, r8, r2, lsl #1
0044a99c: ldrh         r3, [r3, #-0x2]
0044a9a0: strh.w       lr, [r8, r2, lsl #1]
0044a9a4: add.w        r0, sb, r2, lsl #2
0044a9a8: sub.w        r3, lr, r3
0044a9ac: ldrh         r2, [r1, #-0x4]
0044a9b0: vmov         s0, r3
0044a9b4: ldrh         r3, [r1, #-0x2]
0044a9b8: vstr         s3, [r0]
0044a9bc: subs         r3, r3, r2
0044a9be: vcvt.f32.s32 s1, s0
0044a9c2: vmov         s0, r3
0044a9c6: vcvt.f32.s32 s0, s0
0044a9ca: vdiv.f32     s0, s1, s0
0044a9ce: vstr         s0, [r0, #-4]
0044a9d2: movs         r0, #0
0044a9d4: add          sp, #0x14
0044a9d6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0044a9da: ldr          r0, [pc, #8] ; literal 0xfffffefa
0044a9dc: add          sp, #0x14
0044a9de: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
