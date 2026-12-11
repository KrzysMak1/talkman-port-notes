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
