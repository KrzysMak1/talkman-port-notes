00414ad0: push.w   {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00414ad4: add.w    fp, sp, #0x20
00414ad8: mov      r4, r1
00414ada: ldr      r1, [pc, #0x364] ; =0042f460 'cam_drv_SMIApp_extract_config_data_blocks'
00414adc: mov      r5, r0
00414ade: ldr      r0, [pc, #0x35c] ; =00437f78 .rdata:00437f78
00414ae0: bl       #0x41f458
00414ae4: ldr      r3, [r4]
00414ae6: cmp      r3, #0
00414ae8: beq.w    #0x414d48
00414aec: mov.w    r2, #0x110
00414af0: movs     r1, #0
00414af2: mov      r0, r5
00414af4: bl       #0x401fe0
00414af8: ldr      r6, [r4]
00414afa: mov.w    r8, #0xff00
00414afe: ldr      r1, [r6]
00414b00: and.w    r3, r1, r8
00414b04: orr.w    r2, r3, r1, lsl #16
00414b08: and.w    r3, r8, r1, lsr #8
00414b0c: orr.w    r2, r3, r2, lsl #8
00414b10: ldrb     r3, [r6, #3]
00414b12: orr.w    r7, r2, r3
00414b16: cmp      r7, #0x1e
00414b18: beq      #0x414b2c
00414b1a: cmp      r7, #0x1f
00414b1c: beq      #0x414b2c
00414b1e: ldr      r1, [pc, #0x318] ; =0042f48c 'Passed DCC data format is not supported, format: 0x%x'
00414b20: ldr      r0, [pc, #0x310] ; =00439418 .rdata:00439418
00414b22: mov      r2, r7
00414b24: bl       #0x41f458
00414b28: movs     r0, #6
00414b2a: b        #0x414d54
00414b2c: ldrb.w   r3, [r6, #0x34]
00414b30: ldr      r1, [pc, #0x2fc] ; =0042f4c4 'DCC data, format %u, total number of sub-blocks: %u'
00414b32: ldr      r0, [pc, #0x2f8] ; =00439cf8 .rdata:00439cf8
00414b34: mov      r2, r7
00414b36: bl       #0x41f458
00414b3a: ldrb.w   r2, [r6, #0x34]
00414b3e: add.w    sb, r6, #0x38
00414b42: cmp      r7, #0x1e
00414b44: bne      #0x414b4c
00414b46: add.w    r4, sb, r2, lsl #2
00414b4a: b        #0x414b54
00414b4c: add.w    r3, r2, r2, lsl #1
00414b50: add.w    r4, sb, r3, lsl #1
00414b54: cmp      r2, #0
00414b56: beq.w    #0x414d48
00414b5a: movs     r2, #0
00414b5c: str      r2, [sp]
00414b5e: cmp      r7, #0x1e
00414b60: bne      #0x414b82
00414b62: lsls     r3, r2, #1
00414b64: uxtb     r3, r3
00414b66: add.w    sl, sb, r3, lsl #1
00414b6a: ldrh.w   r3, [sl, #2]
00414b6e: ldrh.w   r0, [sl]
00414b72: uxtb     r2, r3
00414b74: lsrs     r3, r3, #8
00414b76: orr.w    r3, r3, r2, lsl #8
00414b7a: lsrs     r2, r0, #8
00414b7c: uxtb     r1, r0
00414b7e: ldr      r0, [pc, #0x2a8] ; =00436f94 .rdata:00436f94
00414b80: b        #0x414bb0
00414b82: add.w    r3, r2, r2, lsl #1
00414b86: uxtb     r3, r3
00414b88: add.w    sl, sb, r3, lsl #1
00414b8c: ldr.w    r1, [sl, #2]
00414b90: ldrh.w   r0, [sb, r3, lsl #1]
00414b94: and.w    r3, r1, r8
00414b98: orr.w    r2, r3, r1, lsl #16
00414b9c: and.w    r3, r8, r1, lsr #8
00414ba0: orr.w    r2, r3, r2, lsl #8
00414ba4: ldrb.w   r3, [sl, #5]
00414ba8: uxtb     r1, r0
00414baa: orrs     r3, r2
00414bac: lsrs     r2, r0, #8
00414bae: ldr      r0, [pc, #0x274] ; =00439f28 .rdata:00439f28
00414bb0: orr.w    r2, r2, r1, lsl #8
00414bb4: ldr      r1, [pc, #0x268] ; =0042f4f8 'DCC data block ID: 0x%x, Size %u'
00414bb6: bl       #0x41f458
00414bba: ldrh.w   r1, [sl]
00414bbe: uxtb     r2, r1
00414bc0: lsrs     r3, r1, #8
00414bc2: orr.w    r2, r3, r2, lsl #8
00414bc6: cmp      r2, #0x1f
00414bc8: bhi.w    #0x414ce6
00414bcc: tbb      [pc, r2]
00414bd0: asrs     r0, r2, #0x1c
00414bd2: movs     r1, #0x1c
00414bd4: cmp      r3, #0x26
00414bd6: adds     r0, #0x8b
00414bd8: subs     r2, #0x35
00414bda: ldrh     r7, [r7, #0x18]
00414bdc: ldrh     r6, [r1, #0x1a]
00414bde: add      fp, r1
00414be0: strh     r1, [r1, r5]
00414be2: ldrb     r0, [r3, r5]
00414be4: str      r2, [r4, #0x74]
00414be6: strb     r4, [r5, #5]
00414be8: ldrb     r6, [r6, #0xd]
00414bea: strh     r2, [r0, #0x14]
00414bec: strh     r2, [r0, #0x14]
00414bee: strh     r2, [r0, #0x14]
00414bf0: ldr      r3, [pc, #0x188] ; =00436e54 .rdata:00436e54
00414bf2: ldr      r1, [pc, #0x228] ; =0042f51c 'p_config_idle sub-block starts at 0x%p'
00414bf4: str      r4, [r5]
00414bf6: add.w    r0, r3, #0x80
00414bfa: mov      r2, r4
00414bfc: b        #0x414d04
00414bfe: ldr      r1, [pc, #0x218] ; =0042f544 'p_config_still_vf sub-block starts at 0x%p'
00414c00: ldr      r0, [pc, #0x210] ; =004396a8 .rdata:004396a8
00414c02: str      r4, [r5, #4]
00414c04: mov      r2, r4
00414c06: b        #0x414d04
00414c08: ldr      r1, [pc, #0x204] ; =0042f570 'p_config_video_vf sub-block starts at 0x%p'
00414c0a: ldr      r0, [pc, #0x200] ; =004379c4 .rdata:004379c4
00414c0c: str      r4, [r5, #8]
00414c0e: mov      r2, r4
00414c10: b        #0x414d04
00414c12: ldr      r1, [pc, #0x1f4] ; =0042f59c 'p_config_video_rec sub-block starts at 0x%p'
00414c14: ldr      r0, [pc, #0x1ec] ; =004373d4 .rdata:004373d4
00414c16: str      r4, [r5, #0xc]
00414c18: mov      r2, r4
00414c1a: b        #0x414d04
00414c1c: ldr      r1, [pc, #0x1e0] ; =0042f5c8 'p_config_capture sub-block starts at 0x%p'
00414c1e: ldr      r0, [pc, #0x1dc] ; =00437bd4 .rdata:00437bd4
00414c20: str      r4, [r5, #0x10]
00414c22: mov      r2, r4
00414c24: b        #0x414d04
00414c26: ldr      r1, [pc, #0x1d0] ; =0042f5f4 'p_config_override sub-block starts at 0x%p'
00414c28: ldr      r0, [pc, #0x1c8] ; =00438a58 .rdata:00438a58
00414c2a: str      r4, [r5, #0x14]
00414c2c: mov      r2, r4
00414c2e: b        #0x414d04
00414c30: ldr      r1, [pc, #0x1bc] ; =0042f620 'p_config_vf_night_mode sub-block starts at 0x%p'
00414c32: ldr      r0, [pc, #0x1b8] ; =00439288 .rdata:00439288
00414c34: str      r4, [r5, #0x18]
00414c36: mov      r2, r4
00414c38: b        #0x414d04
00414c3a: ldr      r1, [pc, #0x1ac] ; =0042f650 'p_config_capture_night_mode sub-block starts at 0x%p'
00414c3c: ldr      r0, [pc, #0x1a4] ; =00437f18 .rdata:00437f18
00414c3e: str      r4, [r5, #0x1c]
00414c40: mov      r2, r4
00414c42: b        #0x414d04
00414c44: ldr      r1, [pc, #0x198] ; =0042f688 'p_config_prod_test_mode sub-block starts at 0x%p'
00414c46: ldr      r0, [pc, #0x134] ; =00436e54 .rdata:00436e54
00414c48: str      r4, [r5, #0x20]
00414c4a: mov      r2, r4
00414c4c: b        #0x414d04
00414c4e: ldr      r1, [pc, #0x18c] ; =0042f6bc 'p_config_seq_shot_mode sub-block starts at 0x%p'
00414c50: ldr      r0, [pc, #0x184] ; =004395e8 .rdata:004395e8
00414c52: str      r4, [r5, #0x24]
00414c54: mov      r2, r4
00414c56: b        #0x414d04
00414c58: ldr      r1, [pc, #0x178] ; =0042f6ec 'p_config_standby_mode sub-block starts at 0x%p'
00414c5a: ldr      r0, [pc, #0x174] ; =00437794 .rdata:00437794
00414c5c: str      r4, [r5, #0x28]
00414c5e: mov      r2, r4
00414c60: b        #0x414d04
00414c62: ldr      r1, [pc, #0x168] ; =0042f71c 'p_config_actuator1_msr sub-block starts at 0x%p'
00414c64: ldr      r0, [pc, #0x160] ; =004378b4 .rdata:004378b4
00414c66: str      r4, [r5, #0x2c]
00414c68: mov      r2, r4
00414c6a: b        #0x414d04
00414c6c: ldr      r1, [pc, #0x154] ; =0042f74c 'p_config_sw_config_data sub-block starts at 0x%p'
00414c6e: ldr      r0, [pc, #0x150] ; =00438608 .rdata:00438608
00414c70: str      r4, [r5, #0x30]
00414c72: mov      r2, r4
00414c74: b        #0x414d04
00414c76: ldr      r1, [pc, #0x144] ; =0042f780 'p_config_dti_data sub-block starts at 0x%p'
00414c78: ldr      r0, [pc, #0x13c] ; =00438048 .rdata:00438048
00414c7a: str      r4, [r5, #0x34]
00414c7c: mov      r2, r4
00414c7e: b        #0x414d04
00414c80: ldr      r1, [pc, #0x130] ; =0042f7ac 'p_config_standby_entering sub-block starts at 0x%p'
00414c82: ldr      r0, [pc, #0x12c] ; =00438788 .rdata:00438788
00414c84: str      r4, [r5, #0x38]
00414c86: mov      r2, r4
00414c88: b        #0x414d04
00414c8a: ldr      r1, [pc, #0x120] ; =0042f7e0 'p_config_standby_exiting sub-block starts at 0x%p'
00414c8c: ldr      r0, [pc, #0x118] ; =004389b8 .rdata:004389b8
00414c8e: str      r4, [r5, #0x3c]
00414c90: mov      r2, r4
00414c92: b        #0x414d04
00414c94: ldr      r1, [pc, #0x10c] ; =0042f814 'p_config_ois_off sub-block starts at 0x%p'
00414c96: ldr      r0, [pc, #0x108] ; =004387e8 .rdata:004387e8
00414c98: str      r4, [r5, #0x40]
00414c9a: mov      r2, r4
00414c9c: b        #0x414d04
00414c9e: ldr      r1, [pc, #0xfc] ; =0042f840 'p_config_ois_on_vf sub-block starts at 0x%p'
00414ca0: ldr      r0, [pc, #0xf4] ; =00438428 .rdata:00438428
00414ca2: str      r4, [r5, #0x44]
00414ca4: mov      r2, r4
00414ca6: b        #0x414d04
00414ca8: ldr      r1, [pc, #0xe8] ; =0042f86c 'p_config_ois_on_video sub-block starts at 0x%p'
00414caa: ldr      r0, [pc, #0xe4] ; =00439c48 .rdata:00439c48
00414cac: str      r4, [r5, #0x48]
00414cae: mov      r2, r4
00414cb0: b        #0x414d04
00414cb2: ldr      r1, [pc, #0xd8] ; =0042f89c 'p_config_ois_on_still sub-block starts at 0x%p'
00414cb4: ldr      r0, [pc, #0xd0] ; =00439c38 .rdata:00439c38
00414cb6: str      r4, [r5, #0x4c]
00414cb8: mov      r2, r4
00414cba: b        #0x414d04
00414cbc: ldr      r1, [pc, #0xc4] ; =0042f8cc 'p_config_ois_init sub-block starts at 0x%p'
00414cbe: ldr      r0, [pc, #0xc0] ; =00438bd8 .rdata:00438bd8
00414cc0: str      r4, [r5, #0x50]
00414cc2: mov      r2, r4
00414cc4: b        #0x414d04
00414cc6: ldr      r3, [pc, #0xb4] ; =00436e54 .rdata:00436e54
00414cc8: ldr      r1, [pc, #0xac] ; =0042f8f8 'p_config_ois_deinit sub-block starts at 0x%p'
00414cca: str      r4, [r5, #0x54]
00414ccc: add.w    r0, r3, #0x40
00414cd0: mov      r2, r4
00414cd2: b        #0x414d04
00414cd4: lsrs     r3, r1, #8
00414cd6: subs     r3, #0x1a
00414cd8: uxtb     r2, r3
00414cda: add.w    r3, r5, r2, lsl #2
00414cde: ldr      r1, [pc, #0x94] ; =0042f928 'p_config_conditional config %d sub-block starts at 0x%p'
00414ce0: ldr      r0, [pc, #0x8c] ; =00439e28 .rdata:00439e28
00414ce2: str      r4, [r3, #0x58]
00414ce4: b        #0x414cf6
00414ce6: cmp      r2, r8
00414ce8: blt      #0x414d00
00414cea: lsrs     r2, r1, #8
00414cec: add.w    r3, r5, r2, lsl #2
00414cf0: ldr      r1, [pc, #0x78] ; =0042f960 'p_config_modes config %d sub-block starts at 0x%x'
00414cf2: ldr      r0, [pc, #0x74] ; =00439db8 .rdata:00439db8
00414cf4: str      r4, [r3, #0x70]
00414cf6: mov      r3, r4
00414cf8: adds     r2, r2, #1
00414cfa: bl       #0x41f458
00414cfe: b        #0x414d08
00414d00: ldr      r1, [pc, #0x60] ; =0042f994 'Unknown sub-block in configuration data, ID: %u'
00414d02: ldr      r0, [pc, #0x5c] ; =00439018 .rdata:00439018
00414d04: bl       #0x41f458
00414d08: cmp      r7, #0x1e
00414d0a: bne      #0x414d1a
00414d0c: ldrh.w   r3, [sl, #2]
00414d10: uxtb     r2, r3
00414d12: lsrs     r3, r3, #8
00414d14: orr.w    r3, r3, r2, lsl #8
00414d18: b        #0x414d34
00414d1a: ldr.w    r2, [sl, #2]
00414d1e: and      r3, r2, #0xff0000
00414d22: orr.w    r1, r3, r2, lsr #16
00414d26: and.w    r3, r2, r8
00414d2a: orr.w    r3, r3, r2, lsl #16
00414d2e: lsls     r3, r3, #8
00414d30: orr.w    r3, r3, r1, lsr #8
00414d34: add      r4, r3
00414d36: ldr      r3, [sp]
00414d38: adds     r3, r3, #1
00414d3a: uxtb     r2, r3
00414d3c: ldrb.w   r3, [r6, #0x34]
00414d40: str      r2, [sp]
00414d42: cmp      r2, r3
00414d44: blo.w    #0x414b5e
00414d48: ldr      r1, [pc, #0x10] ; =0042f9c4 'cam_drv_SMIApp_extract_config_data_blocks(ret_val: %u)'
00414d4a: ldr      r0, [pc, #0xc] ; =00437d30 .rdata:00437d30
00414d4c: movs     r2, #0
00414d4e: bl       #0x41f458
00414d52: movs     r0, #0
00414d54: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00414d58: ldrb     r0, [r6, #0x14]
00414d5a: lsls     r3, r0, #1
00414d5c: vst1.8   {d16[2]}, [r4], r2
00414d60: str      r0, [sp, #0x60]
00414d62: lsls     r3, r0, #1
00414d64: ldrsb.w  r0, [r4, #0x42]
00414d68: ldr      r5, [sp, #0x2e0]
00414d6a: lsls     r3, r0, #1
00414d6c: vld4.16  {d16, d17, d18, d19}, [r0], r2
00414d70: ldr      r6, [sp, #0xa0]
00414d72: lsls     r3, r0, #1
00414d74: vld4.16  {d0, d1, d2, d3}, [r8], r2
