0041255c: push.w   {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00412560: add.w    fp, sp, #0x20
00412564: ldr      r3, [pc, #0x338] ; =005e1210 .rdata:005e1210
00412566: mov      r4, r0
00412568: movs     r7, #0
0041256a: str      r3, [r4, #4]
0041256c: ldr      r3, [pc, #0x32c] ; =005e1cb4 .rdata:005e1cb4
0041256e: adds     r0, #0x50
00412570: mov      r6, r1
00412572: str      r3, [r4, #8]
00412574: ldr      r3, [pc, #0x320] ; =005e2e28 .rdata:005e2e28
00412576: str      r3, [r4, #0xc]
00412578: ldr      r3, [pc, #0x318] ; =005ebad8 .rdata:005ebad8
0041257a: str      r3, [r4, #0x10]
0041257c: ldr      r3, [pc, #0x310] ; =005e2c74 .rdata:005e2c74
0041257e: str      r3, [r4, #0x14]
00412580: ldr      r3, [pc, #0x308] ; =005e1cb4 .rdata:005e1cb4
00412582: str      r3, [r4, #0x18]
00412584: ldr      r3, [pc, #0x300] ; =005e2c74 .rdata:005e2c74
00412586: str      r3, [r4, #0x1c]
00412588: ldr      r3, [pc, #0x2f8] ; =005e23d0 .rdata:005e23d0
0041258a: str      r3, [r4, #0x20]
0041258c: ldr      r3, [pc, #0x2f0] ; =005e2544 .rdata:005e2544
0041258e: str      r3, [r4, #0x24]
00412590: ldr      r3, [pc, #0x2e8] ; =005ebad8 .rdata:005ebad8
00412592: str      r3, [r4, #0x28]
00412594: ldr      r3, [pc, #0x2e0] ; =005e0014 .rdata:005e0014
00412596: str      r3, [r4, #0x2c]
00412598: ldr      r3, [pc, #0x2d8] ; =005e260c .rdata:005e260c
0041259a: str      r3, [r4, #0x30]
0041259c: ldr      r3, [pc, #0x2d0] ; =005e1954 .rdata:005e1954
0041259e: str      r3, [r4, #0x34]
004125a0: ldr      r3, [pc, #0x2c8] ; =005e2e28 .rdata:005e2e28
004125a2: str      r3, [r4, #0x38]
004125a4: ldr      r3, [pc, #0x2c0] ; =005e30c0 .rdata:005e30c0
004125a6: strd     r3, r7, [r4, #0x3c]
004125aa: ldr      r3, [pc, #0x2b8] ; =005e3598 '}~A'
004125ac: strd     r7, r7, [r4, #0x44]
004125b0: str      r7, [r4, #0x4c]
004125b2: str      r3, [r4]
004125b4: ldr      r3, [pc, #0x2a8] ; =005e28c4 '!+A'
004125b6: str      r3, [r4, #4]
004125b8: ldr      r3, [pc, #0x2a0] ; =005e41b8 .rdata:005e41b8
004125ba: str      r3, [r4, #8]
004125bc: ldr      r3, [pc, #0x298] ; =005e0a54 .rdata:005e0a54
004125be: str      r3, [r4, #0xc]
004125c0: ldr      r3, [pc, #0x290] ; =005e42d8 .rdata:005e42d8
004125c2: str      r3, [r4, #0x10]
004125c4: ldr      r3, [pc, #0x288] ; =005e1d24 .rdata:005e1d24
004125c6: str      r3, [r4, #0x14]
004125c8: ldr      r3, [pc, #0x280] ; =005e3bf8 ']tA'
004125ca: str      r3, [r4, #0x18]
004125cc: ldr      r3, [pc, #0x278] ; =005e1148 .rdata:005e1148
004125ce: str      r3, [r4, #0x1c]
004125d0: ldr      r3, [pc, #0x270] ; =005e4320 .rdata:005e4320
004125d2: str      r3, [r4, #0x20]
004125d4: ldr      r3, [pc, #0x268] ; =005e40f0 .rdata:005e40f0
004125d6: str      r3, [r4, #0x24]
004125d8: ldr      r3, [pc, #0x260] ; =005e3008 'qyA'
004125da: str      r3, [r4, #0x28]
004125dc: ldr      r3, [pc, #0x258] ; =005e2d9c .rdata:005e2d9c
004125de: str      r3, [r4, #0x2c]
004125e0: ldr      r3, [pc, #0x250] ; =005e1b8c .rdata:005e1b8c
004125e2: str      r3, [r4, #0x30]
004125e4: ldr      r3, [pc, #0x248] ; =005e1f68 .rdata:005e1f68
004125e6: str      r3, [r4, #0x34]
004125e8: ldr      r3, [pc, #0x240] ; =005e0860 .rdata:005e0860
004125ea: str      r3, [r4, #0x38]
004125ec: ldr      r3, [pc, #0x238] ; =005e1dfc .rdata:005e1dfc
004125ee: str      r3, [r4, #0x3c]
004125f0: bl       #0x42e250
004125f4: movw     r3, #0x20d8
004125f8: str      r7, [r4, r3]
004125fa: adds     r3, r3, #4
004125fc: str      r7, [r4, r3]
004125fe: movw     r3, #0x20e0
00412602: str      r7, [r4, r3]
00412604: adds     r3, r3, #4
00412606: str      r7, [r4, r3]
00412608: movw     r3, #0x20e8
0041260c: adds     r2, r4, r3
0041260e: ldr      r3, [pc, #0x214] ; =005e4f30 .rdata:005e4f30
00412610: movs     r5, #1
00412612: strd     r3, r7, [r2]
00412616: movw     r3, #0x214c
0041261a: strb     r5, [r2, #8]
0041261c: str      r7, [r2, #0xc]
0041261e: strb     r5, [r2, #0x10]
00412620: str      r7, [r2, #0x14]
00412622: strb     r5, [r2, #0x18]
00412624: strd     r7, r7, [r2, #0x1c]
00412628: strd     r7, r7, [r2, #0x24]
0041262c: strd     r7, r7, [r2, #0x2c]
00412630: strd     r7, r7, [r2, #0x34]
00412634: strd     r7, r7, [r2, #0x3c]
00412638: strd     r7, r7, [r2, #0x44]
0041263c: strb.w   r5, [r2, #0x4c]
00412640: strd     r7, r7, [r2, #0x50]
00412644: add.w    r1, r4, #0x2140
00412648: add      r3, r4
0041264a: movs     r2, #0x64
0041264c: strd     r7, r7, [r1]
00412650: str      r7, [r1, #8]
00412652: str      r2, [r3, #0xc]
00412654: movs     r2, #2
00412656: strd     r2, r7, [r3, #0x10]
0041265a: movs     r2, #6
0041265c: strd     r2, r7, [r3, #0x18]
00412660: strb     r7, [r3]
00412662: str      r7, [r3, #4]
00412664: strb     r5, [r3, #8]
00412666: strd     r7, r7, [r3, #0x20]
0041266a: strd     r7, r7, [r3, #0x28]
0041266e: str      r7, [r3, #0x30]
00412670: movw     r3, #0x2184
00412674: add.w    sl, r4, r3
00412678: ldr      r3, [pc, #0x1a4] ; =005e3e28 '!$A'
0041267a: movw     r2, #0x2188
0041267e: add.w    r0, r4, #0x2440
00412682: str.w    r3, [sl]
00412686: ldr      r3, [pc, #0x194] ; =005e2b58 'A$A'
00412688: str      r3, [r4, r2]
0041268a: ldr      r3, [pc, #0x18c] ; =005e3fe4 'A$A'
0041268c: adds     r2, r2, #4
0041268e: str      r3, [r4, r2]
00412690: ldr      r2, [pc, #0x180] ; =005e340c 'A$A'
00412692: movw     r3, #0x2190
00412696: str      r2, [r4, r3]
00412698: adds     r3, r3, #4
0041269a: str      r2, [r4, r3]
0041269c: ldr      r3, [pc, #0x170] ; =005e2f3c 'A$A'
0041269e: movw     r2, #0x2198
004126a2: str      r3, [r4, r2]
004126a4: strb.w   r7, [r1, #0xa0]
004126a8: strd     r7, r7, [r1, #0xa4]
004126ac: strd     r7, r7, [r1, #0xac]
004126b0: strd     r7, r7, [r1, #0x2f4]
004126b4: bl       #0x430dbc
004126b8: ldr      r3, [pc, #0x150] ; =000167d0 
004126ba: strb     r7, [r4, r3]
004126bc: ldr      r3, [pc, #0x148] ; =000167d1 
004126be: strb     r5, [r4, r3]
004126c0: ldr      r3, [pc, #0x140] ; =000167d2 
004126c2: strb     r7, [r4, r3]
004126c4: ldr      r3, [pc, #0x138] ; =000167d4 
004126c6: str      r7, [r4, r3]
004126c8: ldr      r3, [pc, #0x130] ; =000167d8 
004126ca: ldr.w    sb, [pc, #0x12c] ; =000167dc 
004126ce: ldr      r1, [pc, #0x124] ; =005669fc 'CCameraEngine::CCameraEngine()'
004126d0: ldr      r0, [pc, #0x11c] ; =005e1314 .rdata:005e1314
004126d2: str      r7, [r4, r3]
004126d4: add.w    r3, sb, #4
004126d8: strb     r5, [r4, r3]
004126da: str.w    r7, [r4, sb]
004126de: bl       #0x426700
004126e2: movw     r3, #0x2438
004126e6: adds     r0, r4, r3
004126e8: bl       #0x411e14
004126ec: str      r0, [r6]
004126ee: cmp      r0, #0
004126f0: movw     r8, #0x2148
004126f4: bne      #0x412778
004126f6: movs     r1, #0x54
004126f8: movs     r0, #0x45
004126fa: str      r5, [sp]
004126fc: bl       #0x426a24
00412700: cbz      r0, #0x41270e
00412702: mov      r1, sp
00412704: bl       #0x426c00
00412708: ldr      r5, [sp]
0041270a: mov      r3, r0
0041270c: b        #0x412710
0041270e: movs     r3, #0
00412710: cbnz     r3, #0x412716
00412712: movs     r5, #2
00412714: b        #0x412726
00412716: cbz      r5, #0x412722
00412718: mov      r0, r3
0041271a: ldr      r3, [r3]
0041271c: ldr      r3, [r3, #0x28]
0041271e: blx      r3
00412720: b        #0x412726
00412722: str      r3, [r4, #0x40]
00412724: movs     r5, #0
00412726: str      r5, [r6]
00412728: cbnz     r5, #0x41276e
0041272a: ldr      r1, [pc, #0xc0] ; =000186f8 
0041272c: ldr      r7, [r4, #0x40]
0041272e: movs     r5, #0
00412730: movs     r0, #0x57
00412732: str      r5, [sp]
00412734: bl       #0x426a24
00412738: cbz      r0, #0x41274c
0041273a: mov      r3, sp
0041273c: mov      r2, r7
0041273e: add.w    r1, r4, #0x50
00412742: bl       #0x4318d0
00412746: ldr      r5, [sp]
00412748: mov      r3, r0
0041274a: b        #0x41274e
0041274c: movs     r3, #0
0041274e: str.w    r3, [r4, r8]
00412752: cbnz     r3, #0x412758
00412754: movs     r5, #2
00412756: b        #0x412764
00412758: cbz      r5, #0x412764
0041275a: mov      r0, r3
0041275c: ldr      r3, [r3]
0041275e: ldr.w    r3, [r3, #0x7d8]
00412762: blx      r3
00412764: str      r5, [r6]
00412766: cbz      r5, #0x412778
00412768: ldr      r1, [pc, #0x7c] ; =00566a20 'CCameraSettingsBaseFactory::CreateInstance(m_pCameraSettings) failed: %d'
0041276a: ldr      r0, [pc, #0x78] ; =005e3060 .rdata:005e3060
0041276c: b        #0x412772
0041276e: ldr      r1, [pc, #0x70] ; =00566a6c 'CQMobiCaTBaseFactory::CreateInstance(m_pQMobiCaT) failed: %d'
00412770: ldr      r0, [pc, #0x68] ; =005dfee4 .rdata:005dfee4
00412772: mov      r2, r5
00412774: bl       #0x426700
00412778: ldr      r3, [r6]
0041277a: cbnz     r3, #0x412798
0041277c: ldr.w    r0, [r4, r8]
00412780: bl       #0x41fef0
00412784: str.w    r0, [r4, sb]
00412788: cbnz     r0, #0x412798
0041278a: ldr      r1, [pc, #0x4c] ; =00566aac 'CIcarosDmftDriver_QC::New failed: %d'
