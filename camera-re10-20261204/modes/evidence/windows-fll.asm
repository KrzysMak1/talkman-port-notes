# owner PE VA=0x4128cc, file=0x11ccc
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
004129a0: .byte    0xf9, 0xde
004129a2: bl       #0x4010bc
004129a6: ldrh.w   r3, [r6, #0x9a]
004129aa: ldr.w    r1, [pc, #0x484] ; =0042db04 '  active output line length: %d '
004129ae: add      r3, r0
004129b0: ldr.w    r0, [pc, #0x478] ; =00438258 .rdata:00438258
004129b4: uxth     r4, r3
004129b6: mov      r2, r4
004129b8: bl       #0x41f458
004129bc: ldr      r5, [r6, #0x70]
004129be: mov      r0, r8
004129c0: mov      r1, r5
004129c2: cbnz     r0, #0x4129c6
004129c4: .byte    0xf9, 0xde
004129c6: bl       #0x4010bc
004129ca: movs     r3, #0x66
004129cc: mul      r2, r0, r3
004129d0: umull    r3, r1, r2, sl
004129d4: lsrs     r3, r1, #6
004129d6: mul      r2, r3, r4
004129da: ldr      r3, [pc, #0x3f0] ; =51eb851f 
004129dc: umull    r3, r1, r2, r3
004129e0: lsrs     r4, r1, #5
004129e2: ldr      r1, [r6, #0x6c]
004129e4: mov      r0, r5
004129e6: cbnz     r0, #0x4129ea
004129e8: .byte    0xf9, 0xde
004129ea: bl       #0x4010bc
004129ee: ldr      r5, [r7]
004129f0: mul      r4, r4, r0
004129f4: ldrh.w   r3, [r5, #0xd2]
004129f8: tst.w    r4, #1
004129fc: it       ne
004129fe: addne    r4, r4, #1
00412a00: cmp      r4, r3
00412a02: it       hi
00412a04: movhi    r4, r3
00412a06: ldrh.w   r3, [r6, #0x7e]
00412a0a: cmp      r4, r3
00412a0c: bls      #0x412a22
00412a0e: ldr.w    r1, [pc, #0x418] ; =0042db28 ' op_pix_clk_freq > max_pixel_rate_mpixelps, adjusting line length to %d'
00412a12: ldr.w    r0, [pc, #0x410] ; =00439858 .rdata:00439858
00412a16: mov      r2, r4
00412a18: bl       #0x41f458
00412a1c: strh.w   r4, [r6, #0x7e]
00412a20: ldr      r5, [r7]
00412a22: ldr      r2, [r6, #0x6c]
00412a24: ldrh.w   r4, [r5, #0xd4]
00412a28: ldrh.w   r8, [r6, #0x7e]
00412a2c: umull    r3, r1, r2, sl
00412a30: lsr.w    sl, r1, #6
00412a34: mul      r1, r4, r8
00412a38: mov      r0, sl
00412a3a: cbnz     r0, #0x412a3e
00412a3c: .byte    0xf9, 0xde
00412a3e: bl       #0x4010bc
00412a42: mov      lr, r0
00412a44: cmp      lr, sb
00412a46: bhs      #0x412a7c
00412a48: ldrh.w   r2, [r5, #0x164]
00412a4c: movw     r3, #0x21ac
00412a50: cmp      r2, r3
00412a52: beq      #0x412a7c
00412a54: movw     r3, #0x22f
00412a58: cmp      r2, r3
00412a5a: beq      #0x412a7c
00412a5c: mul      r1, sl, sb
00412a60: mov      r0, r8
00412a62: cbnz     r0, #0x412a66
00412a64: .byte    0xf9, 0xde
00412a66: bl       #0x4010bc
00412a6a: ldrh.w   r3, [r6, #0x9c]
00412a6e: ldr      r1, [pc, #0x3b0] ; =0042db70 '  Min frame blank: %u lines (%u us) comes from client limits'
00412a70: add      r3, r0
00412a72: adds     r3, r3, #1
00412a74: ldr      r0, [pc, #0x3a4] ; =00437244 .rdata:00437244
00412a76: uxth     r4, r3
00412a78: mov      r3, sb
00412a7a: b        #0x412a82
00412a7c: ldr      r1, [pc, #0x398] ; =0042dbb0 '  Min frame blank: %u lines (%u us) comes from sensor limits'
00412a7e: ldr      r0, [pc, #0x394] ; =00439738 .rdata:00439738
00412a80: mov      r3, lr
00412a82: mov      r2, r4
00412a84: bl       #0x41f458
00412a88: ldrb.w   r3, [r6, #0x99]
00412a8c: ldrh     r1, [r6, #2]
00412a8e: and      r2, r3, #0xf
00412a92: ldrb.w   r3, [r6, #0x98]
00412a96: and      r3, r3, #0xf
00412a9a: mul      r0, r2, r3
00412a9e: cbnz     r0, #0x412aa2
00412aa0: .byte    0xf9, 0xde
00412aa2: bl       #0x401224
00412aa6: adds     r3, r0, r4
00412aa8: uxth.w   r8, r3
00412aac: ldr      r3, [r7]
00412aae: ldr      r1, [pc, #0x360] ; =0042dbf0 '  Minimum frame length with this output mode: %u'
00412ab0: ldr      r0, [pc, #0x358] ; =00438108 .rdata:00438108
00412ab2: ldrh.w   r3, [r3, #0xcc]
00412ab6: cmp      r8, r3
00412ab8: it       lo
00412aba: movlo    r8, r3
00412abc: mov      r2, r8
00412abe: bl       #0x41f458
00412ac2: ldr      r3, [r6, #0x6c]
00412ac4: mov.w    sl, #0x3e8
00412ac8: ldrh.w   r0, [r6, #0x92]
00412acc: mul      r1, r3, sl
00412ad0: cbnz     r0, #0x412ad4
00412ad2: .byte    0xf9, 0xde
00412ad4: bl       #0x4010bc
00412ad8: mov      r3, r0
00412ada: movs     r2, #0x64
00412adc: ldrh.w   r0, [r6, #0x7e]
00412ae0: mul      r1, r3, r2
00412ae4: cbnz     r0, #0x412ae8
00412ae6: .byte    0xf9, 0xde
00412ae8: bl       #0x4010bc
00412aec: ldr      r1, [pc, #0x318] ; =0042dc24 '  Required frame length to get wanted FPS: %u'
00412aee: mov      r5, r0
00412af0: ldr      r0, [pc, #0x310] ; =00439838 .rdata:00439838
00412af2: mov      r2, r5
00412af4: bl       #0x41f458
00412af8: movw     sb, #0x4541
00412afc: cmp      r5, r8
00412afe: bhs      #0x412b16
00412b00: ldr      r1, [pc, #0x2fc] ; =0042dc58 '  Warning! %u < %u. Setting frame rate to fastest value that can be reached (%u lines).'
00412b02: ldr      r0, [pc, #0x2f8] ; =00437494 .rdata:00437494
00412b04: mov      r3, r8
00412b06: mov      r2, r5
00412b08: str.w    r8, [sp]
00412b0c: bl       #0x41f458
00412b10: strh.w   r8, [r6, #0x8a]
00412b14: b        #0x412bc0
00412b16: ldr      r4, [r7]
00412b18: ldrh.w   r2, [r4, #0xce]
00412b1c: cmp      r5, r2
00412b1e: bls      #0x412bc4
00412b20: ldrb.w   r3, [r4, #0x16d]
00412b24: cmp      r3, #0x10
00412b26: bne      #0x412b46
00412b28: ldrh.w   r3, [r4, #0x164]
00412b2c: cmp      r3, sb
00412b2e: bne      #0x412b46
00412b30: ldr      r3, [pc, #0x2c4] ; =00460d98 .data:00460d98
00412b32: ldr      r3, [r3]
00412b34: cmp      r3, #1
00412b36: bne      #0x412b46
00412b38: ldr      r1, [pc, #0x2b8] ; =0042dcb0 '  Long exposure mode'
00412b3a: ldr      r0, [pc, #0x2b4] ; =00438b48 .rdata:00438b48
00412b3c: strh.w   r2, [r6, #0x8a]
00412b40: bl       #0x41f458
00412b44: b        #0x412bc0
00412b46: ldrh.w   r3, [r4, #0xd2]
00412b4a: ldr      r1, [pc, #0x2a0] ; =0042dcc8 '  Warning! %u > %u. Setting line length to max value that can be reached (%u pixels).'
00412b4c: ldr      r0, [pc, #0x298] ; =00439678 .rdata:00439678
00412b4e: str      r3, [sp]
00412b50: mov      r3, r2
00412b52: mov      r2, r5
00412b54: bl       #0x41f458
00412b58: ldr      r5, [r7]
00412b5a: ldr      r3, [r6, #0x6c]
00412b5c: ldrh.w   r0, [r6, #0x92]
00412b60: ldrh.w   r4, [r5, #0xd2]
00412b64: mul      r1, r3, sl
00412b68: strh.w   r4, [r6, #0x7e]
00412b6c: cbnz     r0, #0x412b70
00412b6e: .byte    0xf9, 0xde
00412b70: bl       #0x4010bc
00412b74: movs     r3, #0x64
00412b76: mul      r1, r0, r3
00412b7a: mov      r0, r4
00412b7c: cbnz     r0, #0x412b80
00412b7e: .byte    0xf9, 0xde
00412b80: bl       #0x4010bc
00412b84: ldrh.w   r3, [r5, #0xce]
00412b88: mov      r4, r0
00412b8a: mov      r2, r0
00412b8c: cmp      r4, r3
00412b8e: bls      #0x412bb4
00412b90: ldr      r1, [pc, #0x250] ; =0042dd20 '  Warning! %u > %u. Setting frame length to max value that can be reached (%u lines).'
00412b92: ldr      r0, [pc, #0x24c] ; =00438da8 .rdata:00438da8
00412b94: str      r3, [sp]
00412b96: bl       #0x41f458
00412b9a: ldr      r4, [r7]
00412b9c: ldrh.w   r2, [r4, #0xce]
00412ba0: strh.w   r2, [r6, #0x8a]
00412ba4: ldrb.w   r3, [r4, #0x16d]
00412ba8: cmp      r3, #0x10
00412baa: bne      #0x412bec
00412bac: ldrh.w   r3, [r4, #0x164]
00412bb0: cmp      r3, sb
00412bb2: b        #0x412be0
00412bb4: ldr      r1, [pc, #0x224] ; =0042dd78 '  Required frame length to get wanted FPS: %u, after line length changed to max'
00412bb6: ldr      r0, [pc, #0x220] ; =004399e8 .rdata:004399e8
00412bb8: bl       #0x41f458
00412bbc: strh.w   r4, [r6, #0x8a]
00412bc0: ldr      r4, [r7]
00412bc2: b        #0x412bec
00412bc4: uxth     r2, r5
00412bc6: strh.w   r2, [r6, #0x8a]
00412bca: ldrb.w   r3, [r4, #0x16d]
00412bce: cmp      r3, #0x10
00412bd0: bne      #0x412bec
00412bd2: ldrh.w   r3, [r4, #0x164]
00412bd6: cmp      r3, sb
00412bd8: bne      #0x412bec
00412bda: ldrh.w   r3, [r4, #0xce]
00412bde: cmp      r2, r3
00412be0: bne      #0x412bec
00412be2: movw     r3, #0xffff
00412be6: add      r3, r2
00412be8: strh.w   r3, [r6, #0x8a]
00412bec: ldrh.w   r3, [r6, #0x8a]
00412bf0: cmp      r8, r3
00412bf2: bhs      #0x412c24
00412bf4: ldr      r3, [r6, #0x6c]
00412bf6: ldrh.w   r0, [r6, #0x92]
00412bfa: mul      r1, r3, sl
00412bfe: cbnz     r0, #0x412c02
00412c00: .byte    0xf9, 0xde
00412c02: bl       #0x4010bc
00412c06: movs     r3, #0x64
00412c08: mul      r1, r0, r3
00412c0c: mov      r0, r8
00412c0e: cbnz     r0, #0x412c12
00412c10: .byte    0xf9, 0xde
00412c12: bl       #0x4010bc
00412c16: ldrh.w   r3, [r4, #0xd2]
00412c1a: cmp      r0, r3
00412c1c: bhi      #0x412c28
00412c1e: strh.w   r0, [r6, #0x80]
00412c22: b        #0x412c2c
00412c24: ldrh.w   r3, [r6, #0x7c]
00412c28: strh.w   r3, [r6, #0x80]
00412c2c: ldr      r3, [r6, #0x6c]
00412c2e: ldrh.w   r0, [r6, #0x8a]
00412c32: mul      r1, r3, sl
00412c36: cbnz     r0, #0x412c3a
00412c38: .byte    0xf9, 0xde
00412c3a: bl       #0x4010bc
00412c3e: mov      r3, r0
00412c40: movs     r2, #0x64
00412c42: ldrh.w   r0, [r6, #0x7e]
00412c46: mul      r1, r3, r2
00412c4a: cbnz     r0, #0x412c4e
00412c4c: .byte    0xf9, 0xde
00412c4e: bl       #0x4010bc
00412c52: ldr      r1, [pc, #0x180] ; =0042ddc8 '  Actual frame rate x100: %d fps'
00412c54: uxth     r2, r0
00412c56: ldr      r0, [pc, #0x178] ; =00437834 .rdata:00437834
00412c58: strh.w   r2, [r6, #0x92]
00412c5c: bl       #0x41f458
00412c60: ldr      r2, [r6, #0x70]
00412c62: ldr      r0, [pc, #0x168] ; =51eb851f 
00412c64: umull    r3, r1, r2, r0
00412c68: ldr      r5, [r6, #0x6c]
00412c6a: lsrs     r4, r1, #5
00412c6c: ldrh.w   r1, [r6, #0x7e]
00412c70: umull    r3, r2, r5, r0
00412c74: mul      r1, r1, r4
00412c78: lsrs     r0, r2, #5
00412c7a: cbnz     r0, #0x412c7e
00412c7c: .byte    0xf9, 0xde
00412c7e: bl       #0x4010bc
00412c82: uxth     r2, r0
00412c84: movw     r3, #0x2710
00412c88: mul      r1, r2, r3
00412c8c: mov      r0, r4
00412c8e: strh.w   r2, [r6, #0x82]
00412c92: cbnz     r0, #0x412c96
00412c94: .byte    0xf9, 0xde
00412c96: bl       #0x4010bc
00412c9a: ldr      r3, [pc, #0x12c] ; =10624dd3 
00412c9c: str      r0, [r6, #0x74]
00412c9e: umull    r3, r8, r5, r3
00412ca2: ldr      r4, [r7]
00412ca4: ldrh.w   r2, [r6, #0x7e]
00412ca8: lsr.w    r0, r8, #6
00412cac: ldrh.w   r1, [r4, #0x42]
00412cb0: ldrh.w   r3, [r4, #0x46]
00412cb4: mla      r1, r1, r2, r3
00412cb8: cbnz     r0, #0x412cbc
00412cba: .byte    0xf9, 0xde
00412cbc: bl       #0x4010bc
00412cc0: strh.w   r0, [r6, #0x84]
00412cc4: ldr      r3, [r4, #0x3c]
00412cc6: lsr.w    r0, r8, #6
00412cca: cbnz     r3, #0x412d16
00412ccc: ldrh.w   r2, [r4, #0x40]
00412cd0: ldrh.w   r3, [r6, #0x7e]
00412cd4: mul      r1, r2, r3
00412cd8: cbnz     r0, #0x412cdc
00412cda: .byte    0xf9, 0xde
00412cdc: bl       #0x4010bc
00412ce0: str      r0, [r6, #0x2c]
00412ce2: ldrh.w   r2, [r4, #0xce]
00412ce6: ldrh.w   r3, [r4, #0x42]
00412cea: lsr.w    r0, r8, #6
00412cee: subs     r2, r2, r3
00412cf0: ldrh.w   r3, [r4, #0xd2]
00412cf4: mul      r1, r2, r3
00412cf8: cbnz     r0, #0x412cfc
00412cfa: .byte    0xf9, 0xde
00412cfc: bl       #0x4010bc
00412d00: ldrh.w   r1, [r6, #0x7e]
00412d04: str      r0, [r6, #0x30]
00412d06: lsr.w    r0, r8, #6
00412d0a: cbnz     r0, #0x412d0e
00412d0c: .byte    0xf9, 0xde
00412d0e: bl       #0x4010bc
00412d12: str      r0, [r6, #0x38]
00412d14: b        #0x412d54
00412d16: ldrh.w   r1, [r4, #0x40]
00412d1a: ldrh.w   r2, [r6, #0x7e]
00412d1e: ldrh.w   r3, [r4, #0x44]
00412d22: mla      r1, r1, r2, r3
00412d26: cbnz     r0, #0x412d2a
00412d28: .byte    0xf9, 0xde
00412d2a: bl       #0x4010bc
00412d2e: str      r0, [r6, #0x2c]
00412d30: ldrh.w   r2, [r4, #0xce]
00412d34: ldrh.w   r3, [r4, #0x42]
00412d38: lsr.w    r0, r8, #6
00412d3c: subs     r2, r2, r3
00412d3e: ldrh.w   r3, [r4, #0xd2]
00412d42: mul      r1, r2, r3
00412d46: cbnz     r0, #0x412d4a
00412d48: .byte    0xf9, 0xde
00412d4a: bl       #0x4010bc
00412d4e: movs     r3, #1
00412d50: str      r3, [r6, #0x38]
00412d52: str      r0, [r6, #0x30]
00412d54: ldr      r3, [r6, #0x30]
00412d56: ldr      r2, [pc, #0x6c] ; =00989680 
00412d58: cmp      r3, r2
00412d5a: bls      #0x412d5e
00412d5c: str      r2, [r6, #0x30]
00412d5e: ldr      r3, [r6, #0x30]
00412d60: str      r3, [r6, #0x34]
00412d62: ldrb.w   r3, [r4, #0x16d]
00412d66: cmp      r3, #0x10
00412d68: bne      #0x412d76
00412d6a: ldrh.w   r3, [r4, #0x164]
00412d6e: cmp      r3, sb
00412d70: bne      #0x412d76
00412d72: ldr      r3, [pc, #0x4c] ; =003d0900 
00412d74: str      r3, [r6, #0x30]
00412d76: ldr      r2, [r6, #0x2c]
00412d78: ldr      r1, [pc, #0x40] ; =0042ddec '  Exposure time min:  %lu us'
00412d7a: ldr      r0, [pc, #0x3c] ; =00439d18 .rdata:00439d18
00412d7c: bl       #0x41f458
00412d80: ldr      r2, [r6, #0x30]
00412d82: ldr      r1, [pc, #0x30] ; =0042de0c '  Exposure time max:  %lu us'
00412d84: ldr      r0, [pc, #0x28] ; =00437b64 .rdata:00437b64
00412d86: bl       #0x41f458
00412d8a: ldr      r2, [r6, #0x38]
00412d8c: ldr      r1, [pc, #0x1c] ; =0042de2c '  Exposure time step: %lu us'
00412d8e: ldr      r0, [pc, #0x18] ; =00439548 .rdata:00439548
00412d90: bl       #0x41f458
00412d94: ldr      r1, [pc, #0xc] ; =0042de4c '<- cam_drv_SMIApp_calculate_frame_rate_parameters'
00412d96: ldr      r0, [pc, #8] ; =00439898 .rdata:00439898
00412d98: bl       #0x41f458
00412d9c: .byte    0xbd, 0xe8
