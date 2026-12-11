00417028: push.w   {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0041702c: add.w    fp, sp, #0x20
00417030: mov      r7, r1
00417032: ldr      r1, [pc, #0x18c] ; =004311c4 '-> cam_drv_0AEACA_config_af_roi'
00417034: mov      r5, r0
00417036: ldr      r0, [pc, #0x184] ; =00438be8 .rdata:00438be8
00417038: movs     r3, #0
0041703a: str      r3, [sp]
0041703c: bl       #0x41f458
00417040: ldr      r3, [r5, #4]
00417042: cbnz     r3, #0x4170c4
00417044: ldrh     r2, [r5, #8]
00417046: cmp      r2, #0x10
00417048: bne      #0x417056
0041704a: ldrh     r3, [r5, #0xa]
0041704c: cmp      r3, #0xc
0041704e: bne      #0x417056
00417050: mov      r0, sp
00417052: movs     r2, #0
00417054: b        #0x417064
00417056: cmp      r2, #8
00417058: bne      #0x4170b6
0041705a: ldrh     r3, [r5, #0xa]
0041705c: cmp      r3, #6
0041705e: bne      #0x4170b6
00417060: mov      r0, sp
00417062: movs     r2, #1
00417064: movw     r1, #0x31b0
00417068: bl       #0x40f0cc
0041706c: ldr      r3, [r5, #0xc]
0041706e: mov      r0, sp
00417070: movw     r1, #0x3150
00417074: ldrh     r2, [r3]
00417076: bl       #0x40f138
0041707a: ldr      r3, [r5, #0xc]
0041707c: mov      r0, sp
0041707e: movw     r1, #0x3152
00417082: ldrh     r2, [r3, #2]
00417084: bl       #0x40f138
00417088: ldr      r3, [r5, #0xc]
0041708a: mov      r0, sp
0041708c: movw     r1, #0x3154
00417090: ldrh     r2, [r3, #4]
00417092: bl       #0x40f138
00417096: ldr      r3, [r5, #0xc]
00417098: mov      r0, sp
0041709a: movw     r1, #0x3156
0041709e: ldrh     r2, [r3, #6]
004170a0: bl       #0x40f138
004170a4: ldr      r4, [sp]
004170a6: ldr      r1, [pc, #0x110] ; =004312e4 '<- cam_drv_0AEACA_config_af_roi(ret_val: %u)'
004170a8: ldr      r0, [pc, #0x108] ; =004384f8 .rdata:004384f8
004170aa: mov      r2, r4
004170ac: bl       #0x41f458
004170b0: mov      r0, r4
004170b2: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004170b6: ldr      r1, [pc, #0xf8] ; =004311e8 'cam_drv_0AEACA_config_af_roi(ret_val: %u) ERROR invlaid ROI grid size'
004170b8: ldr      r0, [pc, #0xf0] ; =00439fb8 .rdata:00439fb8
004170ba: movs     r2, #1
004170bc: bl       #0x41f458
004170c0: movs     r4, #1
004170c2: b        #0x4170b0
004170c4: ldr      r3, [r5, #8]
004170c6: movw     sb, #0x31b4
004170ca: movw     r4, #0x3158
004170ce: cmp      r3, #8
004170d0: bls      #0x4170d8
004170d2: ldr      r1, [pc, #0xd4] ; =00431230 'cam_drv_0AEACA_config_af_roi(ret_val: %u) ERROR invlaid size of flexible ROI grid'
004170d4: ldr      r0, [pc, #0xcc] ; =00438198 .rdata:00438198
004170d6: b        #0x4170ba
004170d8: mov      r0, sp
004170da: movs     r2, #2
004170dc: movw     r1, #0x31b0
004170e0: bl       #0x40f0cc
004170e4: ldr      r3, [r5, #8]
004170e6: movs     r6, #0
004170e8: cmp      r3, #0
004170ea: beq      #0x4170a4
004170ec: ldr.w    r8, [pc, #0xb0] ; =0083a0d8 .data:0083a0d8
004170f0: mov.w    sl, #0xa4
004170f4: ldr      r3, [r5, #0xc]
004170f6: add.w    r1, r3, r6, lsl #3
004170fa: ldr.w    r3, [r8]
004170fe: ldrh     r2, [r1, #4]
00417100: mla      r0, r7, sl, r3
00417104: ldrh     r3, [r1]
00417106: add      r2, r3
00417108: ldrh     r3, [r0, #4]
0041710a: cmp      r2, r3
0041710c: bgt      #0x417192
0041710e: ldrh     r2, [r1, #6]
00417110: ldrh     r3, [r1, #2]
00417112: add      r2, r3
00417114: ldrh     r3, [r0, #6]
00417116: cmp      r2, r3
00417118: bgt      #0x417192
0041711a: movs     r2, #1
0041711c: mov      r1, sb
0041711e: mov      r0, sp
00417120: bl       #0x40f0cc
00417124: add.w    r3, sb, #1
00417128: uxth.w   sb, r3
0041712c: ldr      r3, [r5, #0xc]
0041712e: mov      r1, r4
00417130: mov      r0, sp
00417132: ldrh.w   r2, [r3, r6, lsl #3]
00417136: bl       #0x40f138
0041713a: adds     r3, r4, #2
0041713c: uxth     r4, r3
0041713e: ldr      r3, [r5, #0xc]
00417140: mov      r1, r4
00417142: mov      r0, sp
00417144: add.w    r3, r3, r6, lsl #3
00417148: ldrh     r2, [r3, #2]
0041714a: bl       #0x40f138
0041714e: adds     r3, r4, #2
00417150: uxth     r4, r3
00417152: ldr      r3, [r5, #0xc]
00417154: mov      r1, r4
00417156: mov      r0, sp
00417158: add.w    r3, r3, r6, lsl #3
0041715c: ldrh     r2, [r3, #4]
0041715e: ldrh     r3, [r3]
00417160: add      r3, r2
00417162: uxth     r2, r3
00417164: bl       #0x40f138
00417168: adds     r3, r4, #2
0041716a: uxth     r4, r3
0041716c: ldr      r3, [r5, #0xc]
0041716e: mov      r1, r4
00417170: mov      r0, sp
00417172: add.w    r3, r3, r6, lsl #3
00417176: ldrh     r2, [r3, #6]
00417178: ldrh     r3, [r3, #2]
0041717a: add      r3, r2
0041717c: uxth     r2, r3
0041717e: bl       #0x40f138
00417182: adds     r3, r4, #2
00417184: uxth     r4, r3
00417186: adds     r3, r6, #1
00417188: uxtb     r6, r3
0041718a: ldr      r3, [r5, #8]
0041718c: cmp      r6, r3
0041718e: blo      #0x4170f4
00417190: b        #0x4170a4
00417192: ldr      r1, [pc, #8] ; =00431288 'cam_drv_0AEACA_config_af_roi(ret_val: %u) ERROR invlaid ROI co-ordinates for flexible grid'
00417194: ldr      r0, [pc, #0] ; =004390a8 .rdata:004390a8
00417196: b        #0x4170ba
00417198: str      r0, [sp, #0x2a0]
0041719a: lsls     r3, r0, #1
0041719c: asrs     r0, r1, #0xa
0041719e: lsls     r3, r0, #1
004171a0: adr      r0, #0x360
004171a2: lsls     r3, r0, #2
004171a4: strh     r0, [r3, #0xc]
004171a6: lsls     r3, r0, #1
004171a8: asrs     r0, r6, #8
004171aa: lsls     r3, r0, #1
004171ac: ldr      r7, [sp, #0x2e0]
004171ae: lsls     r3, r0, #1
004171b0: asrs     r0, r5, #7
004171b2: lsls     r3, r0, #1
004171b4: strh     r0, [r7, #0x26]
004171b6: lsls     r3, r0, #1
004171b8: asrs     r4, r4, #0xb
004171ba: lsls     r3, r0, #1
004171bc: ldrh     r0, [r5, #0x1e]
004171be: lsls     r3, r0, #1
004171c0: asrs     r4, r0, #7
004171c2: lsls     r3, r0, #1
004171c4: push.w   {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004171c8: add.w    fp, sp, #0x20
004171cc: ldr      r7, [pc, #0xc4] ; =0043a0c8 .rdata:0043a0c8
004171ce: ldr      r1, [pc, #0xc0] ; =00431334 '-> cam_drv_ctrl_init (p_init_config: 0x%p)'
004171d0: mov      r5, r0
004171d2: mov      r2, r0
004171d4: mov      r0, r7
004171d6: movs     r6, #0
004171d8: bl       #0x41f458
004171dc: ldr.w    sl, [r5]
004171e0: cmp.w    sl, #0
004171e4: beq      #0x417264
004171e6: ldr      r3, [r5, #4]
004171e8: cbz      r3, #0x417264
004171ea: ldr      r2, [r5, #8]
004171ec: cbz      r2, #0x417264
004171ee: ldr      r1, [r5, #0xc]
004171f0: cbz      r1, #0x417264
004171f2: ldr      r0, [r5, #0x18]
004171f4: cbz      r0, #0x417264
004171f6: ldr.w    lr, [r5, #0x1c]
004171fa: cmp.w    lr, #0
004171fe: beq      #0x417264
00417200: ldr.w    r8, [r5, #0x20]
00417204: cmp.w    r8, #0
00417208: beq      #0x417264
0041720a: ldr.w    sb, [r5, #0x2c]
0041720e: cmp.w    sb, #0
00417212: beq      #0x417264
00417214: ldr      r4, [pc, #0x74] ; =0083b340 .data:0083b340
00417216: strd     sl, r3, [r4]
0041721a: ldr      r3, [r5, #0x24]
0041721c: strd     r2, r1, [r4, #8]
00417220: strd     r0, lr, [r4, #0x18]
00417224: strd     r8, r3, [r4, #0x20]
00417228: ldr      r3, [r5, #0x28]
0041722a: movs     r2, #2
0041722c: movs     r1, #2
0041722e: strd     r3, sb, [r4, #0x28]
00417232: ldr      r3, [r5, #0x30]
00417234: movs     r0, #0
00417236: str      r3, [r4, #0x30]
00417238: ldr      r3, [r5, #0x38]
0041723a: str      r3, [r4, #0x38]
0041723c: ldr      r3, [r5, #0x3c]
0041723e: str      r3, [r4, #0x3c]
00417240: ldr      r3, [r4, #0x18]
00417242: blx      r3
00417244: ldr      r3, [r4, #0x18]
00417246: movs     r2, #2
00417248: movs     r1, #1
0041724a: movs     r0, #0
0041724c: blx      r3
0041724e: ldr      r3, [r4, #0x18]
00417250: movs     r2, #2
00417252: movs     r1, #2
00417254: movs     r0, #1
00417256: blx      r3
00417258: ldr      r3, [r4, #0x18]
0041725a: movs     r2, #2
0041725c: movs     r1, #1
0041725e: movs     r0, #1
00417260: blx      r3
00417262: b        #0x41726e
00417264: ldr      r1, [pc, #0x20] ; =00431360 '  ERROR: Some of the required callback functions were missing.'
00417266: ldr      r0, [pc, #0x1c] ; =0043a418 .rdata:0043a418
00417268: bl       #0x41f458
0041726c: movs     r6, #1
0041726e: ldr      r1, [pc, #0x10] ; =004313a0 '<- cam_drv_ctrl_init (ret_val: %u)'
00417270: mov      r2, r6
00417272: add.w    r0, r7, #0x70
00417276: bl       #0x41f458
0041727a: mov      r0, r6
0041727c: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00417280: asrs     r0, r4, #0xe
00417282: lsls     r3, r0, #1
00417284: adr      r4, #0x60
00417286: lsls     r3, r0, #1
00417288: asrs     r0, r4, #0xd
0041728a: lsls     r3, r0, #1
0041728c: cbz      r0, #0x4172e0
0041728e: lsls     r3, r0, #2
00417290: asrs     r4, r6, #0xc
00417292: lsls     r3, r0, #1
00417294: adr      r0, #0x320
00417296: lsls     r3, r0, #1
