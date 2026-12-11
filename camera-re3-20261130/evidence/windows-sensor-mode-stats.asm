004125e0: bic      r3, r3, #3
004125e4: mov      r1, r5
004125e6: str      r3, [sp, #0x74]
004125e8: bl       #0x401580
004125ec: ldrh.w   r3, [r5, #0x168]
004125f0: ldrh.w   r6, [r5, #0x16a]
004125f4: strh.w   r3, [sp, #0xd2]
004125f8: movs     r3, #0
004125fa: str      r3, [sp, #0xd8]
004125fc: ldrb.w   r3, [r4, #0x173]
00412600: strh.w   r6, [sp, #0xd4]
00412604: cmp      r3, #1
00412606: bne      #0x41269a
00412608: ldrb.w   r2, [r5, #0x16d]
0041260c: cmp      r2, #0xa
0041260e: bne      #0x412652
00412610: ldrh.w   r3, [r5, #0x164]
00412614: movw     r1, #0xeaca
00412618: cmp      r3, r1
0041261a: bne      #0x412652
0041261c: ldr      r5, [pc, #0x200] ; =0083a8f0 .data:0083a8f0
0041261e: ldr      r3, [r5, #4]
00412620: cbnz     r3, #0x412636
00412622: ldr      r3, [pc, #0x1f8] ; =0083b340 .data:0083b340
00412624: mov.w    r7, #0x304
00412628: mov      r0, r7
0041262a: ldr      r3, [r3]
0041262c: blx      r3
0041262e: str      r0, [r5, #4]
00412630: strh     r7, [r5]
00412632: mov      r3, r7
00412634: b        #0x412638
00412636: ldrh     r3, [r5]
00412638: movs     r2, #1
0041263a: strb.w   r2, [sp, #0x41]
0041263e: ldr      r1, [pc, #0x1d8] ; =0042d884 '  stats output ON, anc_lines_bottom %d frame_stats_size'
00412640: ldr      r0, [pc, #0x1d0] ; =00437d10 .rdata:00437d10
00412642: adds     r2, r6, #1
00412644: strh.w   r2, [sp, #0xd4]
00412648: movs     r2, #1
0041264a: str      r3, [sp, #0xd8]
0041264c: bl       #0x41f458
00412650: b        #0x41269a
00412652: cmp      r2, #0xc
00412654: bne      #0x412662
00412656: ldrh.w   r3, [r5, #0x164]
0041265a: movw     r1, #0x21c7
0041265e: cmp      r3, r1
00412660: beq      #0x412672
00412662: cmp      r2, #0x10
00412664: bne      #0x41269a
00412666: ldrh.w   r3, [r5, #0x164]
0041266a: movw     r2, #0x4541
0041266e: cmp      r3, r2
00412670: bne      #0x41269a
00412672: add      r0, sp, #0x38
00412674: bl       #0x4134cc
00412678: ldr      r1, [r7]
0041267a: ldrb     r2, [r1, #0x19]
0041267c: ldrb     r3, [r1, #0x11]
0041267e: add      r2, r3
00412680: ldrb     r3, [r1, #9]
00412682: add      r2, r3
00412684: ldrb.w   r3, [sp, #0x58]
00412688: add      r2, r3
0041268a: ldrb.w   r3, [sp, #0x50]
0041268e: add      r2, r3
00412690: ldrb.w   r3, [sp, #0x48]
00412694: add      r3, r2
00412696: strh.w   r3, [sp, #0xd2]
0041269a: ldrh.w   r3, [sp, #0xcc]
0041269e: cbnz     r3, #0x4126a4
004126a0: movw     r3, #0xc350
004126a4: ldr.w    r8, [pc, #0x168] ; =0083b380 .data:0083b380
004126a8: strh.w   r3, [sp, #0xca]
004126ac: ldrh.w   r3, [sp, #0xb4]
004126b0: ldr.w    r1, [r8, #0x1c]
004126b4: movs     r2, #0
004126b6: add      r0, sp, #0x38
004126b8: strh.w   r3, [sp, #0xb6]
004126bc: bl       #0x4128cc
004126c0: ldrh.w   r3, [sp, #0xca]
004126c4: mov.w    r0, #0x100
004126c8: add.w    r2, sp, #0xc6
004126cc: strh.w   r3, [sp, #0xcc]
004126d0: ldr      r3, [sp, #0x64]
004126d2: add      r1, sp, #0xc4
004126d4: strh.w   r0, [sp, #0x7c]
004126d8: str      r3, [sp, #0x78]
004126da: movs     r3, #0
004126dc: strh.w   r3, [sp, #0x88]
004126e0: str      r3, [sp, #0x80]
004126e2: ldr.w    r3, [r8, #0x1c]
004126e6: strh.w   r0, [sp, #0x7e]
004126ea: strh.w   r0, [sp, #0xc8]
004126ee: str      r3, [sp, #0x84]
004126f0: movs     r3, #0
004126f2: strh.w   r3, [sp, #0x8a]
004126f6: strh.w   r3, [sp, #0x8c]
004126fa: add      r3, sp, #0xc8
004126fc: str      r3, [sp, #4]
004126fe: add      r3, sp, #0xc8
00412700: str      r3, [sp]
00412702: mov      r3, r0
00412704: bl       #0x412e80
00412708: add      r3, sp, #0xc0
0041270a: str      r3, [sp, #8]
0041270c: add.w    r3, sp, #0xbe
00412710: str      r3, [sp, #4]
00412712: add      r3, sp, #0xb0
00412714: ldrh.w   r2, [sp, #0xc2]
00412718: ldr      r1, [sp, #0x78]
0041271a: ldr      r0, [sp, #0xa4]
0041271c: str      r3, [sp]
0041271e: ldrh.w   r3, [sp, #0xb6]
00412722: bl       #0x413190
00412726: ldrh.w   r3, [sp, #0xcc]
0041272a: movs     r2, #0
0041272c: str      r2, [sp, #0x98]
0041272e: cmp.w    r3, #0x4b0
00412732: bhs      #0x41273a
00412734: mov.w    r2, #0x200
00412738: str      r2, [sp, #0x98]
0041273a: ldrb.w   r3, [sp, #0xd1]
0041273e: cmp      r3, #0x11
