00416300: lsls     r0, r4, #0x1a
00416302: lsls     r3, r0, #1
00416304: ldrh     r0, [r5, #0x1c]
00416306: lsls     r3, r0, #1
00416308: lsls     r4, r4, #0x19
0041630a: lsls     r3, r0, #1
0041630c: strh     r0, [r5, #6]
0041630e: lsls     r3, r0, #1
00416310: subs     r0, r1, #3
00416312: lsls     r3, r0, #2
00416314: cbz      r0, #0x416378
00416316: lsls     r3, r0, #2
00416318: vmla.i16 q0, q6, d3[2]
0041631c: lsls     r0, r3, #0x18
0041631e: lsls     r3, r0, #1
00416320: push.w   {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
00416324: add.w    fp, sp, #0x20
00416328: ldr      r1, [pc, #0x88] ; =004307e0 '-> cam_drv_SMIApp_OIS_poll_till_ready()'
0041632a: ldr      r0, [pc, #0x84] ; =00439988 .rdata:00439988
0041632c: movs     r3, #0
0041632e: movs     r5, #0
00416330: movs     r4, #0x64
00416332: strb.w   r3, [sp, #8]
00416336: bl       #0x41f458
0041633a: add      r6, sp, #8
0041633c: movs     r7, #0
0041633e: ldrb.w   r3, [sp, #8]
00416342: cbnz     r3, #0x41637c
00416344: add.w    r3, r4, #0xff
00416348: uxtb     r4, r3
0041634a: cbz      r4, #0x41637e
0041634c: mov.w    r0, #0x3e8
00416350: bl       #0x40b88c
00416354: movs     r3, #1
00416356: movs     r2, #2
00416358: movw     r1, #0x524
0041635c: movs     r0, #0x7c
0041635e: str      r6, [sp, #4]
00416360: str      r7, [sp]
00416362: bl       #0x40b594
00416366: ldrb.w   r3, [sp, #8]
0041636a: ldr      r1, [pc, #0x40] ; =00430808 'OIS read8 0x%x -> 0x%x'
0041636c: mov      r5, r0
0041636e: ldr      r0, [pc, #0x38] ; =00439ec8 .rdata:00439ec8
00416370: movw     r2, #0x524
00416374: bl       #0x41f458
00416378: cmp      r5, #0
0041637a: beq      #0x41633e
0041637c: cbnz     r4, #0x416386
0041637e: ldr      r1, [pc, #0x24] ; =00430820 'cam_drv_SMIApp_OIS_poll_till_ready() failed'
00416380: ldr      r0, [pc, #0x1c] ; =00439508 .rdata:00439508
00416382: bl       #0x41f458
00416386: ldr      r1, [pc, #0x14] ; =0043084c '<- cam_drv_SMIApp_OIS_poll_till_ready (ret_val: %u)'
00416388: ldr      r0, [pc, #0xc] ; =00438d28 .rdata:00438d28
0041638a: mov      r2, r5
0041638c: bl       #0x41f458
00416390: mov      r0, r5
00416392: add      sp, #0x10
00416394: pop.w    {r4, r5, r6, r7, fp, pc}
00416398: ldrh     r0, [r5, #0x28]
0041639a: lsls     r3, r0, #1
0041639c: lsrs     r4, r1, #1
0041639e: lsls     r3, r0, #1
004163a0: str      r5, [sp, #0x20]
004163a2: lsls     r3, r0, #1
004163a4: lsrs     r0, r4, #0x20
004163a6: lsls     r3, r0, #1
004163a8: ldr      r6, [sp, #0x320]
004163aa: lsls     r3, r0, #1
004163ac: lsrs     r0, r1, #0x20
004163ae: lsls     r3, r0, #1
004163b0: ldr      r1, [sp, #0x220]
004163b2: lsls     r3, r0, #1
004163b4: lsls     r0, r4, #0x1f
004163b6: lsls     r3, r0, #1
004163b8: push.w   {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004163bc: add.w    fp, sp, #0x28
004163c0: mov      sb, r0
004163c2: movs     r0, #0
004163c4: str      r0, [sp, #4]
004163c6: ldr      r0, [pc, #0x1c0] ; =004398a8 .rdata:004398a8
004163c8: mov      r6, r1
004163ca: ldr      r1, [pc, #0x1b8] ; =00430880 '-> cam_drv_SMIApp_check_conditional_configs()'
004163cc: mov      sl, r2
004163ce: bl       #0x41f458
004163d2: movs     r3, #1
004163d4: lsl.w    r1, r3, sb
004163d8: ldr      r3, [pc, #0x1a4] ; =00831ed4 .data:00831ed4
004163da: movs     r5, #0
004163dc: movs     r7, #0
004163de: ldr.w    r0, [r3, #0x98]
004163e2: ldr.w    lr, [r3, #0x6c]
004163e6: ldrh.w   r4, [r3, #0xa4]
004163ea: ldrh     r3, [r3]
004163ec: ldr.w    r8, [pc, #0x18c] ; =0083a810 .data:0083a810
004163f0: movs     r2, #0x64
004163f2: mul      r3, r3, r4
004163f6: str      r1, [sp]
004163f8: mul      r4, r3, r2
004163fc: ldr      r3, [r0, #0x5c]
004163fe: cmp      sb, r3
00416400: bne      #0x416408
00416402: cmp.w    sl, #1
00416406: bne      #0x416414
00416408: rsb      r3, r5, r5, lsl #3
0041640c: add.w    r3, r8, r3, lsl #2
