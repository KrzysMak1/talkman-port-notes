004e60e0: push.w       {r4, r5, r6, r7, r8, fp, lr}
004e60e4: add.w        fp, sp, #0x14
004e60e8: vpush        {d8, d9, d10}
004e60ec: sub          sp, #0x1c
004e60ee: mov          r5, r3
004e60f0: mov          r7, r2
004e60f2: mov          r8, r1
004e60f4: mov          r4, r0
004e60f6: cbnz         r5, #0x4e610a
004e60f8: vldr         s16, [r0, #0x38]
004e60fc: vldr         s17, [r0, #0x3c]
004e6100: vldr         s19, [r0, #0x48]
004e6104: vldr         s18, [r0, #0x4c]
004e6108: b            #0x4e611a
004e610a: vldr         s16, [r4, #0x40]
004e610e: vldr         s17, [r4, #0x44]
004e6112: vldr         s19, [r4, #0x50]
004e6116: vldr         s18, [r4, #0x54]
004e611a: ldr          r6, [sp, #0x50]
004e611c: movs         r1, #0
004e611e: ldr          r3, [r6, #8]
004e6120: mov          r0, r3
004e6122: ldr          r3, [r3]
004e6124: ldr          r3, [r3, #8]
004e6126: blx          r3
004e6128: vldr         s0, [r0]
004e612c: vcmpe.f32    s0, s19
004e6130: vmrs         apsr_nzcv, fpscr
004e6134: bge          #0x4e618c
004e6136: ldr          r3, [r6, #8]
004e6138: movs         r1, #0
004e613a: mov          r0, r3
004e613c: ldr          r3, [r3]
004e613e: ldr          r3, [r3, #8]
004e6140: blx          r3
004e6142: vldr         s0, [r0]
004e6146: vcmpe.f32    s0, s18
004e614a: vmrs         apsr_nzcv, fpscr
004e614e: bhi          #0x4e6156
004e6150: vmov.f32     s16, s17
004e6154: b            #0x4e618c
004e6156: vsub.f32     s20, s17, s16
004e615a: vsub.f32     s17, s19, s18
004e615e: vcmpe.f32    s20, #0
004e6162: vmrs         apsr_nzcv, fpscr
004e6166: bls          #0x4e618c
004e6168: vcmpe.f32    s17, #0
004e616c: vmrs         apsr_nzcv, fpscr
004e6170: bls          #0x4e618c
004e6172: ldr          r0, [r6, #8]
004e6174: movs         r1, #0
004e6176: ldr          r3, [r0]
004e6178: ldr          r3, [r3, #8]
004e617a: blx          r3
004e617c: vdiv.f32     s1, s20, s17
004e6180: vldr         s0, [r0]
004e6184: vsub.f32     s0, s0, s19
004e6188: vmls.f32     s16, s1, s0
004e618c: cbnz         r5, #0x4e61c0
004e618e: cbnz         r7, #0x4e61c0
004e6190: ldr          r3, [r6, #8]
004e6192: movs         r1, #0
004e6194: mov          r0, r3
004e6196: ldr          r3, [r3]
004e6198: ldr          r3, [r3, #8]
004e619a: blx          r3
004e619c: vldr         s0, [r4, #0x48]
004e61a0: vldr         s1, [r0]
004e61a4: vcmpe.f32    s1, s0
004e61a8: vmrs         apsr_nzcv, fpscr
004e61ac: bhs          #0x4e61c0
004e61ae: ldrb.w       r3, [sp, #0x54]
004e61b2: cmp          r3, #1
004e61b4: beq          #0x4e61bc
004e61b6: ldr          r3, [sp, #0x58]
004e61b8: cmp          r3, #1
004e61ba: bne          #0x4e61c0
004e61bc: vldr         s16, [r4, #0x38]
004e61c0: vldr         s0, [pc, #0x6c]
004e61c4: vldr         s1, [pc, #0x64]
004e61c8: vldr         s3, [pc, #0x5c]
004e61cc: vldr         s2, [pc, #0x54]
004e61d0: vdiv.f32     s4, s16, s0
004e61d4: vldr         s0, [pc, #0x48]
004e61d8: mov          r5, sp
004e61da: vmul.f32     s3, s4, s3
004e61de: vmul.f32     s5, s4, s0
004e61e2: vmul.f32     s0, s4, s1
004e61e6: vmul.f32     s1, s4, s2
004e61ea: vstr         s3, [sp]
004e61ee: vstr         s4, [r4, #4]
004e61f2: vstr         s5, [sp, #4]
004e61f6: vstr         s5, [sp, #0x10]
004e61fa: vstr         s0, [sp, #8]
004e61fe: vstr         s5, [sp, #0x14]
004e6202: vstr         s1, [sp, #0xc]
004e6206: ldm          r5!, {r0, r1, r2, r3}
004e6208: mov          r4, r8
004e620a: adds         r4, #0x10
004e620c: stm.w        r8, {r0, r1, r2, r3}
004e6210: ldm          r5!, {r2, r3}
004e6212: stm          r4!, {r2, r3}
004e6214: mov          r0, r8
004e6216: add          sp, #0x1c
004e6218: vpop         {d8, d9, d10}
004e621c: pop.w        {r4, r5, r6, r7, r8, fp, pc}
