006570c8: interface 00402460, slot 0xf (at 0065717c)
00653790: interface 00402498, slot 0x4 (at 006537bc)
00653690: interface 00402498, slot 0x5 (at 006536b4)
Function 00738aa8, 0x264 bytes
00738aa8: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
00738aac: addw     fp, sp, #0x18
00738ab0: mov      r8, r1
00738ab2: mov      r5, r0
00738ab4: ldr      r1, [pc, #0x138] ; =005eebc8 .data:005eebc8
00738ab6: bl       #0x7d8a54
00738aba: ldr      r0, [pc, #0x138] ; =005ecb94 .data:005ecb94
00738abc: ldr      r4, [r0]
00738abe: ldr      r1, [pc, #0x130] ; =005eebc8 .data:005eebc8
00738ac0: bl       #0x7d8a54
00738ac4: ldr      r0, [pc, #0x12c] ; =005ecb94 .data:005ecb94
00738ac6: ldr      r1, [r0, #4]
00738ac8: ldrb     r3, [r4]
00738aca: ldr      r2, [pc, #0x12c] ; =0060f504 .data:0060f504
00738acc: mov      r0, r4
00738ace: bl       #0x6a91dc
00738ad2: ldr      r0, [pc, #0x128] ; =0047bb80 .rdata:0047bb80
00738ad4: mov.w    r3, #7
00738ad8: mov      r2, r8
00738ada: mov      r1, r5
00738adc: bl       #0x6ab30c
00738ae0: ldr      r4, [r5, #0x58]
00738ae2: ldr      r0, [pc, #0x11c] ; =00450810 .rdata:00450810
00738ae4: bl       #0x7d8a60
00738ae8: mov      r6, r0
00738aea: ldr      r2, [pc, #0x118] ; =006ee691 .text:006ee691
00738aec: mov      r1, r4
00738aee: bl       #0x7d8a6c
00738af2: ldr      r1, [pc, #0x114] ; =0072268d .text:0072268d
00738af4: mov      r0, r4
00738af6: bl       #0x7d9a3c
00738afa: mov      r4, r0
00738afc: ldr      r0, [pc, #0x10c] ; =0040eaa8 .rdata:0040eaa8
00738afe: bl       #0x7d8a60
00738b02: mov      r7, r0
00738b04: ldr      r2, [pc, #0x108] ; =0073544d .text:0073544d
00738b06: mov      r1, r5
00738b08: bl       #0x7d8a6c
00738b0c: cmp      r4, #0
00738b0e: beq.w    #0x738ce8
00738b12: mov      r0, r4
00738b14: bl       #0x7d9a48
00738b18: cbz      r0, #0x738b32
00738b1a: ldr      r1, [pc, #0xf8] ; =005eb8c8 .data:005eb8c8
00738b1c: ldr      r1, [r1]
00738b1e: bl       #0x7d8e6c
00738b22: cbnz     r0, #0x738b32
00738b24: ldr      r0, [pc, #0xf0] ; =0047d304 .rdata:0047d304
00738b26: mov      r3, r7
00738b28: mov      r2, r4
00738b2a: mov      r1, r6
00738b2c: bl       #0x7d9a54
00738b30: b        #0x738b3e
00738b32: ldr      r0, [pc, #0xe8] ; =0047d30c .rdata:0047d30c
00738b34: mov      r3, r7
00738b36: mov      r2, r4
00738b38: mov      r1, r6
00738b3a: bl       #0x7d9a60
00738b3e: ldr      r4, [r5, #0x58]
00738b40: ldr      r0, [pc, #0xbc] ; =00450810 .rdata:00450810
00738b42: bl       #0x7d8a60
00738b46: mov      r6, r0
00738b48: ldr      r2, [pc, #0xd4] ; =006ee42d .text:006ee42d
00738b4a: mov      r1, r4
00738b4c: bl       #0x7d8a6c
00738b50: ldr      r1, [pc, #0xd0] ; =006ee40d .text:006ee40d
00738b52: mov      r0, r4
00738b54: bl       #0x7d9a3c
00738b58: mov      r4, r0
00738b5a: ldr      r0, [pc, #0xb0] ; =0040eaa8 .rdata:0040eaa8
00738b5c: bl       #0x7d8a60
00738b60: mov      r7, r0
00738b62: ldr      r2, [pc, #0xc4] ; =007353a1 .text:007353a1
00738b64: mov      r1, r5
00738b66: bl       #0x7d8a6c
00738b6a: cmp      r4, #0
00738b6c: beq.w    #0x738cf0
00738b70: mov      r0, r4
00738b72: bl       #0x7d9a48
00738b76: cbz      r0, #0x738b90
00738b78: ldr      r1, [pc, #0x98] ; =005eb8c8 .data:005eb8c8
00738b7a: ldr      r1, [r1]
00738b7c: bl       #0x7d8e6c
00738b80: cbnz     r0, #0x738b90
00738b82: ldr      r0, [pc, #0x94] ; =0047d304 .rdata:0047d304
00738b84: mov      r3, r7
00738b86: mov      r2, r4
00738b88: mov      r1, r6
00738b8a: bl       #0x7d9a54
00738b8e: b        #0x738b9c
00738b90: ldr      r0, [pc, #0x88] ; =0047d30c .rdata:0047d30c
00738b92: mov      r3, r7
00738b94: mov      r2, r4
00738b96: mov      r1, r6
00738b98: bl       #0x7d9a60
00738b9c: ldr      r4, [r5, #0x58]
00738b9e: ldr      r0, [pc, #0x8c] ; =004508a0 .rdata:004508a0
00738ba0: bl       #0x7d8a60
00738ba4: mov      r6, r0
00738ba6: ldr      r2, [pc, #0x88] ; =006ee48d .text:006ee48d
00738ba8: mov      r1, r4
00738baa: bl       #0x7d8a6c
00738bae: ldr      r1, [pc, #0x84] ; =006ee46d .text:006ee46d
00738bb0: mov      r0, r4
00738bb2: bl       #0x7d9a3c
00738bb6: mov      r4, r0
00738bb8: ldr      r0, [pc, #0x7c] ; =0040ebc0 .rdata:0040ebc0
00738bba: bl       #0x7d8a60
00738bbe: mov      r7, r0
00738bc0: ldr      r2, [pc, #0x78] ; =007353e5 .text:007353e5
00738bc2: mov      r1, r5
00738bc4: bl       #0x7d8a6c
00738bc8: cmp      r4, #0
00738bca: beq.w    #0x738cf8
00738bce: mov      r0, r4
00738bd0: bl       #0x7d9a48
00738bd4: cbz      r0, #0x738c44
00738bd6: ldr      r1, [pc, #0x3c] ; =005eb8c8 .data:005eb8c8
00738bd8: ldr      r1, [r1]
00738bda: bl       #0x7d8e6c
00738bde: cbnz     r0, #0x738c44
00738be0: ldr      r0, [pc, #0x5c] ; =0047d7f4 .rdata:0047d7f4
00738be2: mov      r3, r7
00738be4: mov      r2, r4
00738be6: mov      r1, r6
00738be8: bl       #0x7d9a54
00738bec: b        #0x738c50
00738bee: movs     r0, r0
00738bf0: rsb      r0, r8, lr, lsr #1
00738bf4: ldm      r3!, {r2, r4, r7}
00738bf6: lsls     r6, r3, #1
00738bf8: add.w    r0, r4, #0xe00000
00738bfc: cbnz     r0, #0x738c60
00738bfe: lsls     r7, r0, #1
00738c00: lsrs     r0, r2, #0x20
00738c02: lsls     r5, r0, #1
00738c04: b        #0x73892a
00738c06: lsls     r6, r5, #1
00738c08: movs     r6, #0x8d
00738c0a: lsls     r2, r6, #1
Function 007307f4, 0x27c bytes
007307f4: push.w   {r4, r5, r6, fp, lr}
007307f8: addw     fp, sp, #0xc
007307fc: sub      sp, #0x2c
007307fe: mov      r6, r0
00730800: ldr      r0, [r6, #4]
00730802: ldrb     r3, [r0]
00730804: ldr.w    ip, [pc, #0x1cc] ; =006570b8 .data:006570b8
00730808: ldr.w    lr, [ip]
0073080c: blx      lr
0073080e: ldrb     r3, [r0]
00730810: ldr.w    ip, [pc, #0x1c4] ; =00653788 .data:00653788
00730814: ldr.w    lr, [ip]
00730818: blx      lr
0073081a: cmp.w    r0, #0xf00
0073081e: beq      #0x73087e
00730820: ldr      r0, [r6, #4]
00730822: ldrb     r3, [r0]
00730824: ldr.w    ip, [pc, #0x1b4] ; =006570c0 .data:006570c0
00730828: ldr.w    lr, [ip]
0073082c: blx      lr
0073082e: ldrb     r3, [r0]
00730830: ldr.w    ip, [pc, #0x1ac] ; =00653688 .data:00653688
00730834: ldr.w    lr, [ip]
00730838: blx      lr
0073083a: cmp.w    r0, #0x870
0073083e: beq      #0x73087e
00730840: ldrb.w   r3, [r6, #0x44]
00730844: cbnz     r3, #0x730862
00730846: ldr      r1, [pc, #0x19c] ; =004088a8 .rdata:004088a8
00730848: ldr      r0, [pc, #0x19c] ; =0060e428 .data:0060e428
0073084a: bl       #0x7d8a78
0073084e: mov      r1, r0
00730850: ldr      r0, [pc, #0x198] ; =0047d58c .rdata:0047d58c
00730852: mov.w    r3, #9
00730856: mov.w    r2, #2
0073085a: bl       #0x6bb34c
0073085e: mov      r5, r0
00730860: b        #0x730a4e
00730862: ldr      r1, [pc, #0x180] ; =004088a8 .rdata:004088a8
00730864: ldr      r0, [pc, #0x180] ; =0060e428 .data:0060e428
00730866: bl       #0x7d8a78
0073086a: mov      r1, r0
0073086c: ldr      r0, [pc, #0x17c] ; =0047d58c .rdata:0047d58c
0073086e: mov.w    r3, #9
00730872: mov.w    r2, #0
00730876: bl       #0x6bb34c
0073087a: mov      r5, r0
0073087c: b        #0x730a4e
0073087e: ldr      r1, [pc, #0x164] ; =004088a8 .rdata:004088a8
00730880: ldr      r0, [pc, #0x164] ; =0060e428 .data:0060e428
00730882: bl       #0x7d8a78
00730886: mov      r1, r0
00730888: ldr      r0, [pc, #0x160] ; =0047d58c .rdata:0047d58c
0073088a: mov.w    r3, #9
0073088e: mov.w    r2, #1
00730892: bl       #0x6bb34c
00730896: mov      r5, r0
00730898: ldrb     r3, [r0]
0073089a: mov.w    r2, #9
0073089e: mov      r1, r0
007308a0: ldr      r0, [pc, #0x14c] ; =0047d598 .rdata:0047d598
007308a2: bl       #0x6a4d64
007308a6: mov      r4, r0
007308a8: ldr      r0, [r6, #4]
007308aa: ldrb     r3, [r0]
007308ac: ldr.w    ip, [pc, #0x144] ; =006570c8 .data:006570c8
007308b0: ldr.w    lr, [ip]
007308b4: blx      lr
007308b6: ldrb     r3, [r0]
007308b8: ldr.w    ip, [pc, #0x13c] ; =00653790 .data:00653790
007308bc: ldr.w    lr, [ip]
007308c0: blx      lr
007308c2: mov      r2, r0
007308c4: ldrb     r3, [r4]
007308c6: mov.w    r3, #8
007308ca: mov      r1, r4
007308cc: ldr      r0, [pc, #0x12c] ; =0047d5a4 .rdata:0047d5a4
007308ce: bl       #0x6a613c
007308d2: mov.w    r2, #9
007308d6: mov      r1, r5
007308d8: ldr      r0, [pc, #0x114] ; =0047d598 .rdata:0047d598
007308da: bl       #0x6a4d64
007308de: mov      r4, r0
007308e0: ldr      r0, [r6, #4]
007308e2: ldrb     r3, [r0]
007308e4: ldr.w    ip, [pc, #0x118] ; =006570d0 .data:006570d0
007308e8: ldr.w    lr, [ip]
007308ec: blx      lr
007308ee: ldrb     r3, [r0]
007308f0: ldr.w    ip, [pc, #0x110] ; =00653690 .data:00653690
007308f4: ldr.w    lr, [ip]
007308f8: blx      lr
007308fa: mov      r2, r0
007308fc: ldrb     r3, [r4]
007308fe: mov.w    r3, #0xa
00730902: mov      r1, r4
00730904: ldr      r0, [pc, #0xf4] ; =0047d5a4 .rdata:0047d5a4
00730906: bl       #0x6a613c
0073090a: mov.w    r2, #9
0073090e: mov      r1, r5
00730910: ldr      r0, [pc, #0xdc] ; =0047d598 .rdata:0047d598
00730912: bl       #0x6a4d64
00730916: ldrb     r3, [r0]
00730918: mov.w    r2, #0xc
0073091c: mov      r1, r0
0073091e: ldr      r0, [pc, #0xe8] ; =0047cd80 .rdata:0047cd80
00730920: bl       #0x6a4d64
00730924: mov      r4, r0
00730926: ldr      r0, [r6, #4]
00730928: ldrb     r3, [r0]
0073092a: ldr.w    ip, [pc, #0xe0] ; =006570d8 .data:006570d8
0073092e: ldr.w    lr, [ip]
00730932: blx      lr
00730934: mov      r1, sp
00730936: ldrb     r3, [r0]
00730938: ldr.w    ip, [pc, #0xd4] ; =00653880 .data:00653880
0073093c: ldr.w    lr, [ip]
00730940: blx      lr
00730942: ldrb     r3, [r4]
00730944: mov.w    r3, #8
00730948: ldr      r2, [sp, #8]
0073094a: mov      r1, r4
0073094c: ldr      r0, [pc, #0xc4] ; =0047d5ac .rdata:0047d5ac
0073094e: bl       #0x6a613c
00730952: mov.w    r2, #9
00730956: mov      r1, r5
00730958: ldr      r0, [pc, #0x94] ; =0047d598 .rdata:0047d598
0073095a: bl       #0x6a4d64
0073095e: ldrb     r3, [r0]
00730960: mov.w    r2, #0xc
00730964: mov      r1, r0
00730966: ldr      r0, [pc, #0xa0] ; =0047cd80 .rdata:0047cd80
00730968: bl       #0x6a4d64
0073096c: mov      r4, r0
0073096e: ldr      r0, [r6, #4]
00730970: ldrb     r3, [r0]
00730972: ldr.w    ip, [pc, #0xa4] ; =006570e0 .data:006570e0
00730976: ldr.w    lr, [ip]
0073097a: blx      lr
0073097c: add      r1, sp, #0x10
0073097e: ldrb     r3, [r0]
00730980: ldr.w    ip, [pc, #0x98] ; =00653888 .data:00653888
00730984: ldr.w    lr, [ip]
00730988: blx      lr
0073098a: ldrb     r3, [r4]
0073098c: mov.w    r3, #6
00730990: ldr      r2, [sp, #0x14]
00730992: mov      r1, r4
00730994: ldr      r0, [pc, #0x7c] ; =0047d5ac .rdata:0047d5ac
00730996: bl       #0x6a613c
0073099a: ldr      r0, [r6, #4]
0073099c: ldrb     r3, [r0]
0073099e: ldr.w    ip, [pc, #0x80] ; =006570e8 .data:006570e8
007309a2: ldr.w    lr, [ip]
007309a6: blx      lr
007309a8: add      r1, sp, #0x20
007309aa: ldrb     r3, [r0]
007309ac: ldr.w    ip, [pc, #0x74] ; =00653890 .data:00653890
007309b0: ldr.w    lr, [ip]
007309b4: blx      lr
007309b6: ldr      r3, [sp, #0x24]
007309b8: cmp      r3, #0x18
007309ba: mov.w    r2, #9
007309be: mov      r1, r5
007309c0: beq      #0x730a36
007309c2: cmp      r3, #0x19
007309c4: beq      #0x730a28
007309c6: ldr      r0, [pc, #0x28] ; =0047d598 .rdata:0047d598
007309c8: bl       #0x6a4d64
007309cc: ldrb     r3, [r0]
007309ce: mov.w    r2, #0x3200000
007309d2: b        #0x730a42
007309d4: strb     r0, [r7, #2]
007309d6: lsls     r5, r4, #1
007309d8: adds     r7, #0x88
007309da: lsls     r5, r4, #1
007309dc: strb     r0, [r0, #3]
007309de: lsls     r5, r4, #1
007309e0: adds     r6, #0x88
007309e2: lsls     r5, r4, #1
007309e4: ldrh     r0, [r5, #4]
007309e6: lsls     r0, r0, #1
007309e8: b        #0x73023c
007309ea: lsls     r0, r4, #1
007309ec: bpl      #0x730908
007309ee: lsls     r7, r0, #1
007309f0: bpl      #0x730924
007309f2: lsls     r7, r0, #1
007309f4: strb     r0, [r1, #3]
007309f6: lsls     r5, r4, #1
007309f8: adds     r7, #0x90
007309fa: lsls     r5, r4, #1
007309fc: bpl      #0x730948
007309fe: lsls     r7, r0, #1
00730a00: strb     r0, [r2, #3]
00730a02: lsls     r5, r4, #1
00730a04: adds     r6, #0x90
00730a06: lsls     r5, r4, #1
00730a08: ldm      r5!, {r7}
00730a0a: lsls     r7, r0, #1
00730a0c: strb     r0, [r3, #3]
00730a0e: lsls     r5, r4, #1
00730a10: subs     r0, #0x80
00730a12: lsls     r5, r4, #1
00730a14: bpl      #0x730970
00730a16: lsls     r7, r0, #1
00730a18: strb     r0, [r4, #3]
00730a1a: lsls     r5, r4, #1
00730a1c: subs     r0, #0x88
00730a1e: lsls     r5, r4, #1
00730a20: strb     r0, [r5, #3]
00730a22: lsls     r5, r4, #1
00730a24: subs     r0, #0x90
00730a26: lsls     r5, r4, #1
00730a28: ldr      r0, [pc, #0x44] ; =0047d598 .rdata:0047d598
00730a2a: bl       #0x6a4d64
00730a2e: ldrb     r3, [r0]
00730a30: mov.w    r2, #0x2900000
00730a34: b        #0x730a42
00730a36: ldr      r0, [pc, #0x38] ; =0047d598 .rdata:0047d598
00730a38: bl       #0x6a4d64
00730a3c: ldrb     r3, [r0]
00730a3e: mov.w    r2, #0x2600000
00730a42: mov      r1, r0
00730a44: mov.w    r3, #6
00730a48: ldr      r0, [pc, #0x28] ; =0047d5a4 .rdata:0047d5a4
00730a4a: bl       #0x6a613c
00730a4e: ldrb.w   r3, [r6, #0x44]
00730a52: cbnz     r3, #0x730a66
00730a54: ldrb     r3, [r5]
00730a56: ldr      r0, [pc, #0x20] ; =0047d5b4 .rdata:0047d5b4
00730a58: mov.w    r3, #6
00730a5c: mov.w    r2, #0
00730a60: mov      r1, r5
00730a62: bl       #0x6ab30c
00730a66: mov      r0, r5
00730a68: add      sp, #0x2c
00730a6a: pop.w    {r4, r5, r6, fp, pc}
00730a6e: movs     r0, r0
0047d588: c15cbfd6 
0047d58c: 004088a8 
0047d590: 0040c98c 
0047d594: 4e3a7133 
0047d598: 004088bc 
0047d59c: 0040cb4c 
0047d5a0: 168ade2f 
0047d5a4: 004088e4 
0047d5a4: 004088e4 
0047d5a8: b2b3c4ea 
0047d5ac: 004088fc 
0047d5b0: 7e337572 
0047d5b4: 0040c9d8 
0047d5b8: 004088bc 
0047d5bc: a6cb8f27 
0047d5c0: 004088d0 
0047d5b4: 0040c9d8 
0047d5b8: 004088bc 
0047d5bc: a6cb8f27 
0047d5c0: 004088d0 
0047d5c4: 0040ca84 
0047d5c8: e43b1db2 
0047d5cc: 00408524 
0047d5d0: 005ebecd 
006570c8: 007d8c65 
006570cc: ffdab397 
006570d0: 007d8c65 
006570d4: ffdab38f 
006570d8: 007d8c65 
006570dc: ffdab387 
006570e0: 007d8c65 
006570e4: ffdab37f 
00653790: 007d8c65 
00653794: ffdaed07 
00653798: 007d8c65 
0065379c: ffdb42b7 
006537a0: 007d8c65 
006537a4: ffdaecf7 
006537a8: 007d8c65 
006537ac: ffdaecef 
00653690: 007d8c65 
00653694: ffdaee07 
00653698: 007d8c65 
0065369c: ffde31b3 
006536a0: 007d8c65 
006536a4: ffde31ab 
006536a8: 007d8c65 
006536ac: ffdb43a7 
