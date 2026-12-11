0040a260: push.w   {fp, lr}
0040a264: mov      fp, sp
0040a266: ldr      r2, [pc, #0x20] ; =008390e8 .data:008390e8
0040a268: ldr      r1, [pc, #0x18] ; =00428034 'SMIApp_GetMakernoteData(): data size %d, version %d'
0040a26a: str      r2, [r0]
0040a26c: ldrh     r3, [r2, #2]
0040a26e: strh     r3, [r0, #4]
0040a270: ldrh     r3, [r2]
0040a272: ldrh     r2, [r2, #2]
0040a274: ldr      r0, [pc, #8] ; =004361b4 .rdata:004361b4
0040a276: bl       #0x41f458
0040a27a: movs     r0, #1
0040a27c: pop.w    {fp, pc}
0040a280: str      r4, [r6, #0x18]
0040a282: lsls     r3, r0, #1
0040a284: strh     r4, [r6]
0040a286: lsls     r2, r0, #1
0040a288: str      r0, [sp, #0x3a0]
0040a28a: lsls     r3, r0, #2
0040a28c: push.w   {r2, r3, r4, r5, fp, lr}
0040a290: add.w    fp, sp, #0x10
0040a294: ldr      r0, [pc, #0x6c] ; =00435b30 .rdata:00435b30
0040a296: mov      r4, r1
0040a298: ldr      r1, [pc, #0x64] ; =00428068 'SMIApp_SendBottomEmbeddedData()'
0040a29a: mov      r5, r2
0040a29c: bl       #0x41f458
0040a2a0: ldr      r1, [pc, #0x58] ; =00429344 '-> cam_drv_interpret_frame_stats'
0040a2a2: ldr      r0, [pc, #0x54] ; =00436b64 .rdata:00436b64
0040a2a4: bl       #0x41f458
0040a2a8: ldr      r3, [pc, #0x48] ; =00831ec0 .data:00831ec0
0040a2aa: ldr      r3, [r3]
0040a2ac: cbnz     r3, #0x40a2b2
0040a2ae: movs     r4, #2
0040a2b0: b        #0x40a2bc
0040a2b2: mov      r1, sp
0040a2b4: mov      r0, r4
0040a2b6: bl       #0x40ec80
0040a2ba: mov      r4, r0
0040a2bc: ldr      r1, [pc, #0x30] ; =00429368 '<- cam_drv_interpret_frame_stats(ret_val: %u)'
0040a2be: ldr      r0, [pc, #0x2c] ; =004368e4 .rdata:004368e4
0040a2c0: mov      r2, r4
0040a2c2: bl       #0x41f458
0040a2c6: cbnz     r4, #0x40a2d6
0040a2c8: ldrh.w   r3, [sp]
0040a2cc: movs     r0, #1
0040a2ce: strh     r3, [r5]
0040a2d0: ldr      r3, [sp, #4]
0040a2d2: str      r3, [r5, #4]
0040a2d4: b        #0x40a2e0
0040a2d6: ldr      r1, [pc, #0x10] ; =00428088 'SMIApp_SendBottomEmbeddedData(): cam_drv_interpret_frame_stats() failed.'
0040a2d8: ldr      r0, [pc, #8] ; =004358a4 .rdata:004358a4
0040a2da: bl       #0x41f458
0040a2de: movs     r0, #0
0040a2e0: pop.w    {r2, r3, r4, r5, fp, pc}
0040a2e4: ldr      r4, [r4, r2]
0040a2e6: lsls     r3, r0, #1
0040a2e8: strh     r0, [r1, #4]
0040a2ea: lsls     r2, r0, #1
0040a2ec: ldr      r4, [r4, #0xc]
0040a2ee: lsls     r3, r0, #1
0040a2f0: str      r3, [sp, #0x1a0]
0040a2f2: lsls     r2, r0, #1
0040a2f4: subs     r0, r0, #3
0040a2f6: lsls     r3, r0, #2
0040a2f8: ldr      r4, [r4, #0x34]
0040a2fa: lsls     r3, r0, #1
0040a2fc: str      r3, [sp, #0x110]
0040a2fe: lsls     r2, r0, #1
0040a300: strh     r0, [r5, #2]
0040a302: lsls     r2, r0, #1
0040a304: ldrh     r0, [r6, r4]
0040a306: lsls     r3, r0, #1
0040a308: push.w   {r4, r5, r6, fp, lr}
0040a30c: add.w    fp, sp, #0xc
0040a310: sub      sp, #0x6c
0040a312: ldr      r3, [r1]
0040a314: mov      r5, r0
0040a316: ldr      r0, [pc, #0x98] ; =00436074 .rdata:00436074
0040a318: str      r3, [sp, #8]
0040a31a: ldr      r3, [r1, #4]
0040a31c: str      r3, [sp, #0xc]
0040a31e: ldr      r3, [r1, #8]
0040a320: str      r3, [sp, #0x10]
0040a322: ldr      r3, [r1, #0xc]
0040a324: ldr      r1, [pc, #0x84] ; =004280d4 'SMIApp_ConfigRoiInfo()'
0040a326: str      r3, [sp, #0x14]
0040a328: bl       #0x41f458
0040a32c: ldr      r3, [pc, #0x78] ; =0002b7f8 
0040a32e: ldr      r4, [r5, r3]
0040a330: ldr      r3, [pc, #0x70] ; =0002b77c 
0040a332: ldr      r3, [r5, r3]
0040a334: cmp      r4, r3
0040a336: blo      #0x40a344
0040a338: ldr      r1, [pc, #0x64] ; =004280f0 'SMIApp_ConfigRoiInfo() current sensor mode not set or set wrongly (CurrentSensorMode %d)'
0040a33a: ldr      r0, [pc, #0x60] ; =00435bb0 .rdata:00435bb0
0040a33c: mov      r2, r4
0040a33e: bl       #0x41f458
0040a342: b        #0x40a38a
0040a344: movw     r3, #0x8a4
0040a348: mla      r3, r4, r3, r5
0040a34c: mov      r2, sp
0040a34e: mov      r1, r4
0040a350: ldrh.w   r6, [r3, #0x90c]
0040a354: movs     r3, #0
0040a356: mov      r0, r5
0040a358: bl       #0x40ae9c
0040a35c: cbz      r0, #0x40a38a
0040a35e: add      r0, sp, #0x38
0040a360: movs     r2, #0x30
0040a362: movs     r1, #0
0040a364: bl       #0x401fe0
0040a368: mov      r3, sp
0040a36a: str      r3, [sp, #0x3c]
0040a36c: add      r3, sp, #8
0040a36e: add      r1, sp, #0x18
0040a370: add      r0, sp, #0x38
0040a372: str      r3, [sp, #0x4c]
0040a374: strh.w   r6, [sp, #0x38]
0040a378: bl       #0x40b340
0040a37c: cbnz     r0, #0x40a382
0040a37e: movs     r0, #1
