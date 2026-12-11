005574b8: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
005574bc: add.w    fp, sp, #0x1c
005574c0: vpush    {d8, d9, d10}
005574c4: sub      sp, #0x1c
005574c6: ldr.w    r5, [r0, #0x560]
005574ca: movs     r7, #0
005574cc: mov      r8, r1
005574ce: mov      r6, r0
005574d0: cbz      r5, #0x5574d8
005574d2: ldr.w    r3, [r0, #0x564]
005574d6: cbnz     r3, #0x5574da
005574d8: movs     r7, #0xe
005574da: ldr.w    r3, [r6, #0x568]
005574de: ldr.w    r4, [r6, #0x564]
005574e2: ldr.w    r2, [r6, #0x56c]
005574e6: subs     r3, r3, r5
005574e8: vldr     d10, [pc, #0x3c]
005574ec: vmov     s0, r3
005574f0: vldr     d9, [pc, #0x2c]
005574f4: subs     r3, r2, r4
005574f6: vmov     s2, r5
005574fa: vcvt.f64.s32 d0, s0
005574fe: vmov     s4, r3
00557502: vmul.f64 d5, d0, d10
00557506: vcvt.f64.u32 d4, s2
0055750a: ldr      r1, [pc, #0x10] ; =005a12f4 'EIS original: marginX * 10 = %d'
0055750c: vldr     d0, [pc, #4]
00557510: b        #0x557530
00557512: trap     
00557514: movs     r0, r0
00557516: movs     r0, r0
00557518: movs     r0, r0
0055751a: lsls     r6, r3
0055751c: asrs     r4, r6, #0xb
0055751e: lsls     r2, r3, #1
00557520: movs     r0, r0
00557522: movs     r0, r0
00557524: movs     r0, r0
00557526: ands     r4, r4
00557528: movs     r0, r0
0055752a: movs     r0, r0
0055752c: movs     r0, r0
0055752e: subs     r7, #0xe0
00557530: vmul.f64 d1, d5, d9
00557534: vcvt.f64.s32 d3, s4
00557538: ldr      r0, [pc, #0x3b8] ; =005f3da0 .rdata:005f3da0
0055753a: vcvt.s32.f64 s4, d1
0055753e: strd     r5, r4, [r6, #0x1b8]
00557542: vdiv.f64 d1, d0, d4
00557546: vstr     d5, [r6, #0x1a8]
0055754a: vmul.f64 d0, d3, d10
0055754e: vmov     r2, s4
00557552: vstr     d1, [r6, #0x1c8]
00557556: vstr     d0, [r6, #0x1b0]
0055755a: bl       #0x426700
0055755e: vldr     d0, [r6, #0x1b0]
00557562: ldr      r1, [pc, #0x38c] ; =005a1290 'EIS original: marginY * 10 = %d'
00557564: ldr      r0, [pc, #0x384] ; =005f3c30 .rdata:005f3c30
00557566: vmul.f64 d0, d0, d9
0055756a: vcvt.s32.f64 s0, d0
0055756e: vmov     r2, s0
00557572: bl       #0x426700
00557576: cmp      r7, #0
00557578: bne.w    #0x55786a
0055757c: ldrd     r3, r2, [r6, #0x1b8]
00557580: vldr     d2, [r6, #0x1a8]
00557584: vldr     d3, [r6, #0x1b0]
00557588: vmov     s0, r3
0055758c: vmov     s1, r2
00557590: vcvt.f64.u32 d1, s0
00557594: vcvt.f64.u32 d0, s1
00557598: vdiv.f64 d1, d2, d1
0055759c: vdiv.f64 d0, d3, d0
005575a0: vcmpe.f64 d1, d0
005575a4: vmrs     apsr_nzcv, fpscr
005575a8: blo      #0x5575ae
005575aa: vmov.f64 d1, d0
005575ae: add.w    r4, r6, #0x550
005575b2: vldr     d8, [pc, #0x330]
005575b6: vldr     d0, [r4]
005575ba: ldr      r1, [pc, #0x324] ; =005a12b0 'EIS: PhysicalMargin * 100 = %d'
005575bc: ldr      r0, [pc, #0x31c] ; =005f3cd0 .rdata:005f3cd0
005575be: vadd.f64 d0, d0, d1
005575c2: vdiv.f64 d0, d0, d1
005575c6: vstr     d0, [r6, #0x1c0]
005575ca: vmul.f64 d0, d1, d8
005575ce: vcvt.s32.f64 s0, d0
005575d2: vmov     r2, s0
005575d6: bl       #0x426700
005575da: vldr     d0, [r4]
005575de: ldr      r1, [pc, #0x2f8] ; =005a1364 'EIS: Virtual Margin * 100 = %d'
005575e0: ldr      r0, [pc, #0x2f0] ; =005f3c20 .rdata:005f3c20
005575e2: vmul.f64 d0, d0, d8
005575e6: vcvt.s32.f64 s0, d0
005575ea: vmov     r2, s0
005575ee: bl       #0x426700
005575f2: vldr     d0, [r6, #0x1c0]
005575f6: ldr      r1, [pc, #0x2d8] ; =005a1384 'EIS: Margin Scale * 10 = %d'
005575f8: ldr      r0, [pc, #0x2d0] ; =005f3db0 .rdata:005f3db0
005575fa: vmul.f64 d0, d0, d9
005575fe: vcvt.s32.f64 s0, d0
00557602: vmov     r2, s0
00557606: bl       #0x426700
0055760a: vldr     d0, [r6, #0x1a8]
0055760e: vldr     d2, [r6, #0x1c0]
00557612: ldr      r1, [pc, #0x2b4] ; =005a1314 'After scaling EIS: marginX * 10 = %d'
00557614: ldr      r0, [pc, #0x2ac] ; =005f3d90 .rdata:005f3d90
00557616: vmul.f64 d0, d0, d10
0055761a: vmul.f64 d1, d0, d2
0055761e: vldr     d0, [r6, #0x1b0]
00557622: vstr     d1, [r6, #0x1a8]
00557626: vmul.f64 d0, d0, d10
0055762a: vmul.f64 d0, d0, d2
0055762e: vstr     d0, [r6, #0x1b0]
00557632: vmul.f64 d0, d1, d9
00557636: vcvt.s32.f64 s0, d0
0055763a: vmov     r2, s0
0055763e: bl       #0x426700
00557642: vldr     d0, [r6, #0x1b0]
00557646: ldr      r1, [pc, #0x278] ; =005a133c 'After scaling EIS: marginY * 10 = %d'
00557648: ldr      r0, [pc, #0x270] ; =005f3cf0 .rdata:005f3cf0
0055764a: vmul.f64 d0, d0, d9
0055764e: vcvt.s32.f64 s0, d0
00557652: vmov     r2, s0
00557656: bl       #0x426700
0055765a: add.w    sb, r6, #0x248
0055765e: mov      r0, sb
00557660: mov.w    r2, #0x168
00557664: movs     r1, #0
00557666: str.w    r8, [r6, #0x10]
0055766a: bl       #0x401040
0055766e: ldr      r4, [r6, #4]
00557670: movs     r3, #0
00557672: str.w    r3, [r6, #0x558]
00557676: mov      r0, r4
00557678: ldr      r4, [r4]
0055767a: add.w    r5, r6, #0x518
0055767e: add.w    sl, r6, #0x540
00557682: ldr.w    r4, [r4, #0x220]
00557686: add.w    r3, r6, #0x538
0055768a: mov      r2, r5
0055768c: mov      r1, r8
0055768e: str.w    sl, [sp]
00557692: blx      r4
00557694: ldr.w    r3, [r6, #0x520]
00557698: vldr     s0, [r5, #0x28]
0055769c: vldr     s16, [pc, #0x218]
005576a0: str      r3, [sp, #0x10]
005576a2: ldr.w    r3, [r6, #0x524]
005576a6: mov      r7, r0
005576a8: vmul.f32 s0, s0, s16
005576ac: str      r3, [sp, #0x14]
005576ae: ldr.w    r3, [r6, #0x518]
005576b2: str      r3, [sp, #8]
005576b4: ldr.w    r3, [r6, #0x51c]
005576b8: str      r3, [sp, #0xc]
005576ba: bl       #0x401bd0
005576be: str      r0, [sp]
005576c0: ldr      r0, [pc, #0x1f0] ; =005f3d10 .rdata:005f3d10
005576c2: str      r1, [sp, #4]
005576c4: ldr      r1, [pc, #0x1e8] ; =005a1400 .text:005a1400
005576c6: mov      r2, r8
005576c8: bl       #0x426700
005576cc: cbnz     r7, #0x5576fa
005576ce: add.w    r3, r6, #0x558
005576d2: str      r3, [sp, #8]
005576d4: ldr.w    r3, [r6, #0x520]
005576d8: ldr      r1, [r6, #4]
005576da: ldr.w    r2, [r6, #0x518]
005576de: str      r3, [sp]
005576e0: ldr.w    r3, [r6, #0x524]
005576e4: mov      r0, r1
005576e6: ldr      r1, [r1]
005576e8: str      r3, [sp, #4]
005576ea: ldr.w    r3, [r6, #0x51c]
005576ee: ldr.w    r1, [r1, #0x654]
005576f2: str.w    sb, [sp, #0xc]
005576f6: blx      r1
005576f8: mov      r7, r0
005576fa: ldr.w    r3, [r6, #0x558]
005576fe: ldr      r1, [pc, #0x1ac] ; =005a146c 'EIS: frame_id = %d, number of gyro samples for RS = %d'
00557700: ldr      r0, [pc, #0x1a4] ; =005f3c80 .rdata:005f3c80
00557702: mov      r2, r8
00557704: bl       #0x426700
00557708: ldr.w    r3, [r6, #0x558]
0055770c: cbnz     r3, #0x557714
0055770e: ldr      r1, [pc, #0x194] ; =005a13a0 'EIS: No gyro samples for Rolling Shutter'
00557710: ldr      r0, [pc, #0x18c] ; =005f3b80 .rdata:005f3b80
00557712: b        #0x557814
00557714: movs     r5, #0
00557716: cmp      r3, #0
00557718: ble      #0x557762
0055771a: mov      sb, r5
0055771c: add.w    r4, sb, r6
00557720: ldr.w    r3, [r4, #0x258]
00557724: ldr.w    r2, [r4, #0x248]
00557728: ldr      r1, [pc, #0x170] ; =005a13cc 'EIS: RS: X: %d, Y: %d, Z: %d, timeStamp: %I64u'
0055772a: str      r3, [sp, #8]
0055772c: ldr.w    r3, [r4, #0x25c]
00557730: ldr      r0, [pc, #0x164] ; =005f3bd0 .rdata:005f3bd0
00557732: str      r3, [sp, #0xc]
00557734: ldr.w    r3, [r4, #0x250]
00557738: str      r3, [sp]
0055773a: ldr.w    r3, [r4, #0x24c]
0055773e: bl       #0x426700
00557742: ldrd     r1, r3, [r4, #0x258]
00557746: orrs     r3, r1
00557748: bne      #0x557754
0055774a: ldr.w    r3, [r6, #0x558]
0055774e: subs     r3, r3, #1
00557750: str.w    r3, [r6, #0x558]
00557754: ldr.w    r3, [r6, #0x558]
00557758: adds     r5, r5, #1
0055775a: add.w    sb, sb, #0x18
0055775e: cmp      r5, r3
00557760: blt      #0x55771c
00557762: cmp      r7, #0
00557764: bne.w    #0x55786a
00557768: add.w    sb, r6, #0x3b0
0055776c: mov      r0, sb
0055776e: mov.w    r2, #0x168
00557772: movs     r1, #0
00557774: bl       #0x401040
00557778: ldr      r4, [r6, #4]
0055777a: movs     r3, #0
0055777c: str.w    r3, [r6, #0x55c]
00557780: mov      r0, r4
00557782: ldr      r4, [r4]
00557784: add.w    r5, r6, #0x528
00557788: add.w    r3, r6, #0x538
0055778c: ldr.w    r4, [r4, #0x224]
00557790: mov      r2, r5
00557792: mov      r1, r8
00557794: str.w    sl, [sp]
00557798: blx      r4
0055779a: ldr.w    r3, [r6, #0x530]
0055779e: vldr     s0, [r5, #0x18]
005577a2: mov      r7, r0
005577a4: str      r3, [sp, #0x10]
005577a6: ldr.w    r3, [r6, #0x534]
005577aa: vmul.f32 s0, s0, s16
005577ae: str      r3, [sp, #0x14]
005577b0: ldr.w    r3, [r6, #0x528]
005577b4: str      r3, [sp, #8]
005577b6: ldr.w    r3, [r6, #0x52c]
005577ba: str      r3, [sp, #0xc]
005577bc: bl       #0x401bd0
005577c0: str      r0, [sp]
005577c2: ldr      r0, [pc, #0xd0] ; =005f3d60 .rdata:005f3d60
005577c4: str      r1, [sp, #4]
005577c6: ldr      r1, [pc, #0xc8] ; =005a1500 .text:005a1500
005577c8: mov      r2, r8
005577ca: bl       #0x426700
005577ce: cbnz     r7, #0x5577fc
005577d0: addw     r3, r6, #0x55c
005577d4: str      r3, [sp, #8]
005577d6: ldr.w    r3, [r6, #0x530]
005577da: ldr      r1, [r6, #4]
005577dc: ldr.w    r2, [r6, #0x528]
005577e0: str      r3, [sp]
005577e2: ldr.w    r3, [r6, #0x534]
005577e6: mov      r0, r1
005577e8: ldr      r1, [r1]
005577ea: str      r3, [sp, #4]
005577ec: ldr.w    r3, [r6, #0x52c]
005577f0: ldr.w    r1, [r1, #0x654]
005577f4: str.w    sb, [sp, #0xc]
005577f8: blx      r1
005577fa: mov      r7, r0
005577fc: ldr.w    r3, [r6, #0x55c]
00557800: ldr      r1, [pc, #0x88] ; =005a156c 'EIS: frame_id = %d, number of gyro samples for 3DR = %d'
00557802: ldr      r0, [pc, #0x84] ; =005f3ca0 .rdata:005f3ca0
00557804: mov      r2, r8
00557806: bl       #0x426700
0055780a: ldr.w    r3, [r6, #0x55c]
0055780e: cbnz     r3, #0x55781c
00557810: ldr      r1, [pc, #0x70] ; =005a14a4 'EIS: No gyro samples for 3D Correction'
00557812: ldr      r0, [pc, #0x6c] ; =005f3d50 .rdata:005f3d50
00557814: bl       #0x426700
00557818: movs     r7, #0x1d
0055781a: b        #0x55786a
0055781c: movs     r5, #0
0055781e: cmp      r3, #0
00557820: ble      #0x55786a
00557822: mov      r8, r5
00557824: add.w    r4, r8, r6
00557828: ldr.w    r3, [r4, #0x3c0]
0055782c: ldr.w    r2, [r4, #0x3b0]
00557830: ldr      r1, [pc, #0x48] ; =005a14cc 'EIS: 3DR: X: %d, Y: %d, Z: %d, timeStamp: %I64u'
00557832: str      r3, [sp, #8]
00557834: ldr.w    r3, [r4, #0x3c4]
00557838: ldr      r0, [pc, #0x3c] ; =005f3bb0 .rdata:005f3bb0
0055783a: str      r3, [sp, #0xc]
0055783c: ldr.w    r3, [r4, #0x3b8]
00557840: str      r3, [sp]
00557842: ldr.w    r3, [r4, #0x3b4]
