0040c348: adds     r3, r4, #1
0040c34a: uxth     r4, r3
0040c34c: cmp.w    r4, #0x4b0
0040c350: bhs      #0x40c35e
0040c352: mov      r0, sb
0040c354: bl       #0x40b88c
0040c358: ldr      r3, [r5, #0x10]
0040c35a: cmp      r3, #4
0040c35c: blt      #0x40c348
0040c35e: ldr      r1, [pc, #0x234] ; =00429c84 '  cam_drv_SMIApp_off()  continues after %d ms'
0040c360: ldr      r0, [pc, #0x22c] ; =00437764 .rdata:00437764
0040c362: mov      r2, r4
0040c364: bl       #0x41f458
0040c368: ldr      r3, [r5, #0x10]
0040c36a: movs     r4, #0
0040c36c: cmp      r3, #4
0040c36e: bne      #0x40c3ba
0040c370: ldr      r1, [pc, #0x218] ; =00429cb4 '  cam_drv_SMIApp_off, setting Gyro to normal state'
0040c372: ldr      r0, [pc, #0x214] ; =004391d8 .rdata:004391d8
0040c374: bl       #0x41f458
0040c378: ldr      r3, [pc, #0x208] ; =00460d9c .data:00460d9c
0040c37a: ldr      r3, [r3]
0040c37c: cmp      r3, #3
0040c37e: beq      #0x40c39a
0040c380: movs     r3, #1
0040c382: strb.w   r3, [sp, #8]
0040c386: add      r3, sp, #8
0040c388: str      r3, [sp, #4]
0040c38a: movs     r3, #1
0040c38c: movs     r2, #2
0040c38e: movs     r0, #0x7c
0040c390: mov.w    r1, #0x520
0040c394: str      r4, [sp]
0040c396: bl       #0x40b5f4
0040c39a: bl       #0x416320
0040c39e: ldr      r3, [pc, #0x1e0] ; =0083a5e0 .data:0083a5e0
0040c3a0: ldr.w    r3, [r3, #0xa8]
0040c3a4: cbz      r3, #0x40c3ba
0040c3a6: ldr      r1, [pc, #0x1d4] ; =00429ce8 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_DEINIT block register settings!'
0040c3a8: ldr      r0, [pc, #0x1cc] ; =004395b8 .rdata:004395b8
0040c3aa: bl       #0x41f458
0040c3ae: movs     r0, #0x15
0040c3b0: bl       #0x4138dc
0040c3b4: orr.w    r3, r0, r7
