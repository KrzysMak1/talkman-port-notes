004e66dc: push.w       {r4, r5, r6, r7, fp, lr}
004e66e0: add.w        fp, sp, #0x10
004e66e4: vldr         d2, [pc, #0x134]
004e66e8: vldr         d1, [pc, #0x128]
004e66ec: mov          r6, r0
004e66ee: ldrb         r3, [r6, #4]
004e66f0: mov          r0, r2
004e66f2: vmla.f64     d1, d0, d2
004e66f6: mov          r5, r1
004e66f8: vcvt.u32.f64 s0, d1
004e66fc: vmov         r7, s0
004e6700: cbz          r3, #0x4e672a
004e6702: movs         r3, #0
004e6704: ldr          r4, [r6, #0xc]
004e6706: strb         r3, [r6, #4]
004e6708: movs         r2, #0
004e670a: ldrb         r3, [r2, r5]
004e670c: adds         r2, r2, #1
004e670e: cmp.w        r2, #0x100
004e6712: vmov         s0, r3
004e6716: vcvt.f32.s32 s0, s0
004e671a: vstr         s0, [r4]
004e671e: add.w        r4, r4, #4
004e6722: blo          #0x4e670a
004e6724: str          r7, [r6, #8]
004e6726: pop.w        {r4, r5, r6, r7, fp, pc}
004e672a: ldr          r3, [r6, #8]
004e672c: vldr         s5, [pc, #0xe0]
004e6730: subs         r2, r7, r3
004e6732: eor.w        r3, r2, r2, asr #31
004e6736: sub.w        r3, r3, r2, asr #31
004e673a: cmp          r0, #0xff
004e673c: beq          #0x4e6772
004e673e: cmp          r3, #1
004e6740: bgt          #0x4e6748
004e6742: vldr         s4, [pc, #0xbc]
004e6746: b            #0x4e6776
004e6748: cmp          r3, #0x1e
004e674a: blt          #0x4e6752
004e674c: vldr         s4, [pc, #0xbc]
004e6750: b            #0x4e6776
004e6752: subs         r3, r3, #1
004e6754: vldr         s2, [pc, #0xb0]
004e6758: vmov         s0, r3
004e675c: vldr         s1, [pc, #0xa4]
004e6760: vldr         s4, [pc, #0x9c]
004e6764: vcvt.f32.s32 s0, s0
004e6768: vdiv.f32     s0, s0, s2
004e676c: vmla.f32     s4, s0, s1
004e6770: b            #0x4e6776
004e6772: vmov.f32     s4, s5
004e6776: vldr         s3, [pc, #0x84]
004e677a: vsub.f32     s7, s5, s4
004e677e: vldr         s5, [pc, #0x78]
004e6782: movs         r0, #0
004e6784: ldr          r3, [r6, #0xc]
004e6786: ldrb         r2, [r5]
004e6788: adds         r1, r0, r3
004e678a: vldr         s0, [r1]
004e678e: vmov         s1, r2
004e6792: vmul.f32     s2, s0, s7
004e6796: vcvt.f32.s32 s0, s1
004e679a: vmla.f32     s2, s0, s4
004e679e: vstr         s2, [r1]
004e67a2: ldrb         r3, [r5]
004e67a4: ldr          r2, [r6, #0xc]
004e67a6: vmov         s0, r3
004e67aa: adds         r1, r0, r2
004e67ac: vldr         s6, [r1]
004e67b0: vcvt.f32.s32 s1, s0
004e67b4: vsub.f32     s0, s1, s6
004e67b8: vabs.f32     s2, s0
004e67bc: vcmpe.f32    s3, s2
004e67c0: vmrs         apsr_nzcv, fpscr
004e67c4: bge          #0x4e67ca
004e67c6: vmov.f32     s3, s2
004e67ca: vadd.f32     s0, s6, s5
004e67ce: adds         r0, r0, #4
004e67d0: cmp.w        r0, #0x400
004e67d4: vcvt.u32.f32 s0, s0
004e67d8: vmov         r3, s0
004e67dc: strb         r3, [r5], #1
004e67e0: blo          #0x4e6784
004e67e2: vcmpe.f32    s3, s5
004e67e6: vmrs         apsr_nzcv, fpscr
004e67ea: bhs          #0x4e67f4
004e67ec: ldr          r3, [r6, #8]
004e67ee: cmp          r3, r7
004e67f0: beq          #0x4e67f4
004e67f2: str          r7, [r6, #8]
004e67f4: pop.w        {r4, r5, r6, r7, fp, pc}
