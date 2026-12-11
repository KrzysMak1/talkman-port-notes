004128cc: push.w   {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004128d0: add.w    fp, sp, #0x28
004128d4: mov      r6, r0
004128d6: mov      sb, r2
004128d8: mov      r8, r1
004128da: cbnz     r6, #0x4128e8
004128dc: ldr.w    r1, [pc, #0x59c] ; =0042d948 '-> cam_drv_SMIApp_calculate_frame_rate_parameters called with p_mode as NULL pointer '
004128e0: ldr.w    r0, [pc, #0x594] ; =004388d8 .rdata:004388d8
004128e4: bl       #0x41f458
004128e8: ldr.w    r1, [pc, #0x588] ; =0042d9a0 '-> cam_drv_SMIApp_calculate_frame_rate_parameters'
004128ec: ldr.w    r0, [pc, #0x580] ; =004391e8 .rdata:004391e8
004128f0: bl       #0x41f458
004128f4: ldrh.w   r3, [r6, #0x7c]
004128f8: ldr      r2, [r6, #0x6c]
004128fa: ldr.w    r1, [pc, #0x570] ; =0042d9d8 '  VT pixel freq khz: %d, OP pixel freq khz: %d, VT line length: %d)'
004128fe: ldr.w    r0, [pc, #0x568] ; =004373b4 .rdata:004373b4
00412902: str      r3, [sp]
00412904: ldr      r3, [r6, #0x70]
00412906: bl       #0x41f458
0041290a: ldr.w    r1, [pc, #0x558] ; =0042da1c '  max_pixel_rate_mpixelps: %d '
0041290e: ldr.w    r0, [pc, #0x550] ; =004399f8 .rdata:004399f8
00412912: mov      r2, r8
00412914: bl       #0x41f458
00412918: ldrh     r3, [r6, #2]
0041291a: ldrh     r2, [r6]
0041291c: ldr.w    r1, [pc, #0x53c] ; =0042da3c '  p_mode->woi_res %d x %d'
00412920: ldr.w    r0, [pc, #0x534] ; =00438b88 .rdata:00438b88
00412924: bl       #0x41f458
00412928: ldrb.w   r2, [r6, #0x98]
0041292c: ldr.w    r1, [pc, #0x524] ; =0042da58 '  p_mode->sensor.binning_factor 0x%x'
00412930: ldr.w    r0, [pc, #0x51c] ; =00437054 .rdata:00437054
00412934: bl       #0x41f458
00412938: ldrb.w   r2, [r6, #0x99]
0041293c: ldr.w    r1, [pc, #0x50c] ; =0042da80 '  p_mode->sensor.sub_sampling_factor 0x%x'
00412940: ldr.w    r0, [pc, #0x504] ; =00438438 .rdata:00438438
00412944: bl       #0x41f458
00412948: ldrh.w   r2, [r6, #0x96]
0041294c: ldr.w    r1, [pc, #0x4f4] ; =0042daac '  p_mode->sensor.p_mode->sensor.scale_factor_x16 %d'
00412950: ldr.w    r0, [pc, #0x4ec] ; =00438f78 .rdata:00438f78
00412954: bl       #0x41f458
00412958: ldrh.w   r2, [r6, #0x92]
0041295c: ldr.w    r1, [pc, #0x4dc] ; =0042dae0 '  Wanted frame rate x100: %d fps'
00412960: ldr.w    r0, [pc, #0x4d4] ; =00437de8 .rdata:00437de8
00412964: bl       #0x41f458
00412968: ldr.w    r7, [pc, #0x4c8] ; =0083b3ac .data:0083b3ac
0041296c: ldr.w    sl, [pc, #0x458] ; =10624dd3 
00412970: cmp.w    r8, #0
00412974: beq      #0x412a20
00412976: ldr      r2, [r6, #0x70]
00412978: umull    r3, r1, r2, sl
0041297c: lsrs     r3, r1, #6
0041297e: cmp      r3, r8
00412980: bls      #0x412a20
00412982: ldrb.w   r3, [r6, #0x99]
00412986: lsrs     r2, r3, #4
00412988: ldrb.w   r3, [r6, #0x98]
0041298c: lsrs     r3, r3, #4
0041298e: mul      r0, r2, r3
00412992: ldrh.w   r2, [r6, #0x96]
00412996: ldrh     r3, [r6]
00412998: mul      r0, r0, r2
0041299c: lsls     r1, r3, #4
0041299e: cbnz     r0, #0x4129a2
