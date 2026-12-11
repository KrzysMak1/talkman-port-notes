006570b8: interface 00402460, slot 0xf (at 0065717c)
00653788: interface 00402498, slot 0x4 (at 006537bc)
006570c0: interface 00402460, slot 0xf (at 0065717c)
00653688: interface 00402498, slot 0x5 (at 006536b4)
006570e8: interface 00402460, slot 0xf (at 0065717c)
00653890: interface 00402498, slot 0x1 (at 006538c4)
Function 006a613c, 0x2e bytes
006a613c: push     {r0, r1, r2, r3}
006a613e: push.w   {r3, r4, fp, lr}
006a6142: addw     fp, sp, #8
006a6146: mov      r0, r3
006a6148: mov      r4, r1
006a614a: ldr      r1, [sp, #0x10]
006a614c: ldr      r1, [r1]
006a614e: tst.w    r1, #1
006a6152: beq      #0x6a6158
006a6154: ldr      r1, [r1, #-0x1]
006a6158: mov      r3, r2
006a615a: mov      r2, r0
006a615c: mov      r0, r4
006a615e: bl       #0x6a4de0
006a6162: pop.w    {r3, r4, fp}
006a6166: ldr      pc, [sp], #0x14
Function 006bb34c, 0x70 bytes
006bb34c: push     {r0, r1, r2, r3}
006bb34e: push.w   {r4, r5, r7, fp, lr}
006bb352: addw     fp, sp, #0xc
006bb356: sub      sp, #0x14
006bb358: add      r7, sp, #8
006bb35a: mov      r4, r3
006bb35c: mov      r5, r1
006bb35e: mov.w    r3, #0
006bb362: str      r3, [r7]
006bb364: str      r3, [r7, #4]
006bb366: ldr      r1, [r7, #0x20]
006bb368: ldr      r1, [r1]
006bb36a: tst.w    r1, #1
006bb36e: beq      #0x6bb374
006bb370: ldr      r1, [r1, #-0x1]
006bb374: mov      r0, r7
006bb376: str      r0, [sp]
006bb378: mov      r3, r2
006bb37a: mov      r2, r4
006bb37c: mov      r0, r5
006bb37e: bl       #0x6a5c90
006bb382: ldr      r1, [r7, #0x20]
006bb384: ldr      r1, [r1, #4]
006bb386: tst.w    r1, #1
006bb38a: beq      #0x6bb390
006bb38c: ldr      r1, [r1, #-0x1]
006bb390: ldr      r0, [r7]
006bb392: bl       #0x7d9718
006bb396: ldr      r1, [r7, #0x20]
006bb398: ldr      r1, [r1, #4]
006bb39a: tst.w    r1, #1
006bb39e: beq      #0x6bb3a4
006bb3a0: ldr      r1, [r1, #-0x1]
006bb3a4: bl       #0x7d8cf8
006bb3a8: str      r0, [r7, #4]
006bb3aa: ldr      r0, [r7]
006bb3ac: bl       #0x7d9730
006bb3b0: ldr      r0, [r7, #4]
006bb3b2: add      sp, #0x14
006bb3b4: pop.w    {r4, r5, r7, fp}
006bb3b8: ldr      pc, [sp], #0x14
Function 006a4d64, 0x64 bytes
006a4d64: push     {r0, r1, r2, r3}
006a4d66: push.w   {r2, r3, r4, r7, fp, lr}
006a4d6a: addw     fp, sp, #0x10
006a4d6e: add      r7, sp, #0
006a4d70: mov      r4, r1
006a4d72: mov.w    r3, #0
006a4d76: str      r3, [r7]
006a4d78: str      r3, [r7, #4]
006a4d7a: ldr      r1, [r7, #0x18]
006a4d7c: ldr      r1, [r1]
006a4d7e: tst.w    r1, #1
006a4d82: beq      #0x6a4d88
006a4d84: ldr      r1, [r1, #-0x1]
006a4d88: mov      r3, r7
006a4d8a: mov      r0, r4
006a4d8c: bl       #0x6a4de0
006a4d90: ldr      r1, [r7, #0x18]
006a4d92: ldr      r1, [r1, #4]
006a4d94: tst.w    r1, #1
006a4d98: beq      #0x6a4d9e
006a4d9a: ldr      r1, [r1, #-0x1]
006a4d9e: ldr      r0, [r7]
006a4da0: bl       #0x7d9718
006a4da4: ldr      r1, [r7, #0x18]
006a4da6: ldr      r1, [r1, #4]
006a4da8: tst.w    r1, #1
006a4dac: beq      #0x6a4db2
006a4dae: ldr      r1, [r1, #-0x1]
006a4db2: bl       #0x7d8cf8
006a4db6: str      r0, [r7, #4]
006a4db8: ldr      r0, [r7]
006a4dba: bl       #0x7d9730
006a4dbe: ldr      r0, [r7, #4]
006a4dc0: pop.w    {r2, r3, r4, r7, fp}
006a4dc4: ldr      pc, [sp], #0x14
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
