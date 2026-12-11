0041a760: movs     r3, #0
0041a762: strb.w   r3, [sp, #0x1b]
0041a766: strb.w   r3, [sp, #0x1a]
0041a76a: strb.w   r3, [sp, #0x19]
0041a76e: ldrb.w   r3, [r4, r8]
0041a772: strb.w   r3, [sp, #0x18]
0041a776: ldr      r3, [sp, #0x18]
0041a778: uxtb     r1, r3
0041a77a: str      r1, [sp, #0x44]
0041a77c: strh.w   r1, [r6, #0x80]
0041a780: cmp      r1, #0
0041a782: beq      #0x41a81c
0041a784: add.w    lr, r6, sb
0041a788: sub.w    r2, lr, r6
0041a78c: movw     r3, #0xff82
0041a790: add      r3, r2
0041a792: movs     r2, #0
0041a794: strh.w   sb, [r6, #0xb6]
0041a798: strh.w   r3, [r6, #0x7e]
0041a79c: str.w    lr, [sp, #0x68]
0041a7a0: add.w    sb, sb, r1, lsl #3
0041a7a4: cbz      r1, #0x41a81c
0041a7a6: movs     r3, #0
0041a7a8: movs     r1, #0
0041a7aa: ldr      r7, [sp, #0x44]
0041a7ac: str      r1, [sp, #0x6c]
0041a7ae: strb.w   r3, [sp, #0xb]
0041a7b2: strb.w   r3, [sp, #0xa]
0041a7b6: strb.w   r3, [sp, #9]
0041a7ba: strb.w   r3, [sp, #0x1b]
0041a7be: strb.w   r3, [sp, #0x1a]
0041a7c2: strb.w   r3, [sp, #0x19]
0041a7c6: ldrb.w   r3, [sl, r8]
0041a7ca: add.w    sl, sl, #1
0041a7ce: add.w    r0, r6, sb
0041a7d2: strb.w   r3, [sp, #8]
0041a7d6: ldrb.w   r3, [sl, r8]
0041a7da: sub.w    r1, r0, r1, lsl #3
0041a7de: add.w    r4, lr, r2, lsl #3
0041a7e2: strb.w   r3, [sp, #0x18]
0041a7e6: ldr      r3, [sp, #0x18]
0041a7e8: sub.w    r1, r1, lr
0041a7ec: add.w    sl, sl, #1
0041a7f0: uxtb     r5, r3
0041a7f2: ldr      r3, [sp, #8]
0041a7f4: strh     r1, [r4]
0041a7f6: add.w    r1, sl, r8
0041a7fa: uxtb     r2, r3
0041a7fc: strh     r2, [r4, #2]
0041a7fe: mov      r2, r5
0041a800: strh     r5, [r4, #4]
0041a802: add      sb, r5
0041a804: bl       #0x401580
0041a808: ldrd     lr, r3, [sp, #0x68]
0041a80c: add      sl, r5
0041a80e: adds     r1, r3, #1
0041a810: uxtb     r2, r1
0041a812: mov      r1, r2
0041a814: str      r1, [sp, #0x6c]
0041a816: cmp      r2, r7
0041a818: blo      #0x41a7c6
0041a81a: ldr      r7, [sp, #0x1c]
0041a81c: ldr      r1, [pc, #0x48] ; =004329bc ' NVM parsing decoder_status: %u, total_data_size: % u'
0041a81e: ldr      r0, [pc, #0x44] ; =0043b3d8 .rdata:0043b3d8
