0041a1c8: ldrb     r3, [r1, #1]
0041a1ca: ldr.w    r0, [pc, #0x6dc] ; =0043b228 .rdata:0043b228
0041a1ce: orr.w    r2, r3, r2, lsl #8
0041a1d2: ldrb     r3, [r1, #2]
0041a1d4: ldr.w    r1, [pc, #0x6cc] ; =0043295c 'NVM parsing binary_addr: %u'
0041a1d8: orr.w    r2, r3, r2, lsl #8
0041a1dc: rsb.w    r3, sl, #0xc
0041a1e0: lsr.w    r4, r2, r3
0041a1e4: bfc      r4, #0xc, #0x14
0041a1e8: mov      r2, r4
0041a1ea: bl       #0x41f458
0041a1ee: ldr      r3, [sp, #0x20]
0041a1f0: add.w    sl, r4, #1
0041a1f4: cmp      sl, r3
0041a1f6: bls.w    #0x41a760
0041a1fa: ldr.w    r1, [pc, #0x6a4] ; =00432978 ' NVM parsing ERROR: CAM_DRV_NVM_BINARY_ADDR_NG(%u), binary_addr: %u'
0041a1fe: ldr.w    r0, [pc, #0x69c] ; =0043b2f8 .rdata:0043b2f8
0041a202: mov.w    r2, #0x40000
0041a206: mov      r3, r4
0041a208: orrs     r7, r2
0041a20a: bl       #0x41f458
0041a20e: b        #0x41a81c
0041a210: ldr.w    r1, [pc, #0x684] ; =00432820 ' NVM parsing pedestal_addr: %u'
0041a214: ldr.w    r0, [pc, #0x67c] ; =0043b0c8 .rdata:0043b0c8
0041a218: mov      r2, r4
0041a21a: bl       #0x41f458
0041a21e: movs     r3, #0
0041a220: strb.w   r3, [sp, #0xb]
0041a224: strb.w   r3, [sp, #0xa]
0041a228: strb.w   r3, [sp, #9]
0041a22c: ldrb.w   r3, [r8, r4]
0041a230: ldr.w    r1, [pc, #0x65c] ; =00432840 ' NVM parsing spatial_pedestal_data.number_of_tables: %u'
0041a234: ldr.w    r0, [pc, #0x654] ; =0043b408 .rdata:0043b408
0041a238: strb.w   r3, [sp, #8]
0041a23c: ldr      r3, [sp, #8]
0041a23e: uxtb     r2, r3
0041a240: strb.w   r2, [r6, #0x7c]
0041a244: bl       #0x41f458
0041a248: ldrb.w   r2, [r6, #0x7c]
0041a24c: cmp      r2, #0xf
0041a24e: bls      #0x41a268
0041a250: ldr.w    r1, [pc, #0x634] ; =00432878 'ERROR: total pedestal table number %d is over 15, no tables decoded !!!'
0041a254: ldr.w    r0, [pc, #0x62c] ; =0043b138 .rdata:0043b138
0041a258: orr      r7, r7, #0x20000
0041a25c: str      r7, [sp, #0x1c]
0041a25e: bl       #0x41f458
0041a262: movs     r3, #0
0041a264: strb.w   r3, [r6, #0x7c]
0041a268: add.w    r1, r6, sb
0041a26c: subs     r2, r1, r6
0041a26e: movw     r3, #0xff86
0041a272: add      r3, r2
0041a274: ldrb.w   r2, [r6, #0x7c]
0041a278: strh.w   r3, [r6, #0x7a]
0041a27c: strh.w   sb, [r6, #0xb2]
0041a280: add.w    r3, r2, r2, lsl #1
0041a284: add.w    sb, sb, r3, lsl #3
0041a288: movs     r0, #0
0041a28a: strd     sb, r1, [sp, #0xc]
0041a28e: cmp      r2, #0
0041a290: beq.w    #0x41a40e
0041a294: movs     r2, #0
0041a296: add.w    lr, sp, #0x90
0041a29a: ldr      r3, [sp, #0x20]
0041a29c: add.w    r4, sl, #2
0041a2a0: cmp      r4, r3
0041a2a2: bhi.w    #0x41a3f0
0041a2a6: strb.w   r2, [sp, #0xb]
0041a2aa: movs     r3, #0
0041a2ac: add.w    r2, r8, sl
0041a2b0: strb.w   r3, [sp, #0xa]
0041a2b4: ldrb     r3, [r2]
0041a2b6: movs     r6, #1
0041a2b8: movs     r5, #7
0041a2ba: strb.w   r3, [sp, #9]
0041a2be: ldrb     r3, [r2, #1]
0041a2c0: mov      sl, r4
0041a2c2: strb.w   r3, [sp, #8]
0041a2c6: ldr      r2, [sp, #8]
0041a2c8: add.w    r3, r0, r0, lsl #1
0041a2cc: add.w    r1, r1, r3, lsl #3
0041a2d0: and.w    r3, r2, r6
0041a2d4: strb     r3, [r1, #0xa]
0041a2d6: and.w    r3, r5, r2, lsr #1
0041a2da: adds     r3, r3, #1
0041a2dc: strb     r3, [r1, #0xb]
0041a2de: and.w    r3, r5, r2, lsr #4
0041a2e2: adds     r3, r3, #1
0041a2e4: strb     r3, [r1, #0xc]
0041a2e6: movs     r3, #0xf
0041a2e8: and.w    r3, r3, r2, lsr #8
0041a2ec: adds     r3, r3, #1
0041a2ee: strb     r3, [r1, #0xe]
0041a2f0: and.w    r3, r6, r2, lsr #7
0041a2f4: add      r2, sp, #0x80
0041a2f6: strb     r3, [r0, r2]
0041a2f8: ldr      r3, [sp, #0x30]
0041a2fa: cmp      r3, #0x40
0041a2fc: bls      #0x41a33c
0041a2fe: movs     r3, #0
0041a300: add.w    r2, r8, r4
0041a304: strb.w   r3, [sp, #0x2f]
0041a308: strb.w   r3, [sp, #0x2e]
0041a30c: ldrb     r3, [r2]
0041a30e: add.w    sl, sl, #3
0041a312: strb.w   r3, [sp, #0x2d]
0041a316: ldrb     r3, [r2, #1]
0041a318: strb.w   r3, [sp, #0x2c]
0041a31c: ldr      r3, [sp, #0x2c]
0041a31e: strh     r3, [r1, #8]
0041a320: adds     r3, r4, #2
0041a322: ldrb.w   r3, [r3, r8]
0041a326: movs     r2, #0
0041a328: strb.w   r2, [sp, #0x43]
0041a32c: strb.w   r3, [sp, #0x40]
0041a330: strb.w   r2, [sp, #0x42]
0041a334: strb.w   r2, [sp, #0x41]
