0055746c: subs     r7, r0, r5
0055746e: vmov.f64 d2, d7
00557472: vmov.f64 d3, d7
00557476: vstr     d8, [r3, #0x38]
0055747a: vstr     d8, [r3, #0x40]
0055747e: movs     r0, #0
00557480: vpop     {d8}
00557484: pop.w    {fp, pc}
00557488: ldrb     r1, [r5, r0]
0055748a: stm      r2!, {r0, r1, r2, r3, r7}
0055748c: cmp      r0, #0xf5
0055748e: subs     r7, #0xf0
00557490: asrs     r3, r7, #0x11
00557492: blxns    r5
00557494: ldrb     r1, [r4, #0xb]
00557496: subs     r7, #0x84
00557498: ldr      r1, [sp, #0x268]
0055749a: ldr      r1, [sp, #0x264]
0055749c: ldr      r1, [sp, #0x264]
0055749e: subs     r7, #0xa9
005574a0: ldr      r1, [sp, #0x268]
005574a2: ldr      r1, [sp, #0x264]
005574a4: ldr      r1, [sp, #0x264]
005574a6: subs     r7, #0x99
005574a8: movs     r0, r0
005574aa: movs     r0, r0
005574ac: movs     r0, r0
005574ae: movs     r0, r0
005574b0: movs     r0, r0
005574b2: movs     r0, r0
005574b4: movs     r0, r0
005574b6: subs     r7, #0xf0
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
