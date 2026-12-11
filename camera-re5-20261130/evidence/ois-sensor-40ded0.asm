0040ded0: add.w    fp, sp, #0x1c
0040ded4: vpush    {d8}
0040ded8: sub      sp, #0x14
0040deda: mov      sl, r1
0040dedc: ldr.w    r1, [pc, #0xc90] ; =0042ac7c '-> cam_drv_SMIApp_ois_config'
0040dee0: mov      r4, r0
0040dee2: ldr.w    r0, [pc, #0xc88] ; =004396d8 .rdata:004396d8
0040dee6: movs     r3, #0
0040dee8: mov      r8, r2
0040deea: movs     r7, #0
0040deec: strb.w   r3, [sp, #8]
0040def0: strh.w   r3, [sp, #0xa]
0040def4: str      r3, [sp, #0xc]
0040def6: bl       #0x41f458
0040defa: ldr.w    r6, [pc, #0xc6c] ; =0083b3ac .data:0083b3ac
0040defe: ldr      r3, [r6]
0040df00: ldr.w    r3, [r3, #0x148]
0040df04: cbnz     r3, #0x40df1a
0040df06: ldr.w    r1, [pc, #0xc5c] ; =0042ac9c 'ERROR cam_drv_SMIApp_ois_config (ret_val: %u)'
0040df0a: ldr.w    r0, [pc, #0xc54] ; =00437074 .rdata:00437074
0040df0e: movs     r2, #5
0040df10: bl       #0x41f458
0040df14: movs     r7, #5
0040df16: b.w      #0x40e9e8
0040df1a: ldr.w    r5, [pc, #0xc40] ; =0083a3c0 .data:0083a3c0
0040df1e: ldr      r2, [r5, #0x10]
0040df20: cmp      r2, #4
0040df22: bge      #0x40df66
0040df24: ldr      r3, [r4]
0040df26: cbz      r3, #0x40df84
0040df28: cmp      r3, #3
0040df2a: beq      #0x40df84
0040df2c: cmp      r2, #2
0040df2e: bne      #0x40df72
0040df30: movs     r3, #3
0040df32: str      r3, [r5, #0x10]
0040df34: mov.w    sb, #0
0040df38: add.w    r3, sb, #1
0040df3c: uxth.w   sb, r3
0040df40: cmp.w    sb, #0x4b0
0040df44: bhs      #0x40df54
0040df46: mov.w    r0, #0x3e8
0040df4a: bl       #0x40b88c
0040df4e: ldr      r3, [r5, #0x10]
0040df50: cmp      r3, #4
0040df52: blt      #0x40df38
0040df54: ldr.w    r1, [pc, #0xc00] ; =0042ad14 '  cam_drv_SMIApp_ois_config()  continues after %d ms'
0040df58: ldr.w    r0, [pc, #0xbf8] ; =00438ac8 .rdata:00438ac8
0040df5c: mov      r2, sb
0040df5e: bl       #0x41f458
0040df62: ldr      r2, [r5, #0x10]
0040df64: cmp      r2, #4
0040df66: beq      #0x40df9a
0040df68: ldr.w    r1, [pc, #0xbe4] ; =0042ad50 '-OIS- <- cam_drv_SMIApp_ois_config: cam_drv_SMIApp_handle_ois_fw_loading failed %d'
0040df6c: ldr.w    r0, [pc, #0xbdc] ; =00438238 .rdata:00438238
0040df70: b        #0x40df10
0040df72: cmp      r2, #1
0040df74: bne      #0x40df64
0040df76: movs     r3, #3
0040df78: movs     r0, #1
0040df7a: str      r3, [r5, #0x10]
0040df7c: bl       #0x416934
0040df80: mov      r7, r0
0040df82: b        #0x40df62
0040df84: ldr.w    r1, [pc, #0xbc0] ; =0042acd0 '  OIS FW loading is not completed yet, continue VF without OIS...'
0040df88: ldr.w    r0, [pc, #0xbb8] ; =004388b8 .rdata:004388b8
0040df8c: movs     r3, #3
0040df8e: str      r3, [r4]
0040df90: bl       #0x41f458
0040df94: movs     r7, #0
0040df96: b.w      #0x40e9e8
0040df9a: ldr.w    r5, [pc, #0xa7c] ; =00460d9c .data:00460d9c
0040df9e: ldr      r2, [r5]
0040dfa0: cmp      r2, #0xb
0040dfa2: bne      #0x40dfb8
0040dfa4: ldr.w    r1, [pc, #0xb98] ; =0042ada4 '  OIS is currrently disabled'
0040dfa8: ldr.w    r0, [pc, #0xb90] ; =00439718 .rdata:00439718
0040dfac: bl       #0x41f458
0040dfb0: ldr.w    r0, [pc, #0xb84] ; =004391a8 .rdata:004391a8
0040dfb4: b.w      #0x40e9e0
0040dfb8: ldr      r3, [r4]
0040dfba: ldr.w    sb, [pc, #0xb78] ; =0083a5e0 .data:0083a5e0
0040dfbe: movs     r0, #0
0040dfc0: cmp      r3, #4
0040dfc2: movw     r1, #0x21c7
0040dfc6: beq      #0x40e0a8
0040dfc8: cmp      r3, #5
0040dfca: beq      #0x40e0a8
0040dfcc: cmp      r3, #6
0040dfce: beq      #0x40e0a8
0040dfd0: cmp      r3, #7
0040dfd2: beq      #0x40e0a8
0040dfd4: cmp      r3, #8
0040dfd6: beq.w    #0x40e12e
0040dfda: cmp      r3, #9
0040dfdc: beq.w    #0x40e12e
0040dfe0: cmp      r3, #0x10
0040dfe2: beq.w    #0x40e12e
0040dfe6: cmp      r3, #0xc
0040dfe8: beq.w    #0x40e12e
0040dfec: cmp      r3, #0xd
0040dfee: beq.w    #0x40e12e
0040dff2: cmp      r3, #0xe
0040dff4: beq.w    #0x40e12e
0040dff8: cmp      r3, #0xf
0040dffa: beq.w    #0x40e12e
0040dffe: cbz      r2, #0x40e04e
0040e000: cmp      r2, #1
0040e002: beq      #0x40e04e
0040e004: cmp      r2, #2
0040e006: beq      #0x40e04e
0040e008: cmp      r2, #0xa
0040e00a: bne      #0x40e084
0040e00c: movs     r3, #1
0040e00e: strb.w   r3, [sp, #8]
0040e012: add      r3, sp, #8
0040e014: str      r3, [sp, #4]
0040e016: str      r0, [sp]
0040e018: movs     r3, #1
0040e01a: movs     r2, #2
0040e01c: mov.w    r1, #0x520
0040e020: movs     r0, #0x7c
0040e022: bl       #0x40b5f4
0040e026: bl       #0x416320
0040e02a: movs     r3, #0
0040e02c: strb.w   r3, [sp, #8]
0040e030: add      r3, sp, #8
0040e032: str      r3, [sp, #4]
0040e034: movs     r3, #0
0040e036: str      r3, [sp]
0040e038: movs     r3, #1
0040e03a: movs     r2, #2
0040e03c: movs     r0, #0x7c
0040e03e: movw     r1, #0x523
0040e042: bl       #0x40b5f4
0040e046: mov      r7, r0
0040e048: bl       #0x41c004
0040e04c: b        #0x40e084
0040e04e: ldr.w    r3, [sb, #0x80]
0040e052: cbz      r3, #0x40e068
0040e054: ldr.w    r1, [pc, #0xad8] ; =0042adf0 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_OFF block register settings!'
0040e058: ldr.w    r0, [pc, #0xad0] ; =004382a8 .rdata:004382a8
0040e05c: bl       #0x41f458
0040e060: movs     r0, #0x10
0040e062: bl       #0x4138dc
0040e066: b        #0x40e082
0040e068: movs     r3, #1
0040e06a: strb.w   r3, [sp, #8]
0040e06e: add      r3, sp, #8
0040e070: str      r3, [sp, #4]
0040e072: movs     r3, #1
0040e074: str      r0, [sp]
0040e076: movs     r2, #2
0040e078: movs     r0, #0x7c
0040e07a: mov.w    r1, #0x520
0040e07e: bl       #0x40b5f4
0040e082: mov      r7, r0
0040e084: ldr      r3, [r4]
0040e086: str      r3, [r5]
0040e088: cmp      r3, #0xb
0040e08a: bne      #0x40e090
0040e08c: movs     r3, #3
0040e08e: str      r3, [r4]
0040e090: ldr      r3, [r4]
0040e092: cmp      r3, #3
0040e094: beq      #0x40e12e
0040e096: bl       #0x416320
0040e09a: mov      r7, r0
0040e09c: cmp      r7, #0
0040e09e: beq      #0x40e12e
0040e0a0: ldr.w    r0, [pc, #0xa84] ; =00438a88 .rdata:00438a88
0040e0a4: b.w      #0x40e9e0
0040e0a8: cmp      r2, #4
0040e0aa: beq      #0x40e12a
0040e0ac: cmp      r2, #5
0040e0ae: beq      #0x40e12a
0040e0b0: cmp      r2, #6
0040e0b2: beq      #0x40e12a
0040e0b4: cmp      r2, #7
0040e0b6: beq      #0x40e12a
0040e0b8: ldr      r3, [r6]
0040e0ba: ldrb.w   r3, [r3, #0x16d]
0040e0be: cmp      r3, #0xc
0040e0c0: bne      #0x40e100
0040e0c2: ldr      r3, [r6]
0040e0c4: ldrh.w   r3, [r3, #0x164]
0040e0c8: cmp      r3, r1
0040e0ca: bne      #0x40e100
0040e0cc: movs     r3, #3
0040e0ce: strb.w   r3, [sp, #8]
0040e0d2: add      r3, sp, #8
0040e0d4: str      r3, [sp, #4]
0040e0d6: str      r0, [sp]
0040e0d8: movs     r3, #1
0040e0da: movs     r2, #2
0040e0dc: movs     r1, #0xce
0040e0de: movs     r0, #0x7c
0040e0e0: bl       #0x40b5f4
0040e0e4: movs     r3, #6
0040e0e6: strb.w   r3, [sp, #8]
0040e0ea: add      r3, sp, #8
0040e0ec: str      r3, [sp, #4]
0040e0ee: movs     r3, #0
0040e0f0: str      r3, [sp]
0040e0f2: movs     r3, #1
0040e0f4: movs     r2, #2
0040e0f6: movs     r1, #0xe8
0040e0f8: movs     r0, #0x7c
0040e0fa: bl       #0x40b5f4
0040e0fe: movs     r0, #0
0040e100: movs     r3, #1
0040e102: strb.w   r3, [sp, #8]
0040e106: add      r3, sp, #8
0040e108: str      r3, [sp, #4]
0040e10a: str      r0, [sp]
0040e10c: movs     r3, #1
0040e10e: movs     r2, #2
0040e110: mov.w    r1, #0x520
0040e114: movs     r0, #0x7c
0040e116: bl       #0x40b5f4
0040e11a: bl       #0x416320
0040e11e: mov      r7, r0
0040e120: cbz      r7, #0x40e12a
0040e122: ldr.w    r0, [pc, #0xa00] ; =00439868 .rdata:00439868
0040e126: b.w      #0x40e9e0
0040e12a: ldr      r3, [r4]
0040e12c: str      r3, [r5]
0040e12e: ldr      r2, [r4]
0040e130: cmp      r2, #0x10
0040e132: bhi.w    #0x40e9d4
0040e136: tbh      [pc, r2, lsl #1]
0040e13a: movs     r1, r2
0040e13c: movs     r0, r5
0040e13e: movs     r3, r7
0040e140: lsls     r2, r1, #0x11
0040e142: lsls     r0, r3, #2
0040e144: lsls     r2, r3, #3
0040e146: lsls     r1, r0, #5
0040e148: lsls     r0, r6, #5
0040e14a: lsls     r7, r3, #6
0040e14c: lsls     r2, r7, #7
0040e14e: lsls     r6, r1, #1
0040e150: lsls     r5, r1, #0x11
0040e152: lsls     r7, r1, #0xf
0040e154: lsls     r5, r2, #9
0040e156: lsls     r0, r5, #9
0040e158: lsls     r5, r6, #9
0040e15a: lsls     r5, r0, #0xa
0040e15c: ldr.w    r1, [pc, #0x9c0] ; =0042ae3c '  OIS VF ON'
0040e160: ldr.w    r0, [pc, #0x9b8] ; =00437ef8 .rdata:00437ef8
0040e164: bl       #0x41f458
0040e168: ldr.w    r3, [sb, #0x88]
0040e16c: cmp      r3, #0
0040e16e: beq.w    #0x40e9de
0040e172: ldr.w    r1, [pc, #0x9a4] ; =0042ae48 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_ON_VF block register settings!'
0040e176: ldr.w    r0, [pc, #0x99c] ; =004398c8 .rdata:004398c8
0040e17a: bl       #0x41f458
0040e17e: movs     r0, #0x11
0040e180: bl       #0x4138dc
0040e184: orrs     r7, r0
0040e186: b.w      #0x40e9de
0040e18a: ldr.w    r1, [pc, #0x984] ; =0042ae94 '  OIS Still ON'
0040e18e: ldr.w    r0, [pc, #0x97c] ; =004386c8 .rdata:004386c8
0040e192: bl       #0x41f458
0040e196: ldr.w    r3, [sb, #0x98]
0040e19a: cmp      r3, #0
0040e19c: beq.w    #0x40e9de
0040e1a0: ldr.w    r1, [pc, #0x964] ; =0042aea8 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_ON_STILL block register settings!'
0040e1a4: ldr.w    r0, [pc, #0x95c] ; =00437714 .rdata:00437714
0040e1a8: bl       #0x41f458
0040e1ac: movs     r0, #0x13
0040e1ae: b        #0x40e180
0040e1b0: ldr.w    r1, [pc, #0x94c] ; =0042aef8 '  OIS Video ON'
0040e1b4: ldr.w    r0, [pc, #0x944] ; =004376c4 .rdata:004376c4
0040e1b8: bl       #0x41f458
0040e1bc: ldr.w    r3, [sb, #0x90]
0040e1c0: cmp      r3, #0
0040e1c2: beq.w    #0x40e9de
0040e1c6: ldr.w    r1, [pc, #0x930] ; =0042af08 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_ON_VIDEO block register settings!'
0040e1ca: ldr.w    r0, [pc, #0x928] ; =00438278 .rdata:00438278
0040e1ce: bl       #0x41f458
0040e1d2: movs     r0, #0x12
0040e1d4: b        #0x40e180
0040e1d6: ldr.w    r1, [pc, #0x918] ; =0042af58 '  OIS Blurred'
0040e1da: ldr.w    r0, [pc, #0x910] ; =00438858 .rdata:00438858
0040e1de: bl       #0x41f458
0040e1e2: movs     r0, #1
0040e1e4: bl       #0x41c074
0040e1e8: movs     r3, #1
0040e1ea: strb.w   r3, [sp, #8]
0040e1ee: add      r3, sp, #8
0040e1f0: str      r3, [sp, #4]
0040e1f2: movs     r4, #0
0040e1f4: movs     r3, #1
0040e1f6: movs     r2, #2
0040e1f8: mov.w    r1, #0x520
0040e1fc: movs     r0, #0x7c
0040e1fe: str      r4, [sp]
0040e200: bl       #0x40b5f4
0040e204: bl       #0x416320
0040e208: movs     r3, #1
0040e20a: strb.w   r3, [sp, #8]
0040e20e: add      r3, sp, #8
0040e210: str      r3, [sp, #4]
0040e212: movs     r3, #1
0040e214: movs     r2, #2
0040e216: movw     r1, #0x523
0040e21a: movs     r0, #0x7c
0040e21c: str      r4, [sp]
0040e21e: bl       #0x40b5f4
0040e222: bl       #0x416320
0040e226: movs     r3, #0x94
0040e228: strb.w   r3, [sp, #8]
0040e22c: add      r3, sp, #8
0040e22e: str      r3, [sp, #4]
0040e230: movs     r3, #1
0040e232: movs     r2, #2
0040e234: movw     r1, #0x525
0040e238: movs     r0, #0x7c
0040e23a: str      r4, [sp]
0040e23c: bl       #0x40b5f4
