00453122: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00453126: ldr      r5, [pc, #0xc] ; =fffffefa 
00453128: mov      r0, r5
0045312a: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
0045312e: ldr      r0, [pc, #4] ; =fffffefa 
00453130: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00453134: mrc2     p15, #7, apsr_nzcv, c10, c15, #7
00453138: mrc2     p15, #7, apsr_nzcv, c14, c15, #7
0045313c: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
00453140: add.w    fp, sp, #0x18
00453144: ldr      r0, [r1, #4]
00453146: movs     r4, #1
00453148: mov      r6, r3
0045314a: mov      r7, r2
0045314c: mov      r8, r1
0045314e: cbnz     r0, #0x45315e
00453150: movw     r0, #0xa0a0
00453154: movt     r0, #0x57 ; =0057a0a0 '#NIPS3A# *** ERROR! *** NIPS3A Init: CDCC data not available (ptr: 0x%08x) ###'
00453158: movs     r1, #0
0045315a: bl       #0x442b80
0045315e: ldr      r0, [r7, #4]
00453160: cbnz     r0, #0x453170
00453162: movw     r0, #0xa0f0
00453166: movt     r0, #0x57 ; =0057a0f0 '#NIPS3A# * Warning * NIPS3A Init: NVM data not available (ptr: 0x%08x) ###'
0045316a: movs     r1, #0
0045316c: bl       #0x442b80
00453170: ldr      r0, [r6, #4]
00453172: cbnz     r0, #0x453182
00453174: movw     r0, #0xa140
00453178: movt     r0, #0x57 ; =0057a140 '#NIPS3A# *** ERROR! *** NIPS3A Init: DFC data not available (ptr: 0x%08x) ###'
0045317c: movs     r1, #0
0045317e: bl       #0x442b80
00453182: ldr      r5, [sp, #0x20]
00453184: ldr      r3, [r5, #4]
00453186: cbnz     r3, #0x453196
00453188: movw     r0, #0xa190
0045318c: movt     r0, #0x57 ; =0057a190 '#NIPS3A# * Warning * NIPS3A Init: FlashNVM data not available (ptr: 0x%08x) ###'
00453190: movs     r1, #0
00453192: bl       #0x442b80
00453196: ldr      r1, [sp, #0x24]
00453198: ldrd     r2, r3, [r1, #4]
0045319c: cmp      r2, r3
0045319e: ldrh     r2, [r1, #0xe]
004531a0: ldrh     r3, [r1, #0xc]
004531a2: ldr      r1, [sp, #0x28]
004531a4: it       hi
004531a6: movhi    r4, #0
004531a8: cmp      r3, r2
004531aa: ldrd     r2, r3, [r1, #4]
004531ae: it       hi
004531b0: movhi    r4, #0
004531b2: cmp      r2, r3
004531b4: ldrh     r2, [r1, #0xe]
004531b6: ldrh     r3, [r1, #0xc]
004531b8: ldr      r1, [sp, #0x2c]
004531ba: it       hi
004531bc: movhi    r4, #0
004531be: cmp      r3, r2
004531c0: ldrd     r2, r3, [r1, #4]
004531c4: it       hi
004531c6: movhi    r4, #0
004531c8: cmp      r2, r3
004531ca: ldrh     r2, [r1, #0xe]
004531cc: ldrh     r3, [r1, #0xc]
004531ce: it       hi
004531d0: movhi    r4, #0
004531d2: cmp      r3, r2
004531d4: ldr      r2, [sp, #0x30]
004531d6: it       hi
004531d8: movhi    r4, #0
004531da: ldrsh.w  r3, [r2, #6]
004531de: cmn.w    r3, #1
004531e2: blt      #0x453202
004531e4: ldrsh.w  r3, [r2, #4]
004531e8: cmn.w    r3, #1
004531ec: blt      #0x453202
004531ee: ldrsh.w  r3, [r2, #8]
004531f2: cmn.w    r3, #1
004531f6: blt      #0x453202
004531f8: ldrsh.w  r3, [r2, #0xa]
004531fc: cmn.w    r3, #1
00453200: bge      #0x453204
00453202: movs     r4, #0
00453204: ldr      r2, [sp, #0x34]
00453206: ldrb     r3, [r2, #6]
00453208: cmp      r3, #1
0045320a: ldrb     r3, [r2, #7]
0045320c: it       lo
0045320e: movlo    r4, #0
00453210: cmp      r3, #1
00453212: ldrb     r3, [r2, #4]
00453214: it       lo
00453216: movlo    r4, #0
00453218: cmp      r3, #1
0045321a: ldrh     r3, [r2, #8]
0045321c: it       lo
0045321e: movlo    r4, #0
00453220: cmp      r3, #1
00453222: ldrh     r3, [r2, #0xa]
00453224: it       lo
00453226: movlo    r4, #0
00453228: cmp      r3, #1
0045322a: ldrh     r3, [r2, #0xc]
0045322c: it       lo
0045322e: movlo    r4, #0
00453230: cmp      r3, #1
00415c20: b        #0x415b86
00415c22: ldr      r3, [sp, #0x18]
00415c24: mov      r0, r3
00415c26: ldr      r3, [r3]
00415c28: ldr      r3, [r3]
00415c2a: blx      r3
00415c2c: ldr      r1, [pc, #0x3a4] ; =00569380 'VFEConfigurer.Configure() return result %d'
00415c2e: mov      r4, r0
00415c30: ldr      r0, [pc, #0x3e4] ; =005e23c0 .rdata:005e23c0
00415c32: mov      r2, r4
00415c34: bl       #0x426700
00415c38: movs     r3, #4
00415c3a: str      r3, [r5, r6]
00415c3c: movs     r3, #0
00415c3e: str.w    r3, [r5, r8]
00415c42: ldr.w    r3, [r5, sb]
00415c46: add      r1, sp, #0x30
00415c48: mov      r0, r3
00415c4a: ldr      r3, [r3]
00415c4c: ldr      r3, [r3, #0x2c]
00415c4e: blx      r3
00415c50: ldr      r3, [sp, #0x4c]
00415c52: ldr      r1, [r5, r6]
00415c54: cmp      r3, #2
00415c56: it       ls
00415c58: movls    r3, #2
00415c5a: adds     r3, r3, #2
00415c5c: str      r3, [r5, r7]
00415c5e: ldr.w    r3, [r5, sl]
00415c62: mov      r0, r3
00415c64: ldr      r3, [r3]
00415c66: ldr.w    r3, [r3, #0x484]
00415c6a: blx      r3
00415c6c: ldr      r0, [pc, #0x3a4] ; =005e04a0 .rdata:005e04a0
00415c6e: b        #0x415ad0
00415c70: ldr      r0, [pc, #0x39c] ; =005e46b4 .rdata:005e46b4
00415c72: ldr      r1, [pc, #0x354] ; =005693ac 'Error configurer Sensor exposure gain and LC with result %d'
00415c74: b        #0x415b86
00415c76: ldr      r1, [pc, #0x394] ; =00569728 'Error counting post-flash skip frame'
00415c78: ldr      r0, [pc, #0x38c] ; =005e4090 .rdata:005e4090
00415c7a: bl       #0x426700
00415c7e: b        #0x415856
00415c80: cmp      r3, #4
00415c82: bne.w    #0x41585a
00415c86: ldr.w    r3, [r5, r8]
00415c8a: ldr      r0, [pc, #0x378] ; =005e3b78 .rdata:005e3b78
00415c8c: ldr      r1, [pc, #0x2e8] ; =005695e8 'm_FlashTriggerCapture State =%d, nFramesToSkip=%d, nFramesSkipped=%d'
00415c8e: str      r3, [sp]
00415c90: ldr      r3, [r5, r7]
00415c92: movs     r2, #4
00415c94: bl       #0x426700
00415c98: ldr.w    r3, [r5, r8]
00415c9c: ldr      r2, [r5, r7]
00415c9e: cmp      r3, r2
00415ca0: bhs      #0x415ca8
00415ca2: adds     r3, r3, #1
00415ca4: str.w    r3, [r5, r8]
00415ca8: ldr.w    r1, [r5, r8]
00415cac: subs     r3, r2, #3
00415cae: cmp      r1, r3
00416bb0: ldr      r3, [r3]
00416bb2: ldr      r3, [r3]
00416bb4: blx      r3
00416bb6: ldr      r1, [pc, #0xe0] ; =0056a048 'FrameSkipConfigurer Configurer() result = '
00416bb8: mov      r6, r0
00416bba: ldr      r0, [pc, #0xd8] ; =005e44d4 .rdata:005e44d4
00416bbc: mov      r2, r6
00416bbe: bl       #0x426700
00416bc2: ldr      r2, [sp, #0x12c]
00416bc4: movs     r3, #1
00416bc6: str      r3, [r5, r4]
00416bc8: ldr      r3, [sp, #0x124]
00416bca: add.w    r4, r5, #0x21c0
00416bce: str      r2, [r4]
00416bd0: ldr      r2, [sp, #0x128]
00416bd2: str      r3, [r4, #0x10]
00416bd4: movs     r3, #2
00416bd6: strd     r2, sb, [r4, #4]
00416bda: ldr      r2, [sp, #0x120]
00416bdc: str      r3, [r4, #0x14]
00416bde: ldr      r3, [r4, #-0x7c]
00416be2: mov.w    sl, #0
00416be6: str      r2, [r4, #0xc]
00416be8: mov      r0, r3
00416bea: str.w    sl, [r4, #0x18]
00416bee: ldr      r3, [r3]
00416bf0: movs     r1, #1
00416bf2: ldr.w    r3, [r3, #0x484]
00416bf6: blx      r3
00416bf8: ldrd     r2, r3, [r4, #0x14]
00416bfc: ldr      r1, [pc, #0x90] ; =0056a078 'Step 1 m_FlashTriggerCapture nFramesToSkip=%d, nFramesSkipped=%d'
00416bfe: ldr      r0, [pc, #0x8c] ; =005e2160 .rdata:005e2160
00416c00: bl       #0x426700
00416c04: cbz      r6, #0x416c12
00416c06: ldr      r1, [pc, #0x80] ; =0056a0c0 'Error when configuring flash for snapshot during OnCapture(), result =  %d'
00416c08: ldr      r0, [pc, #0x78] ; =005e4344 .rdata:005e4344
00416c0a: mov      r2, r6
00416c0c: bl       #0x426700
00416c10: b        #0x416c66
00416c12: ldrb.w   r1, [sp, #0x11]
00416c16: ldrb.w   r2, [sp, #0x10]
00416c1a: b        #0x416c20
00416c1c: mov.w    sl, #0
00416c20: cbnz     r1, #0x416c34
00416c22: ldr      r1, [r5, r7]
00416c24: cbz      r1, #0x416c34
00416c26: cbz      r2, #0x416c34
00416c28: cmp.w    sb, #0
00416c2c: bne      #0x416c66
00416c2e: b        #0x416c34
00416c30: mov.w    sl, #0
00416c34: ldr      r3, [sp, #0x12c]
00416c36: ldr.w    r4, [r5, r8]
00416c3a: ldr      r2, [sp, #0x120]
00416c3c: str      r3, [sp, #4]
00416c3e: ldr      r3, [sp, #0x128]
0041fb0c: b        #0x41fb4e
0041fb0e: ldr.w    r3, [r5, sb]
0041fb12: add      r2, sp, #4
0041fb14: add      r1, sp, #8
0041fb16: mov      r0, r3
0041fb18: ldr      r3, [r3]
0041fb1a: ldr.w    r3, [r3, #0x320]
0041fb1e: blx      r3
0041fb20: ldrd     r2, r3, [sp, #4]
0041fb24: cmp      r3, r2
0041fb26: bls      #0x41fb2c
0041fb28: mov      r2, r3
0041fb2a: str      r3, [sp, #4]
0041fb2c: ldr      r1, [pc, #0x11c] ; =005700a0 'Number of frames for flash bracketing to skip between frames is %d '
0041fb2e: ldr      r0, [pc, #0x118] ; =005e0100 .rdata:005e0100
0041fb30: bl       #0x426700
0041fb34: ldrb.w   r3, [sp, #0x28]
0041fb38: cbnz     r3, #0x41fb52
0041fb3a: ldr      r1, [pc, #0x108] ; =005700e4 'Flash bracketing not supported by sensor driver'
0041fb3c: ldr      r0, [pc, #0x100] ; =005e0710 .rdata:005e0710
0041fb3e: bl       #0x426700
0041fb42: ldr      r3, [r5]
0041fb44: movs     r1, #0
0041fb46: mov      r0, r5
0041fb48: ldr.w    r3, [r3, #0x180]
0041fb4c: blx      r3
0041fb4e: cmp      r4, #0
0041fb50: bne      #0x41fc12
0041fb52: ldr      r3, [r5, #0x50]
0041fb54: add.w    r6, r5, #0x50
0041fb58: mov      r1, sp
0041fb5a: ldr.w    r3, [r3, #0x184]
0041fb5e: mov      r0, r6
0041fb60: blx      r3
0041fb62: mov      r4, r0
0041fb64: cbz      r4, #0x41fb6c
0041fb66: ldr      r1, [pc, #0xd4] ; =00570114 'm_properties.GetFlashBracketingEnabled() failed with result %d'
0041fb68: ldr      r0, [pc, #0xcc] ; =005e3050 .rdata:005e3050
0041fb6a: b        #0x41fb88
0041fb6c: ldrb.w   r3, [sp]
0041fb70: cmp      r3, #1
0041fb72: bne      #0x41fc12
0041fb74: ldr      r3, [r5, #0x50]
0041fb76: add      r1, sp, #0xc
0041fb78: mov      r0, r6
0041fb7a: ldr.w    r3, [r3, #0x188]
0041fb7e: blx      r3
0041fb80: mov      r4, r0
0041fb82: cbz      r4, #0x41fb90
0041fb84: ldr      r1, [pc, #0xac] ; =00570158 'm_properties.GetNumberOfBracketingFlashes() failed with result %d'
0041fb86: ldr      r0, [pc, #0xa8] ; =005e2f0c .rdata:005e2f0c
0041fb88: mov      r2, r4
005429d0: movw     r3, #0x28bc
005429d4: movt     r3, #0x60 ; =006028bc .data:006028bc
005429d8: ldr      r3, [r3]
005429da: tst.w    r3, #0x800
005429de: beq      #0x542a46
005429e0: movw     r3, #0x8bf8
005429e4: movt     r3, #0x59 ; =00598bf8 'Preflash started or waiting for flash snapshot,skip the frame.'
005429e8: movw     r2, #0x8848
005429ec: movt     r2, #0x59 ; =00598848 '..\\..\\src\\CAWBElfs.cpp'
005429f0: movs     r1, #3
005429f2: str      r3, [sp]
005429f4: movw     r3, #0x4ff
005429f8: movs     r0, #1
005429fa: bl       #0x543bf4
005429fe: mov      r0, r4
00542a00: pop.w    {r1, r2, r3, r4, fp, pc}
00542a04: ldr.w    r3, [r0, #0x6a4]
00542a08: cbz      r3, #0x542a44
00542a0a: subs     r3, r3, #1
00542a0c: str.w    r3, [r0, #0x6a4]
00542a10: movw     r3, #0x28bc
00542a14: movt     r3, #0x60 ; =006028bc .data:006028bc
00542a18: ldr      r3, [r3]
00542a1a: tst.w    r3, #0x800
00542a1e: beq      #0x542a46
00542a20: movw     r3, #0x8cb8
00542a24: movt     r3, #0x59 ; =00598cb8 'Post snapshot, skip the frame.'
00542a28: movw     r2, #0x8848
00542a2c: movt     r2, #0x59 ; =00598848 '..\\..\\src\\CAWBElfs.cpp'
00542a30: movs     r1, #3
00542a32: str      r3, [sp]
00542a34: movw     r3, #0x504
00542a38: movs     r0, #1
00542a3a: bl       #0x543bf4
00542a3e: mov      r0, r4
00542a40: pop.w    {r1, r2, r3, r4, fp, pc}
00542a44: movs     r4, #0
