0064e6b8: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0064e6bc: add.w    fp, sp, #0x1c
0064e6c0: vpush    {d8}
0064e6c4: sub      sp, #0x2c
0064e6c6: movw     sl, #0x28bc
0064e6ca: movt     sl, #0x60 ; =006028bc .data:006028bc
0064e6ce: mov      r7, r0
0064e6d0: movw     r3, #0x58bc
0064e6d4: ldr.w    r1, [sl]
0064e6d8: ldr      r3, [r7, r3]
0064e6da: movs     r5, #0
0064e6dc: vldr     s16, [pc, #0x194]
0064e6e0: movw     r0, #0x5d40
0064e6e4: movt     r0, #0x66 ; =00665d40 'af_util_get_lens_sag_compensation'
0064e6e8: mov.w    r6, #0x800
0064e6ec: tst      r1, r6
0064e6ee: addw     r4, r3, #0x474
0064e6f2: mov      r8, r5
0064e6f4: mov      sb, r5
0064e6f6: beq      #0x64e728
0064e6f8: ldrb     r3, [r4]
0064e6fa: movw     r2, #0x5044
0064e6fe: movt     r2, #0x66 ; =00665044 '..\\..\\src\\af_util.c'
0064e702: str      r0, [sp, #4]
0064e704: str      r3, [sp, #8]
0064e706: movw     r3, #0x5d64
0064e70a: movt     r3, #0x66 ; =00665d64 '%s: Lens Sag Comp Enabled: %d'
0064e70e: movs     r1, #3
0064e710: movs     r0, #2
0064e712: str      r3, [sp]
0064e714: movw     r3, #0x78a
0064e718: bl       #0x543bf4
0064e71c: ldr.w    r1, [sl]
0064e720: movw     r0, #0x5d40
0064e724: movt     r0, #0x66 ; =00665d40 'af_util_get_lens_sag_compensation'
0064e728: ldrb     r3, [r4]
0064e72a: cmp      r3, #0
0064e72c: beq      #0x64e80c
0064e72e: movw     r3, #0x4888
0064e732: ldrb     r3, [r7, r3]
0064e734: cmp      r3, #0
0064e736: beq      #0x64e80c
0064e738: tst      r1, r6
0064e73a: beq      #0x64e77c
0064e73c: vldr     s0, [r4, #0x10]
0064e740: str      r0, [sp, #4]
0064e742: movs     r1, #3
0064e744: movs     r0, #2
0064e746: vcvt.f64.f32 d0, s0
0064e74a: vmov     r3, r2, d0
0064e74e: str      r3, [sp, #0x18]
0064e750: ldr      r3, [r4, #0xc]
0064e752: str      r2, [sp, #0x1c]
0064e754: movw     r2, #0x5044
0064e758: movt     r2, #0x66 ; =00665044 '..\\..\\src\\af_util.c'
0064e75c: str      r3, [sp, #0x10]
0064e75e: ldr      r3, [r4, #4]
0064e760: str      r3, [sp, #0xc]
0064e762: ldr      r3, [r4, #8]
0064e764: str      r3, [sp, #8]
0064e766: movw     r3, #0x5e48
0064e76a: movt     r3, #0x66 ; =00665e48 '%s: f_dac - FU: %u FF: %u FD: %u fdist: %f'
0064e76e: str      r3, [sp]
0064e770: mov.w    r3, #0x790
0064e774: bl       #0x543bf4
0064e778: ldr.w    r1, [sl]
0064e77c: ldrd     r2, r3, [r4, #4]
0064e780: tst      r1, r6
0064e782: sub.w    r8, r2, r3
0064e786: ldr      r3, [r4, #0xc]
0064e788: movw     r4, #0x4894
0064e78c: sub.w    sb, r3, r2
0064e790: beq      #0x64e7d0
0064e792: adds     r3, r7, r4
0064e794: movs     r1, #3
0064e796: vldr     s0, [r3]
0064e79a: movs     r0, #2
0064e79c: vcvt.f64.f32 d0, s0
0064e7a0: vmov     r3, r2, d0
0064e7a4: str      r3, [sp, #8]
0064e7a6: movw     r3, #0x5d40
0064e7aa: movt     r3, #0x66 ; =00665d40 'af_util_get_lens_sag_compensation'
0064e7ae: str      r2, [sp, #0xc]
0064e7b0: movw     r2, #0x5044
0064e7b4: movt     r2, #0x66 ; =00665044 '..\\..\\src\\af_util.c'
0064e7b8: str      r3, [sp, #4]
0064e7ba: movw     r3, #0x5e74
0064e7be: movt     r3, #0x66 ; =00665e74 '%s: Input gravity vector: %f'
0064e7c2: str      r3, [sp]
0064e7c4: movw     r3, #0x799
0064e7c8: bl       #0x543bf4
0064e7cc: ldr.w    r1, [sl]
0064e7d0: adds     r3, r7, r4
0064e7d2: vldr     s0, [pc, #0xa8]
0064e7d6: vldr     s1, [r3]
0064e7da: movw     r3, #0x76a0
0064e7de: add      r3, r7
0064e7e0: vdiv.f32 s16, s1, s0
0064e7e4: vstr     s1, [r3]
0064e7e8: vcmpe.f32 s16, #0
0064e7ec: vmrs     apsr_nzcv, fpscr
0064e7f0: ble      #0x64e7f8
0064e7f2: vmov     s0, r8
0064e7f6: b        #0x64e7fc
0064e7f8: vmov     s0, sb
0064e7fc: vcvt.f32.s32 s0, s0
0064e800: vmul.f32 s0, s0, s16
0064e804: vcvt.s32.f32 s0, s0
0064e808: vmov     r5, s0
0064e80c: rsbs     r4, r5, #0
0064e80e: tst      r1, r6
0064e810: beq      #0x64e868
0064e812: vldr     d0, [pc, #0x60]
0064e816: movw     r2, #0x5044
0064e81a: movt     r2, #0x66 ; =00665044 '..\\..\\src\\af_util.c'
0064e81e: str      r4, [sp, #0x20]
0064e820: vmov     r3, r1, d0
0064e824: vcvt.f64.f32 d0, s16
0064e828: str.w    sb, [sp, #0x14]
0064e82c: str      r3, [sp, #0x18]
0064e82e: str      r1, [sp, #0x1c]
0064e830: vmov     r3, r1, d0
0064e834: str.w    r8, [sp, #0x10]
0064e838: str      r3, [sp, #8]
0064e83a: movw     r3, #0x5d40
0064e83e: movt     r3, #0x66 ; =00665d40 'af_util_get_lens_sag_compensation'
0064e842: str      r1, [sp, #0xc]
0064e844: movs     r1, #3
0064e846: str      r3, [sp, #4]
0064e848: movw     r3, #0x5de8
0064e84c: movt     r3, #0x66 ; =00665de8 '%s: gravity_vector_z: %f face_up_sag_in_dac: %dface_dwn_sag_in_dac: %d um_per_dac: %f comp: %d'
0064e850: movs     r0, #2
0064e852: str      r3, [sp]
0064e854: movw     r3, #0x7b5
0064e858: bl       #0x543bf4
0064e85c: mov      r0, r4
0064e85e: add      sp, #0x2c
0064e860: vpop     {d8}
0064e864: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0064e868: mov      r0, r4
0064e86a: add      sp, #0x2c
0064e86c: vpop     {d8}
0064e870: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0064e874: movs     r0, r0
0064e876: movs     r0, r0
0064e878: movs     r0, r0
0064e87a: subs     r7, #0xf0
0064e87c: rsb.w    r1, r3, #0x9c00
0064e880: push.w   {r4, r5, r6, r7, fp, lr}
0064e884: add.w    fp, sp, #0x10
0064e888: mov      r4, r0
0064e88a: cmp      r4, #0
0064e88c: beq      #0x64e940
0064e88e: movw     r6, #0x76a8
0064e892: ldrb     r3, [r4, r6]
0064e894: cmp      r3, #0
0064e896: beq      #0x64e940
