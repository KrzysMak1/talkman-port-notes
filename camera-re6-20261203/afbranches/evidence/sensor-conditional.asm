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
00416410: movs     r2, #0
00416412: str      r2, [r3, #0x18]
00416414: rsb      r3, r5, r5, lsl #3
00416418: add.w    r2, r8, r3, lsl #2
0041641c: ldr.w    r3, [r8, r3, lsl #2]
00416420: movs     r5, #0
00416422: str      r5, [r2, #0x14]
00416424: tst      r3, r1
00416426: beq      #0x416472
00416428: ldr      r1, [r2, #4]
0041642a: tst.w    r1, #1
0041642e: beq      #0x41643a
00416430: ldr      r3, [r2, #8]
00416432: cmp      lr, r3
00416434: blo      #0x41643a
00416436: movs     r3, #1
00416438: str      r3, [r2, #0x14]
0041643a: tst.w    r1, #2
0041643e: beq      #0x416450
00416440: ldr      r3, [r2, #0xc]
00416442: cmp.w    r4, r3, lsl #16
00416446: blo      #0x41644e
00416448: movs     r3, #1
0041644a: str      r3, [r2, #0x14]
0041644c: b        #0x416450
0041644e: str      r5, [r2, #0x14]
00416450: tst.w    r1, #4
00416454: beq      #0x416470
00416456: cmn.w    r6, #0x80
0041645a: beq      #0x416470
0041645c: ldrsb.w  r3, [r2, #0x10]
00416460: ldr      r1, [sp]
00416462: cmp      r6, r3
00416464: blt      #0x41646c
00416466: movs     r3, #1
00416468: str      r3, [r2, #0x14]
0041646a: b        #0x416472
0041646c: str      r5, [r2, #0x14]
0041646e: b        #0x416472
00416470: ldr      r1, [sp]
00416472: adds     r3, r7, #1
00416474: uxth     r5, r3
00416476: mov      r7, r5
00416478: cmp      r5, #6
0041647a: blo      #0x4163fc
0041647c: movs     r3, #0
0041647e: movs     r5, #0
00416480: mov.w    lr, #1
00416484: mov.w    sb, #2
00416488: mov.w    sl, #4
0041648c: rsb      r3, r3, r3, lsl #3
00416490: add.w    r1, r8, r3, lsl #2
00416494: ldr      r3, [r1, #0x14]
00416496: cmp      r3, #1
00416498: bne      #0x4164de
0041649a: adds     r3, r5, #1
0041649c: b        #0x41655e
0041649e: rsb      r3, r3, r3, lsl #3
004164a2: add.w    r0, r8, r3, lsl #2
004164a6: ldr      r4, [r0, #4]
004164a8: ldr      r3, [r1, #4]
004164aa: cmp      r3, r4
004164ac: bne      #0x41655c
004164ae: ldr      r2, [r0, #0x14]
004164b0: cbnz     r2, #0x4164b8
004164b2: movs     r7, #0
004164b4: str      r7, [r0, #0x18]
004164b6: b        #0x4164ba
004164b8: movs     r7, #0
004164ba: ldr      r3, [r1, #4]
004164bc: cmp      r3, r4
004164be: bne      #0x41655c
004164c0: cmp      r2, #1
004164c2: bne      #0x41655c
004164c4: tst.w    r3, sl
004164c8: beq      #0x41653a
004164ca: ldr      r4, [r1, #0x10]
004164cc: ldr      r2, [r0, #0x10]
004164ce: cmp      r4, r2
004164d0: beq      #0x41653a
004164d2: sxtb     r2, r2
004164d4: sxtb     r3, r4
004164d6: cmp      r3, r2
004164d8: bgt      #0x416558
004164da: strd     r7, r7, [r1, #0x14]
004164de: adds     r3, r5, #1
004164e0: uxth     r3, r3
004164e2: mov      r5, r3
004164e4: cmp      r3, #6
004164e6: blo      #0x41648c
004164e8: ldr      r7, [pc, #0x8c] ; =0083a5e0 .data:0083a5e0
004164ea: movs     r4, #0
004164ec: movs     r6, #0
004164ee: rsb      r3, r4, r4, lsl #3
004164f2: add.w    r5, r8, r3, lsl #2
004164f6: ldr      r3, [r5, #0x14]
004164f8: cmp      r3, #1
004164fa: bne      #0x416522
004164fc: ldr      r3, [r5, #0x18]
004164fe: cbnz     r3, #0x416522
00416500: add.w    r3, r7, r4, lsl #3
00416504: ldr.w    r3, [r3, #0xb0]
00416508: cbz      r3, #0x41651e
0041650a: ldr      r1, [pc, #0x68] ; =004308b0 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_CONDITIONAL_CONFIG %d block register settings!'
0041650c: ldr      r0, [pc, #0x60] ; =00438748 .rdata:00438748
0041650e: adds     r2, r4, #1
00416510: bl       #0x41f458
00416514: add.w    r0, r4, #0x16
00416518: bl       #0x4138dc
0041651c: str      r0, [sp, #4]
0041651e: movs     r3, #1
00416520: str      r3, [r5, #0x18]
00416522: adds     r3, r6, #1
00416524: uxth     r4, r3
00416526: mov      r6, r4
00416528: cmp      r4, #6
0041652a: blo      #0x4164ee
0041652c: ldr      r1, [pc, #0x3c] ; =00430908 '<- cam_drv_SMIApp_check_conditional_configs()'
0041652e: ldr      r0, [pc, #0x38] ; =00438888 .rdata:00438888
00416530: bl       #0x41f458
00416534: ldr      r0, [sp, #4]
00416536: pop.w    {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
0041653a: tst.w    r3, sb
0041653e: beq      #0x416548
00416540: ldr      r2, [r1, #0xc]
00416542: ldr      r4, [r0, #0xc]
00416544: cmp      r2, r4
00416546: bne      #0x416556
00416548: tst.w    r3, lr
0041654c: beq      #0x41655c
0041654e: ldr      r3, [r1, #8]
00416550: ldr      r2, [r0, #8]
00416552: cmp      r3, r2
00416554: beq      #0x41655c
00416556: bls      #0x4164da
00416558: strd     r7, r7, [r0, #0x14]
0041655c: adds     r3, r6, #1
0041655e: uxth     r3, r3
00416560: cmp      r3, #6
00416562: mov      r6, r3
00416564: blo      #0x41649e
00416566: b        #0x4164de
00416568: ldrh     r0, [r1, #4]
0041656a: lsls     r3, r0, #1
0041656c: lsrs     r0, r1, #4
0041656e: lsls     r3, r0, #1
00416570: strh     r0, [r1, #0x3a]
00416572: lsls     r3, r0, #1
00416574: lsrs     r0, r6, #2
00416576: lsls     r3, r0, #1
00416578: adr      r5, #0x380
0041657a: lsls     r3, r0, #2
0041657c: add      r0, sp, #0x40
0041657e: lsls     r3, r0, #2
00416580: subs     r4, r2, #3
00416582: lsls     r3, r0, #2
00416584: lsrs     r0, r0, #2
00416586: lsls     r3, r0, #1
