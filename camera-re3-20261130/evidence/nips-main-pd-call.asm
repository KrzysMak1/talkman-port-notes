00452600: ldr.w    r2, [r2, #0x38c]
00452604: b        #0x452610
00452606: ldr.w    r2, [r2, #0x3a0]
0045260a: b        #0x452610
0045260c: ldr.w    r2, [r2, #0x39c]
00452610: ldr.w    r0, [r8, #0x14]
00452614: add.w    r1, r4, #0x120
00452618: bl       #0x48ee84
0045261c: ldr.w    r2, [r8, #4]
00452620: movs     r7, #0
00452622: ldr      r3, [r2, #0x5c]
00452624: strb.w   r7, [r2, #0xae]
00452628: adds     r3, r3, #1
0045262a: str      r3, [r2, #0x5c]
0045262c: ldrb.w   r3, [r2, #0x35]
00452630: cbz      r3, #0x452634
00452632: strb     r7, [r2, #0x13]
00452634: strb.w   r7, [r2, #0xaf]
00452638: ldr.w    r2, [r8, #4]
0045263c: ldr      r3, [r2, #0x6c]
0045263e: str.w    r7, [r2, #0x88]
00452642: adds     r3, r3, #1
00452644: str      r3, [r2, #0x6c]
00452646: ldrb.w   r3, [r2, #0xb4]
0045264a: cbz      r3, #0x452656
0045264c: ldr.w    r3, [r2, #0x84]
00452650: adds     r3, r3, #1
00452652: str.w    r3, [r2, #0x84]
00452656: ldr.w    r2, [r8, #4]
0045265a: ldrb.w   r3, [r4, #0x16c]
0045265e: strb.w   r3, [r2, #0xb4]
00452662: ldr.w    r3, [r8, #0x14]
00452666: ldr.w    r0, [r8, #4]
0045266a: add.w    r1, r3, #8
0045266e: bl       #0x4960f0
00452672: ldr.w    r3, [r8, #0x20]
00452676: ldr.w    r0, [r8, #0x10]
0045267a: add.w    r2, r3, sb
0045267e: add.w    r1, r3, sl
00452682: bl       #0x4929b4
00452686: ldrb     r3, [r5, #0xa]
00452688: cbz      r3, #0x452694
0045268a: ldr.w    r3, [r8, #0x10]
0045268e: movs     r2, #1
00452690: strb.w   r2, [r3, #0x9c9]
00452694: movs     r4, #0
00452696: ldr.w    r0, [r8, #0x18]
0045269a: bl       #0x48d610
0045269e: mov      r6, r0
004526a0: ldr.w    r0, [r8, #0x10]
004526a4: bl       #0x4943e8
004526a8: ldr.w    r1, [r8, #0x14]
004526ac: movw     r3, #0x1938
004526b0: str      r0, [sp, #0x18]
004526b2: ldrh     r2, [r1, #0x1c]
004526b4: strh     r2, [r1, r3]
004526b6: ldr      r2, [r1, #0x14]
004526b8: movw     r3, #0x1934
004526bc: str      r2, [r1, r3]
004526be: ldrb.w   r2, [r1, #0x42]
004526c2: adds     r3, r3, #6
004526c4: strb     r2, [r1, r3]
004526c6: ldrh.w   r2, [r1, #0x48]
004526ca: movw     r3, #0x193c
004526ce: strh     r2, [r1, r3]
004526d0: ldrb.w   r2, [r1, #0xb5d]
004526d4: adds     r3, r3, #2
004526d6: strb     r2, [r1, r3]
004526d8: ldr      r2, [r1, #0x34]
004526da: add.w    r3, r1, #0x1940
004526de: str      r2, [r3]
004526e0: movw     r3, #0x1930
004526e4: adds     r5, r1, r3
004526e6: ldr.w    r3, [r8, #4]
004526ea: ldr      r1, [r3, #0x3c]
004526ec: add.w    r7, r3, #0x20
004526f0: cmp      r1, #1
004526f2: it       eq
004526f4: moveq    r2, #1
004526f6: it       ne
004526f8: movne    r2, #0
004526fa: cmp      r1, #2
004526fc: strb.w   r2, [r3, #0x20]
00452700: it       eq
00452702: moveq    r2, #1
00452704: it       ne
00452706: movne    r2, #0
00452708: cmp      r1, #5
0045270a: strb.w   r2, [r3, #0x21]
0045270e: it       eq
00452710: moveq    r2, #1
00452712: it       ne
00452714: movne    r2, #0
00452716: strb.w   r2, [r3, #0x22]
0045271a: ldr.w    r3, [r8, #4]
0045271e: ldrb.w   r3, [r3, #0xad]
00452722: cbz      r3, #0x45275c
00452724: ldr.w    r0, [r8, #0x28]
00452728: movs     r1, #0xa
0045272a: ldr      r2, [r0, #4]
0045272c: ldr      r3, [r2, #4]
0045272e: strb.w   r4, [r3, #0x4c]
00452732: str      r1, [r3, #0x30]
00452734: str      r4, [r3, #0x50]
00452736: strd     r4, r4, [r3, #0x44]
0045273a: str      r1, [r2, #0x30]
0045273c: add.w    r2, r0, #0x10
00452740: add.w    r1, r0, #0x68
00452744: ldr      r0, [r0, #0xc]
00452746: bl       #0x4b66d0
0045274a: ldr.w    r3, [r8, #0x44]
0045274e: movs     r2, #1
00452750: ldr      r0, [sp, #0x18]
00452752: strb     r2, [r3, #0x12]
00452754: ldr.w    r3, [r8, #4]
00452758: strb.w   r4, [r3, #0xad]
0045275c: ldrb     r3, [r5, #0xe]
0045275e: ldr.w    r2, [r8, #4]
00452762: ldr.w    r4, [r8, #0x28]
00452766: cmp      r3, #1
00452768: ldr.w    r3, [r8, #0x20]
0045276c: ldrb.w   r1, [r2, #0xa6]
00452770: mov      r2, r0
00452772: it       eq
00452774: addeq    r3, sb
00452776: it       ne
00452778: addne    r3, sl
0045277a: str      r3, [sp, #0xc]
0045277c: ldr.w    r3, [r8, #0x10]
00452780: mov      r0, r4
00452782: str      r7, [sp, #8]
00452784: ldrb.w   r3, [r3, #0x2e8]
00452788: str      r5, [sp, #4]
0045278a: str      r6, [sp]
0045278c: bl       #0x48b500
00452790: mov      r1, r6
00452792: mov      r0, r4
00452794: bl       #0x48b9d8
00452798: ldr.w    r2, [r8, #4]
0045279c: ldrb.w   r3, [r2, #0xa6]
004527a0: cbz      r3, #0x4527a8
004527a2: ldr      r3, [r2, #0x68]
004527a4: adds     r3, r3, #1
004527a6: str      r3, [r2, #0x68]
004527a8: ldr.w    r3, [r8, #0x28]
004527ac: ldr.w    r0, [r8, #0x14]
004527b0: add.w    r1, r3, #0x7c
004527b4: bl       #0x48f160
004527b8: ldr.w    r2, [r8, #0x28]
004527bc: ldr.w    r1, [r8, #0x14]
004527c0: ldr.w    r3, [r2, #0x9c]
004527c4: str.w    r3, [r1, #0xb64]
004527c8: ldr.w    r3, [r2, #0xa0]
004527cc: str.w    r3, [r1, #0xb68]
004527d0: ldr.w    r3, [r2, #0xa4]
004527d4: str.w    r3, [r1, #0xb6c]
004527d8: ldr.w    r3, [r2, #0xa8]
004527dc: str.w    r3, [r1, #0xb70]
