00654714: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00654718: add.w    fp, sp, #0x1c
0065471c: vpush    {d8}
00654720: sub      sp, #0x2c
00654722: movw     r3, #0x1574
00654726: ldr.w    r8, [r0, r3]
0065472a: ldr.w    r3, [r1, #0x4b4]
0065472e: mov      r4, r0
00654730: mov      r5, r1
00654732: str      r3, [sp, #0x20]
00654734: ldrb     r3, [r4, #0x1b]
00654736: ldr.w    sl, [r8, #0x30]
0065473a: ldr      r7, [r5]
0065473c: ldr.w    sb, [r1, #0x108]
00654740: movs     r6, #0
00654742: cbnz     r3, #0x65474c
00654744: add.w    r3, r1, r7, lsl #2
00654748: ldr      r0, [r3, #0x38]
0065474a: b        #0x654754
0065474c: mov      r1, r5
0065474e: mov      r0, r4
00654750: bl       #0x55a964
00654754: vmov     s0, sb
00654758: add.w    r3, r4, r7, lsl #2
0065475c: ldrb.w   sb, [r5, #4]
00654760: movw     r1, #0x8690
00654764: movt     r1, #0x66 ; =00668690 'af_single_is_peak_in_decrease'
00654768: vcvt.f32.u32 s1, s0
0065476c: vmov     s0, r0
00654770: ldr.w    r0, [r3, #0x13c]
00654774: movw     r3, #0x28bc
00654778: movt     r3, #0x60 ; =006028bc .data:006028bc
0065477c: str      r0, [sp, #0x24]
0065477e: ldr      r3, [r3]
00654780: vcvt.f32.u32 s0, s0
00654784: tst.w    r3, #0x800
00654788: vdiv.f32 s17, s1, s0
0065478c: beq      #0x6547c4
0065478e: ldr      r3, [r4, #0x6c]
00654790: vcvt.f64.f32 d0, s17
00654794: str      r1, [sp, #4]
00654796: str      r3, [sp, #0x1c]
00654798: vmov     r3, r2, d0
0065479c: str      r0, [sp, #0x18]
0065479e: movs     r1, #3
006547a0: str      r3, [sp, #0x10]
006547a2: movw     r3, #0x8614
006547a6: movt     r3, #0x66 ; =00668614 '%s:PeakDown %d: fRatio %f, curHistogram %d, NoiseCnt %d'
006547aa: str      r2, [sp, #0x14]
006547ac: movw     r2, #0x6cd0
006547b0: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
006547b4: str      r3, [sp]
006547b6: movw     r3, #0xa43
006547ba: movs     r0, #2
006547bc: str.w    sb, [sp, #8]
006547c0: bl       #0x543bf4
006547c4: add.w    r3, sl, #0x448
006547c8: mov      r0, r4
006547ca: vldr     s0, [r3]
006547ce: bl       #0x651dd4
006547d2: mov      r7, r0
006547d4: cmp.w    sb, #3
006547d8: bhs      #0x6547e6
006547da: movs     r0, #0
006547dc: add      sp, #0x2c
006547de: vpop     {d8}
006547e2: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006547e6: ldr      r3, [r4]
006547e8: cmp      r3, #1
006547ea: bne      #0x6547fa
006547ec: ldr.w    r3, [r8, #0x10]
006547f0: ldr      r3, [r3]
006547f2: cmp      r3, #2
006547f4: beq      #0x6547fa
006547f6: movs     r3, #6
006547f8: b        #0x6547fc
006547fa: movs     r3, #4
006547fc: movw     r8, #0x28bc
00654800: movt     r8, #0x60 ; =006028bc .data:006028bc
00654804: cmp      sb, r3
00654806: mov.w    sl, #0x800
0065480a: bls      #0x654840
0065480c: ldr.w    r3, [r8]
00654810: tst.w    r3, sl
00654814: beq      #0x65483e
00654816: movw     r3, #0x8690
0065481a: movt     r3, #0x66 ; =00668690 'af_single_is_peak_in_decrease'
0065481e: movw     r2, #0x6cd0
00654822: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00654826: movs     r1, #3
00654828: str      r3, [sp, #4]
0065482a: movw     r3, #0x864c
0065482e: movt     r3, #0x66 ; =0066864c '%s: Peakdown multiple frames, report Decrease'
00654832: movs     r0, #2
00654834: str      r3, [sp]
00654836: movw     r3, #0xa5e
0065483a: bl       #0x543bf4
0065483e: movs     r6, #1
00654840: ldr      r3, [r4]
00654842: cmp      r3, #1
00654844: bne      #0x65484c
00654846: vldr     s3, [pc, #0x164]
0065484a: b        #0x654850
0065484c: vldr     s3, [pc, #0x158]
00654850: vmov     s0, sb
00654854: vldr     s1, [pc, #0x14c]
00654858: vldr     s2, [pc, #0x144]
0065485c: ldr.w    r3, [r8]
00654860: vcvt.f32.s32 s0, s0
00654864: tst.w    r3, sl
00654868: vsub.f32 s0, s0, s1
0065486c: vmul.f32 s0, s0, s3
00654870: vdiv.f32 s16, s0, s2
00654874: beq      #0x6548ae
00654876: vcvt.f64.f32 d0, s16
0065487a: movs     r1, #3
0065487c: vmov     r3, r2, d0
00654880: movs     r0, #2
00654882: str.w    sb, [sp, #8]
00654886: str      r3, [sp, #0x10]
00654888: movw     r3, #0x8690
0065488c: movt     r3, #0x66 ; =00668690 'af_single_is_peak_in_decrease'
00654890: str      r2, [sp, #0x14]
00654892: movw     r2, #0x6cd0
00654896: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
0065489a: str      r3, [sp, #4]
0065489c: movw     r3, #0x8708
006548a0: movt     r3, #0x66 ; =00668708 '%s:PeakDown %d: fRatio_offset_by_peakdown %f'
006548a4: str      r3, [sp]
006548a6: movw     r3, #0xa66
006548aa: bl       #0x543bf4
006548ae: ldrb.w   r3, [r5, #0x4b3]
006548b2: cbnz     r3, #0x654926
006548b4: cmp      r7, #7
006548b6: bne      #0x6548bc
006548b8: vldr     s16, [pc, #0xe0]
006548bc: ldr      r3, [sp, #0x20]
006548be: add.w    r3, r3, r7, lsl #2
006548c2: vldr     s0, [r3, #0x58]
006548c6: ldr.w    r3, [r8]
006548ca: vsub.f32 s16, s0, s16
006548ce: tst.w    r3, sl
006548d2: beq      #0x654914
006548d4: vcvt.f64.f32 d0, s17
006548d8: movs     r1, #3
006548da: vmov     r3, r2, d0
006548de: vcvt.f64.f32 d0, s16
006548e2: movs     r0, #2
006548e4: str      r3, [sp, #0x10]
006548e6: str      r2, [sp, #0x14]
006548e8: vmov     r3, r2, d0
006548ec: str      r3, [sp, #8]
006548ee: movw     r3, #0x8690
006548f2: movt     r3, #0x66 ; =00668690 'af_single_is_peak_in_decrease'
006548f6: str      r2, [sp, #0xc]
006548f8: movw     r2, #0x6cd0
006548fc: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00654900: str      r3, [sp, #4]
00654902: movw     r3, #0x8738
00654906: movt     r3, #0x66 ; =00668738 '%s:fRatio_th %f: fRatio %f'
0065490a: str      r3, [sp]
0065490c: movw     r3, #0xa78
00654910: bl       #0x543bf4
00654914: vcmpe.f32 s17, s16
00654918: vmrs     apsr_nzcv, fpscr
0065491c: blo      #0x654946
0065491e: ldrb     r3, [r4, #0x14]
00654920: cmp      r3, #1
00654922: bne      #0x654948
00654924: b        #0x654946
00654926: ldr      r3, [r4, #0x6c]
00654928: cmp      r3, #2
0065492a: bgt      #0x654948
0065492c: ldr      r3, [sp, #0x20]
0065492e: add.w    r3, r3, r7, lsl #2
00654932: vldr     s0, [r3, #0x78]
00654936: vcmpe.f32 s17, s0
0065493a: vmrs     apsr_nzcv, fpscr
0065493e: bhs      #0x654948
00654940: movs     r3, #0
00654942: strb.w   r3, [r5, #0x4b3]
00654946: movs     r6, #1
00654948: ldr.w    r3, [r8]
0065494c: tst.w    r3, sl
00654950: beq      #0x654990
00654952: ldr      r3, [sp, #0x24]
00654954: vcvt.f64.f32 d0, s17
00654958: movw     r2, #0x6cd0
0065495c: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00654960: str      r3, [sp, #0x18]
00654962: vmov     r3, r1, d0
00654966: str.w    sb, [sp, #0xc]
0065496a: str      r7, [sp, #8]
0065496c: str      r3, [sp, #0x10]
0065496e: movw     r3, #0x8690
00654972: movt     r3, #0x66 ; =00668690 'af_single_is_peak_in_decrease'
00654976: str      r1, [sp, #0x14]
00654978: movs     r1, #3
0065497a: str      r3, [sp, #4]
0065497c: movw     r3, #0x86b0
00654980: movt     r3, #0x66 ; =006686b0 '%s:BV %d, PeakDown %d: fRatio %f, curHistogram %d!!!'
00654984: movs     r0, #2
00654986: str      r3, [sp]
00654988: movw     r3, #0xa85
0065498c: bl       #0x543bf4
00654990: mov      r0, r6
00654992: add      sp, #0x2c
00654994: vpop     {d8}
00654998: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
