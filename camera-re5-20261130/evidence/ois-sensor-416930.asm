00416930: lsrs     r0, r5, #0xd
00416932: lsls     r3, r0, #1
00416934: push.w   {r4, r5, r6, r7, r8, sb, fp, lr}
00416938: add.w    fp, sp, #0x18
0041693c: sub      sp, #0x20
0041693e: ldr      r1, [pc, #0x1f8] ; =00430c14 '-> cam_drv_SMIApp_handle_ois_fw_loading() '
00416940: mov      r8, r0
00416942: ldr      r0, [pc, #0x1f0] ; =00437c04 .rdata:00437c04
00416944: movs     r4, #0
00416946: mov      sb, r4
00416948: movs     r7, #0
0041694a: bl       #0x41f458
0041694e: cmp.w    r8, #0
00416952: beq      #0x416954
00416954: ldr      r5, [pc, #0x1d8] ; =0083a3c0 .data:0083a3c0
00416956: ldr      r6, [pc, #0x1d4] ; =0083b340 .data:0083b340
00416958: ldrh     r3, [r5, #0x1a]
0041695a: cmp      r3, #0
0041695c: beq      #0x416a04
0041695e: ldr      r1, [pc, #0x1c8] ; =00430c40 'OIS: is async write supported? cam_drv_async_i2c_write_fn 0x%p'
00416960: ldr      r0, [pc, #0x1c0] ; =00437514 .rdata:00437514
00416962: ldr      r2, [r6, #0x38]
00416964: movs     r4, #5
00416966: bl       #0x41f458
0041696a: ldr      r3, [r6, #0x38]
0041696c: cbz      r3, #0x416980
0041696e: cmp.w    r8, #0
00416972: bne      #0x416994
00416974: ldr      r1, [pc, #0x1a8] ; =00430c80 'OIS: prepared for OIS FW loading using async write...'
00416976: ldr      r0, [pc, #0x1a4] ; =00437e08 .rdata:00437e08
00416978: bl       #0x41f458
0041697c: movs     r4, #1
0041697e: movs     r7, #1
00416980: cmp.w    r8, #0
00416984: bne      #0x416994
00416986: ldrh     r2, [r5, #0x1a]
00416988: cmp.w    r2, r4, lsl #6
0041698c: ble      #0x416996
0041698e: lsl.w    r8, r4, #6
00416992: b        #0x4169a2
00416994: ldrh     r2, [r5, #0x1a]
00416996: ldrh     r3, [r5, #0xa]
00416998: mov      r8, r2
0041699a: cbnz     r3, #0x4169a2
0041699c: mov.w    sb, #1
004169a0: movs     r7, #0
004169a2: ldrh     r3, [r5, #0x14]
004169a4: ldr      r1, [pc, #0x170] ; =00430cb8 'OIS: FW loading: loading %d bytes of rest of %d bytes to page_number %d'
004169a6: ldr      r0, [pc, #0x16c] ; =00438158 .rdata:00438158
004169a8: str      r3, [sp]
004169aa: mov      r3, r2
004169ac: mov      r2, r8
004169ae: bl       #0x41f458
004169b2: ldrh     r3, [r5, #0x14]
004169b4: ldrh     r2, [r5, #0x16]
004169b6: ldrb     r1, [r5, #0x1f]
004169b8: str      r3, [sp, #8]
004169ba: ldr      r3, [r5]
004169bc: ldrb     r0, [r5, #0x1e]
004169be: str.w    sb, [sp, #0x10]
004169c2: str      r3, [sp]
004169c4: ldrh     r3, [r5, #0x18]
004169c6: str      r7, [sp, #0xc]
004169c8: str.w    r8, [sp, #4]
004169cc: bl       #0x415944
004169d0: ldr      r1, [pc, #0x13c] ; =00430d00 'OIS: FW loading: %d bytes written'
004169d2: mov      r4, r0
004169d4: ldr      r0, [pc, #0x134] ; =00437204 .rdata:00437204
004169d6: mov      r2, r8
004169d8: bl       #0x41f458
004169dc: sub.w    r2, r8, #1
004169e0: asrs     r3, r2, #5
004169e2: add.w    r2, r2, r3, lsr #26
004169e6: ldrh     r3, [r5, #0x14]
004169e8: add.w    r3, r3, r2, asr #6
004169ec: adds     r3, r3, #1
004169ee: strh     r3, [r5, #0x14]
004169f0: ldrh     r3, [r5, #0x1a]
004169f2: sub.w    r3, r3, r8
004169f6: uxth     r2, r3
004169f8: strh     r2, [r5, #0x1a]
004169fa: ldr      r3, [r5]
004169fc: cmp      r2, #0
004169fe: add      r3, r8
00416a00: str      r3, [r5]
00416a02: bne      #0x416ab8
00416a04: ldr      r1, [pc, #0x100] ; =00430d28 'OIS: FW loading done... checking if OIS NVM data writing is needed separately... NVM data size: %d'
00416a06: ldr      r0, [pc, #0xfc] ; =00439258 .rdata:00439258
00416a08: ldrh     r2, [r5, #0xa]
00416a0a: bl       #0x41f458
00416a0e: ldrh     r2, [r5, #0x1c]
00416a10: cbz      r2, #0x416a1e
00416a12: mov.w    r3, #0x3e8
00416a16: mul      r0, r2, r3
00416a1a: bl       #0x40b88c
00416a1e: ldrh     r2, [r5, #0xa]
00416a20: movs     r7, #0
00416a22: cbz      r2, #0x416a44
00416a24: movs     r3, #1
00416a26: str      r3, [sp, #0x10]
00416a28: ldrb     r3, [r5, #9]
00416a2a: str      r2, [sp, #4]
00416a2c: ldrh     r2, [r5, #6]
00416a2e: str      r3, [sp, #8]
00416a30: ldr      r3, [r5, #0xc]
00416a32: ldrb     r1, [r5, #8]
00416a34: ldrb     r0, [r5, #0x1e]
00416a36: str      r3, [sp]
00416a38: adds     r3, r2, #3
00416a3a: uxth     r3, r3
00416a3c: str      r7, [sp, #0xc]
00416a3e: bl       #0x415944
00416a42: orrs     r4, r0
00416a44: bl       #0x416320
00416a48: orrs     r4, r0
00416a4a: bne      #0x416aba
00416a4c: movs     r3, #1
00416a4e: strb.w   r3, [sp, #0x18]
00416a52: add      r3, sp, #0x18
00416a54: str      r3, [sp, #4]
00416a56: movs     r3, #1
00416a58: movs     r2, #2
00416a5a: mov.w    r1, #0x520
00416a5e: movs     r0, #0x7c
00416a60: str      r7, [sp]
00416a62: bl       #0x40b5f4
00416a66: mov      r4, r0
00416a68: bl       #0x416320
00416a6c: orrs     r4, r0
00416a6e: bne      #0x416aba
00416a70: ldr      r3, [pc, #0x8c] ; =0083a5e0 .data:0083a5e0
00416a72: ldr.w    r3, [r3, #0xa0]
00416a76: cbz      r3, #0x416a8a
00416a78: ldr      r1, [pc, #0x80] ; =00430d90 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_INIT block register settings!'
00416a7a: ldr      r0, [pc, #0x7c] ; =004396c8 .rdata:004396c8
00416a7c: bl       #0x41f458
00416a80: movs     r0, #0x14
00416a82: bl       #0x4138dc
00416a86: mov      r4, r0
00416a88: cbnz     r4, #0x416aba
00416a8a: ldr      r1, [pc, #0x68] ; =00430ddc '-OIS-  OIS initialization completed with status %d '
00416a8c: ldr      r0, [pc, #0x60] ; =00437f48 .rdata:00437f48
00416a8e: movs     r2, #0
00416a90: bl       #0x41f458
00416a94: movs     r3, #4
00416a96: str      r3, [r5, #0x10]
00416a98: movs     r3, #0
00416a9a: strd     r3, r3, [r5, #0x20]
00416a9e: ldr      r3, [r6, #0x38]
00416aa0: cbz      r3, #0x416ac4
00416aa2: ldr      r3, [r6, #0x3c]
00416aa4: cbz      r3, #0x416ac4
00416aa6: blx      r3
00416aa8: mov      r3, r1
00416aaa: ldr      r1, [pc, #0x40] ; =00430e10 '-OIS-  OIS initialization completed at %u '
00416aac: mov      r2, r0
00416aae: ldr      r0, [pc, #0x38] ; =00438038 .rdata:00438038
00416ab0: strd     r2, r3, [r5, #0x20]
00416ab4: bl       #0x41f458
00416ab8: cbz      r4, #0x416ac4
00416aba: ldr      r1, [pc, #0x28] ; =00430e3c ' ERROR OIS init failed ret_val: %d'
00416abc: ldr      r0, [pc, #0x20] ; =004384c8 .rdata:004384c8
00416abe: mov      r2, r4
00416ac0: bl       #0x41f458
00416ac4: ldr      r1, [pc, #0x14] ; =00430e60 '<- cam_drv_SMIApp_handle_ois_fw_loading (ret_val: %u)'
00416ac6: ldr      r0, [pc, #0x10] ; =00438078 .rdata:00438078
00416ac8: mov      r2, r4
00416aca: bl       #0x41f458
00416ace: mov      r0, r4
