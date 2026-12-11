# owner PE VA=0x40f93c, file=0xed3c
0040f93c: push.w   {r2, r3, r4, r5, r6, r7, fp, lr}
0040f940: add.w    fp, sp, #0x18
0040f944: ldr.w    r6, [pc, #0x5ec] ; =0083b3ac .data:0083b3ac
0040f948: movs     r3, #0
0040f94a: str      r3, [sp, #4]
0040f94c: strb.w   r3, [sp]
0040f950: ldr      r3, [r6]
0040f952: add      r0, sp, #4
0040f954: mov.w    r1, #0x1120
0040f958: add.w    r2, r3, #0x9c
0040f95c: bl       #0x40ede0
0040f960: ldr      r3, [r6]
0040f962: add      r0, sp, #4
0040f964: movw     r1, #0x1122
0040f968: add.w    r2, r3, #0x9e
0040f96c: bl       #0x40ede0
0040f970: ldr      r3, [r6]
0040f972: add      r0, sp, #4
0040f974: movw     r1, #0x1124
0040f978: add.w    r2, r3, #0x8c
0040f97c: bl       #0x40ef0c
0040f980: ldr      r3, [r6]
0040f982: add      r0, sp, #4
0040f984: movw     r1, #0x1128
0040f988: add.w    r2, r3, #0x90
0040f98c: bl       #0x40ef0c
0040f990: ldr      r3, [r6]
0040f992: add      r0, sp, #4
0040f994: movw     r1, #0x112c
0040f998: add.w    r2, r3, #0x94
0040f99c: bl       #0x40ef0c
0040f9a0: ldr      r3, [r6]
0040f9a2: add      r0, sp, #4
0040f9a4: movw     r1, #0x1130
0040f9a8: add.w    r2, r3, #0x98
0040f9ac: bl       #0x40ef0c
0040f9b0: ldr      r1, [r6]
0040f9b2: ldrb.w   r0, [r1, #0x16d]
0040f9b6: cmp      r0, #0x10
0040f9b8: bne      #0x40f9da
0040f9ba: ldrh.w   r2, [r1, #0x164]
0040f9be: movw     r3, #0x4241
0040f9c2: cmp      r2, r3
0040f9c4: beq      #0x40f9d2
0040f9c6: cmp      r0, #0x10
0040f9c8: bne      #0x40f9da
0040f9ca: uxth     r2, r2
0040f9cc: adds     r3, r3, #1
0040f9ce: cmp      r2, r3
0040f9d0: bne      #0x40f9da
0040f9d2: ldr.w    r3, [pc, #0x55c] ; =000490c0 
0040f9d6: str.w    r3, [r1, #0x98]
0040f9da: add.w    r2, r1, #0xa0
0040f9de: movw     r1, #0x1134
0040f9e2: add      r0, sp, #4
0040f9e4: bl       #0x40ede0
0040f9e8: ldr      r3, [r6]
0040f9ea: add      r0, sp, #4
0040f9ec: movw     r1, #0x1136
0040f9f0: add.w    r2, r3, #0xa2
0040f9f4: bl       #0x40ede0
0040f9f8: ldr      r3, [r6]
0040f9fa: ldr.w    r1, [pc, #0x530] ; =0042c064 '  VT, min sys clock freq:      %u kHz'
0040f9fe: ldr.w    r0, [pc, #0x528] ; =004375a4 .rdata:004375a4
0040fa02: ldr.w    r2, [r3, #0x8c]
0040fa06: bl       #0x41f458
0040fa0a: ldr      r3, [r6]
0040fa0c: ldr.w    r1, [pc, #0x514] ; =0042c08c '  VT, max sys clock freq:      %u kHz'
0040fa10: ldr.w    r0, [pc, #0x50c] ; =00437524 .rdata:00437524
0040fa14: ldr.w    r2, [r3, #0x90]
0040fa18: bl       #0x41f458
0040fa1c: ldr      r3, [r6]
0040fa1e: ldr.w    r1, [pc, #0x4fc] ; =0042c0b4 '  VT, min pixel clock freq:    %u kHz'
0040fa22: ldr.w    r0, [pc, #0x4f4] ; =00436fc4 .rdata:00436fc4
0040fa26: ldr.w    r2, [r3, #0x94]
0040fa2a: bl       #0x41f458
0040fa2e: ldr      r3, [r6]
0040fa30: ldr.w    r1, [pc, #0x4e0] ; =0042c0dc '  VT, max pixel clock freq:    %u kHz'
0040fa34: ldr.w    r0, [pc, #0x4d8] ; =00439e78 .rdata:00439e78
0040fa38: ldr.w    r2, [r3, #0x98]
0040fa3c: bl       #0x41f458
0040fa40: ldr      r3, [r6]
0040fa42: ldr.w    r1, [pc, #0x4c8] ; =0042c104 '  VT, min sys clock divider:   %3u'
0040fa46: ldr.w    r0, [pc, #0x4c0] ; =00437364 .rdata:00437364
0040fa4a: ldrh.w   r2, [r3, #0x9c]
0040fa4e: bl       #0x41f458
0040fa52: ldr      r3, [r6]
0040fa54: ldr.w    r1, [pc, #0x4ac] ; =0042c128 '  VT, max sys clock divider:   %3u'
0040fa58: ldr.w    r0, [pc, #0x4a4] ; =00438168 .rdata:00438168
0040fa5c: ldrh.w   r2, [r3, #0x9e]
0040fa60: bl       #0x41f458
0040fa64: ldr      r3, [r6]
0040fa66: ldr.w    r1, [pc, #0x494] ; =0042c14c '  VT, min pixel clock divider: %3u'
0040fa6a: ldr.w    r0, [pc, #0x48c] ; =004389e8 .rdata:004389e8
0040fa6e: ldrh.w   r2, [r3, #0xa0]
0040fa72: bl       #0x41f458
0040fa76: ldr      r3, [r6]
0040fa78: ldr.w    r1, [pc, #0x478] ; =0042c170 '  VT, max pixel clock divider: %3u'
0040fa7c: ldr.w    r0, [pc, #0x470] ; =00438b08 .rdata:00438b08
0040fa80: ldrh.w   r2, [r3, #0xa2]
0040fa84: bl       #0x41f458
0040fa88: ldr      r3, [r6]
0040fa8a: add      r0, sp, #4
0040fa8c: mov.w    r1, #0x1160
0040fa90: add.w    r2, r3, #0xbc
0040fa94: bl       #0x40ede0
0040fa98: ldr      r2, [r6]
0040fa9a: ldrh.w   r3, [r2, #0xbc]
0040fa9e: cbnz     r3, #0x40fac0
0040faa0: ldr.w    r1, [pc, #0x448] ; =0042c198 '  SMIApp Profile 0 sensor found (OP min sys clock divider is 0)'
0040faa4: ldr.w    r0, [pc, #0x440] ; =00437c80 .rdata:00437c80
0040faa8: bl       #0x41f458
0040faac: ldr      r7, [r6]
0040faae: add.w    r4, r7, #0x8c
0040fab2: ldm      r4!, {r0, r1, r2, r3}
0040fab4: add.w    r5, r7, #0xac
0040fab8: stm      r5!, {r0, r1, r2, r3}
0040faba: ldm      r4!, {r0, r1, r2, r3}
0040fabc: stm      r5!, {r0, r1, r2, r3}
0040fabe: b        #0x40fb2e
0040fac0: adds     r2, #0xbe
0040fac2: add      r0, sp, #4
0040fac4: movw     r1, #0x1162
0040fac8: bl       #0x40ede0
0040facc: ldr      r3, [r6]
0040face: add      r0, sp, #4
0040fad0: movw     r1, #0x1164
0040fad4: add.w    r2, r3, #0xac
0040fad8: bl       #0x40ef0c
0040fadc: ldr      r3, [r6]
0040fade: add      r0, sp, #4
0040fae0: movw     r1, #0x1168
0040fae4: add.w    r2, r3, #0xb0
0040fae8: bl       #0x40ef0c
0040faec: ldr      r3, [r6]
0040faee: add      r0, sp, #4
0040faf0: movw     r1, #0x116c
0040faf4: add.w    r2, r3, #0xc0
0040faf8: bl       #0x40ede0
0040fafc: ldr      r3, [r6]
0040fafe: add      r0, sp, #4
0040fb00: movw     r1, #0x116e
0040fb04: add.w    r2, r3, #0xc2
0040fb08: bl       #0x40ede0
0040fb0c: ldr      r3, [r6]
0040fb0e: add      r0, sp, #4
0040fb10: movw     r1, #0x1170
0040fb14: add.w    r2, r3, #0xb4
0040fb18: bl       #0x40ef0c
0040fb1c: ldr      r3, [r6]
0040fb1e: add      r0, sp, #4
0040fb20: movw     r1, #0x1174
0040fb24: add.w    r2, r3, #0xb8
0040fb28: bl       #0x40ef0c
0040fb2c: ldr      r7, [r6]
0040fb2e: ldr.w    r2, [r7, #0xac]
0040fb32: ldr      r1, [pc, #0x3b0] ; =0042c1d8 '  OP, min sys clock freq:      %u kHz'
0040fb34: ldr      r0, [pc, #0x3a8] ; =004372c4 .rdata:004372c4
0040fb36: bl       #0x41f458
0040fb3a: ldr      r3, [r6]
0040fb3c: ldr      r1, [pc, #0x39c] ; =0042c200 '  OP, max sys clock freq:      %u kHz'
0040fb3e: ldr      r0, [pc, #0x398] ; =00439f68 .rdata:00439f68
0040fb40: ldr.w    r2, [r3, #0xb0]
0040fb44: bl       #0x41f458
0040fb48: ldr      r3, [r6]
0040fb4a: ldr      r1, [pc, #0x388] ; =0042c228 '  OP, min pixel clock freq:    %u kHz'
0040fb4c: ldr      r0, [pc, #0x380] ; =00439d88 .rdata:00439d88
0040fb4e: ldr.w    r2, [r3, #0xb4]
0040fb52: bl       #0x41f458
0040fb56: ldr      r3, [r6]
0040fb58: ldr      r1, [pc, #0x370] ; =0042c250 '  OP, max pixel clock freq:    %u kHz'
0040fb5a: ldr      r0, [pc, #0x36c] ; =00436dc4 .rdata:00436dc4
0040fb5c: ldr.w    r2, [r3, #0xb8]
0040fb60: bl       #0x41f458
0040fb64: ldr      r3, [r6]
0040fb66: ldr      r1, [pc, #0x35c] ; =0042c278 '  OP, min sys clock divider:   %3u'
0040fb68: ldr      r0, [pc, #0x354] ; =00439e58 .rdata:00439e58
0040fb6a: ldrh.w   r2, [r3, #0xbc]
0040fb6e: bl       #0x41f458
0040fb72: ldr      r3, [r6]
0040fb74: ldr      r1, [pc, #0x344] ; =0042c29c '  OP, max sys clock divider:   %3u'
0040fb76: ldr      r0, [pc, #0x340] ; =00438618 .rdata:00438618
0040fb78: ldrh.w   r2, [r3, #0xbe]
0040fb7c: bl       #0x41f458
0040fb80: ldr      r3, [r6]
0040fb82: ldr      r1, [pc, #0x330] ; =0042c2c0 '  OP, min pixel clock divider: %3u'
0040fb84: ldr      r0, [pc, #0x328] ; =00439878 .rdata:00439878
0040fb86: ldrh.w   r2, [r3, #0xc0]
0040fb8a: bl       #0x41f458
0040fb8e: ldr      r3, [r6]
0040fb90: ldr      r1, [pc, #0x318] ; =0042c2e4 '  OP, max pixel clock divider: %3u'
0040fb92: ldr      r0, [pc, #0x314] ; =00439598 .rdata:00439598
0040fb94: ldrh.w   r2, [r3, #0xc2]
0040fb98: bl       #0x41f458
0040fb9c: mov      r2, sp
0040fb9e: add      r0, sp, #4
0040fba0: movw     r1, #0x1138
0040fba4: bl       #0x40ed28
0040fba8: ldrb.w   r3, [sp]
0040fbac: cmp      r3, #1
0040fbae: bne      #0x40fbe0
0040fbb0: ldr      r1, [pc, #0x2f0] ; =0042c308 '  Lane based clock tree'
0040fbb2: ldr      r0, [pc, #0x2ec] ; =00438ed8 .rdata:00438ed8
0040fbb4: bl       #0x41f458
0040fbb8: ldr      r3, [r6]
0040fbba: movs     r2, #1
0040fbbc: add      r0, sp, #4
0040fbbe: str.w    r2, [r3, #0xc4]
0040fbc2: add.w    r2, r3, #0xa8
0040fbc6: movw     r1, #0x1139
0040fbca: bl       #0x40ed28
0040fbce: ldr      r3, [r6]
0040fbd0: ldr      r1, [pc, #0x2c8] ; =0042c320 '  Number of VT lanes: %u'
0040fbd2: ldr      r0, [pc, #0x2c4] ; =00438f08 .rdata:00438f08
0040fbd4: ldrb.w   r2, [r3, #0xa8]
0040fbd8: bl       #0x41f458
0040fbdc: ldr      r3, [r6]
0040fbde: b        #0x40fbf0
0040fbe0: ldr      r1, [pc, #0x2b0] ; =0042c33c '  Original SMIA clock tree'
0040fbe2: ldr      r0, [pc, #0x2ac] ; =00439308 .rdata:00439308
0040fbe4: bl       #0x41f458
0040fbe8: ldr      r3, [r6]
0040fbea: movs     r2, #0
0040fbec: str.w    r2, [r3, #0xc4]
0040fbf0: add.w    r2, r3, #0xcc
0040fbf4: add      r0, sp, #4
0040fbf6: mov.w    r1, #0x1140
0040fbfa: bl       #0x40ede0
0040fbfe: ldr      r3, [r6]
0040fc00: add      r0, sp, #4
0040fc02: movw     r1, #0x1142
0040fc06: add.w    r2, r3, #0xce
0040fc0a: bl       #0x40ede0
0040fc0e: ldr      r3, [r6]
0040fc10: add      r0, sp, #4
0040fc12: movw     r1, #0x1144
0040fc16: add.w    r2, r3, #0xd0
0040fc1a: bl       #0x40ede0
0040fc1e: ldr      r3, [r6]
0040fc20: add      r0, sp, #4
0040fc22: movw     r1, #0x1146
0040fc26: add.w    r2, r3, #0xd2
0040fc2a: bl       #0x40ede0
0040fc2e: ldr      r3, [r6]
0040fc30: add      r0, sp, #4
0040fc32: movw     r1, #0x114a
0040fc36: add.w    r2, r3, #0xd4
0040fc3a: bl       #0x40ede0
0040fc3e: ldr      r3, [r6]
0040fc40: add      r0, sp, #4
0040fc42: movw     r1, #0x1148
0040fc46: add.w    r2, r3, #0xd6
0040fc4a: bl       #0x40ede0
0040fc4e: ldr      r4, [pc, #0x23c] ; =0083b3a0 .data:0083b3a0
0040fc50: add      r0, sp, #4
0040fc52: mov.w    r1, #0x1700
0040fc56: mov      r2, r4
0040fc58: bl       #0x40ede0
0040fc5c: adds     r2, r4, #2
0040fc5e: add      r0, sp, #4
0040fc60: movw     r1, #0x1702
0040fc64: bl       #0x40ede0
0040fc68: adds     r2, r4, #4
0040fc6a: add      r0, sp, #4
0040fc6c: movw     r1, #0x1704
0040fc70: bl       #0x40ede0
0040fc74: adds     r2, r4, #6
0040fc76: add      r0, sp, #4
0040fc78: movw     r1, #0x1706
0040fc7c: bl       #0x40ede0
0040fc80: ldr      r3, [r6]
0040fc82: add.w    r2, r4, #0xa
0040fc86: add      r0, sp, #4
0040fc88: ldrh.w   r3, [r3, #0xd4]
0040fc8c: movw     r1, #0x1708
0040fc90: strh     r3, [r4, #8]
0040fc92: bl       #0x40ede0
0040fc96: ldr      r2, [r6]
0040fc98: ldr      r1, [pc, #0x1ec] ; =0042c358 '  Line length:  %u - %u pixel clocks'
0040fc9a: ldr      r0, [pc, #0x1e8] ; =00438248 .rdata:00438248
0040fc9c: ldrh.w   r3, [r2, #0xd2]
0040fca0: ldrh.w   r2, [r2, #0xd0]
0040fca4: bl       #0x41f458
0040fca8: ldr      r2, [r6]
0040fcaa: ldr      r1, [pc, #0x1d4] ; =0042c380 '  Frame length: %u - %u lines'
0040fcac: ldr      r0, [pc, #0x1cc] ; =00438b58 .rdata:00438b58
0040fcae: ldrh.w   r3, [r2, #0xce]
0040fcb2: ldrh.w   r2, [r2, #0xcc]
0040fcb6: bl       #0x41f458
0040fcba: ldr      r3, [r6]
0040fcbc: ldr      r1, [pc, #0x1b8] ; =0042c3a0 '  Min line blank:  %u pixel clocks'
0040fcbe: ldr      r0, [pc, #0x1b4] ; =004374f4 .rdata:004374f4
0040fcc0: ldrh.w   r2, [r3, #0xd6]
0040fcc4: bl       #0x41f458
0040fcc8: ldr      r3, [r6]
0040fcca: ldr      r1, [pc, #0x1a4] ; =0042c3c4 '  Min frame blank: %u lines'
0040fccc: ldr      r0, [pc, #0x19c] ; =004383f8 .rdata:004383f8
0040fcce: ldrh.w   r2, [r3, #0xd4]
0040fcd2: bl       #0x41f458
0040fcd6: ldr      r1, [pc, #0x190] ; =0042c3e0 '  Line length (binned mode):  %u - %u pixel clocks'
0040fcd8: ldr      r0, [pc, #0x188] ; =00438c28 .rdata:00438c28
0040fcda: ldrh     r3, [r4, #6]
0040fcdc: ldrh     r2, [r4, #4]
0040fcde: bl       #0x41f458
0040fce2: ldr      r1, [pc, #0x17c] ; =0042c414 '  Frame length (binned mode): %u - %u lines'
0040fce4: ldr      r0, [pc, #0x174] ; =00437ac4 .rdata:00437ac4
0040fce6: ldrh     r3, [r4, #2]
0040fce8: ldrh     r2, [r4]
0040fcea: bl       #0x41f458
0040fcee: ldr      r1, [pc, #0x168] ; =0042c440 '  Min line blank(binned mode) :  %u pixel clocks'
0040fcf0: ldr      r0, [pc, #0x160] ; =00438678 .rdata:00438678
0040fcf2: ldrh     r2, [r4, #0xa]
0040fcf4: bl       #0x41f458
0040fcf8: ldr      r1, [pc, #0x154] ; =0042c474 '  Min frame blank (binned mode): %u lines'
0040fcfa: ldr      r0, [pc, #0x150] ; =004380a8 .rdata:004380a8
0040fcfc: ldrh     r2, [r4, #8]
0040fcfe: bl       #0x41f458
0040fd02: ldr      r1, [r6]
0040fd04: ldr      r2, [pc, #0x140] ; =0083b3d0 .data:0083b3d0
0040fd06: add      r0, sp, #4
0040fd08: ldr.w    r3, [r1, #0xcc]
0040fd0c: str      r3, [r2]
0040fd0e: ldr.w    r3, [r1, #0xd0]
0040fd12: str      r3, [r2, #4]
0040fd14: ldr.w    r3, [r1, #0xd4]
0040fd18: str      r3, [r2, #8]
0040fd1a: add.w    r2, r1, #0xd8
0040fd1e: mov.w    r1, #0x1180
0040fd22: bl       #0x40ede0
0040fd26: ldr      r3, [r6]
0040fd28: add      r0, sp, #4
0040fd2a: movw     r1, #0x1182
0040fd2e: add.w    r2, r3, #0xda
0040fd32: bl       #0x40ede0
0040fd36: ldr      r3, [r6]
0040fd38: add      r0, sp, #4
0040fd3a: movw     r1, #0x1184
0040fd3e: add.w    r2, r3, #0xdc
0040fd42: bl       #0x40ede0
0040fd46: ldr      r3, [r6]
0040fd48: add      r0, sp, #4
0040fd4a: movw     r1, #0x1186
0040fd4e: add.w    r2, r3, #0xde
0040fd52: bl       #0x40ede0
0040fd56: ldr      r2, [r6]
0040fd58: ldr      r1, [pc, #0xe8] ; =0042c4a0 '  Min X addr: %u Min Y addr: %u'
0040fd5a: ldr      r0, [pc, #0xe4] ; =00439568 .rdata:00439568
0040fd5c: ldrh.w   r3, [r2, #0xda]
0040fd60: ldrh.w   r2, [r2, #0xd8]
0040fd64: bl       #0x41f458
0040fd68: ldr      r2, [r6]
0040fd6a: ldr      r1, [pc, #0xd0] ; =0042c4c0 '  Max X addr: %u Max Y addr: %u'
0040fd6c: ldr      r0, [pc, #0xc8] ; =00439058 .rdata:00439058
0040fd6e: ldrh.w   r3, [r2, #0xde]
0040fd72: ldrh.w   r2, [r2, #0xdc]
0040fd76: bl       #0x41f458
0040fd7a: ldr      r3, [r6]
0040fd7c: add      r0, sp, #4
0040fd7e: movw     r1, #0x118c
0040fd82: add.w    r2, r3, #0xe4
0040fd86: bl       #0x40ede0
0040fd8a: ldr      r1, [r6]
0040fd8c: ldrh.w   r3, [r1, #0xe4]
0040fd90: cbnz     r3, #0x40fda2
0040fd92: ldrh.w   r2, [r1, #0xdc]
0040fd96: ldrh.w   r3, [r1, #0xd8]
0040fd9a: subs     r3, r2, r3
0040fd9c: adds     r3, r3, #1
0040fd9e: strh.w   r3, [r1, #0xe4]
0040fda2: add.w    r2, r1, #0xe6
0040fda6: movw     r1, #0x118e
0040fdaa: add      r0, sp, #4
0040fdac: bl       #0x40ede0
0040fdb0: ldr      r1, [r6]
0040fdb2: ldrh.w   r3, [r1, #0xe6]
0040fdb6: cbnz     r3, #0x40fdc8
0040fdb8: ldrh.w   r2, [r1, #0xde]
0040fdbc: ldrh.w   r3, [r1, #0xda]
0040fdc0: subs     r3, r2, r3
0040fdc2: adds     r3, r3, #1
0040fdc4: strh.w   r3, [r1, #0xe6]
0040fdc8: add.w    r2, r1, #0xe0
0040fdcc: movw     r1, #0x1188
0040fdd0: add      r0, sp, #4
0040fdd2: bl       #0x40ede0
0040fdd6: ldr      r2, [r6]
0040fdd8: ldrh.w   r3, [r2, #0xe0]
0040fddc: cbnz     r3, #0x40fde6
0040fdde: mov.w    r3, #0x100
0040fde2: strh.w   r3, [r2, #0xe0]
0040fde6: adds     r2, #0xe2
0040fde8: add      r0, sp, #4
0040fdea: movw     r1, #0x118a
0040fdee: .byte    0xfe, 0xf7
