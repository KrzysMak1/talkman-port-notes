0051a6b4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0051a6b8: add.w        fp, sp, #0x1c
0051a6bc: vpush        {d8, d9}
0051a6c0: sub          sp, #0x44
0051a6c2: mov          sl, r0
0051a6c4: ldr.w        r4, [sl, #4]
0051a6c8: str          r3, [sp, #0x40]
0051a6ca: movs         r3, #0
0051a6cc: str          r3, [sp, #0x14]
0051a6ce: ldr          r3, [sp, #0x8c]
0051a6d0: vmov         s0, r4
0051a6d4: ldr.w        r4, [sl, #8]
0051a6d8: ldrb.w       r5, [sp, #0x78]
0051a6dc: vldr         s5, [r3]
0051a6e0: vcvt.f32.u32 s0, s0
0051a6e4: movs         r0, #1
0051a6e6: mov          r6, r1
0051a6e8: vmul.f32     s0, s0, s5
0051a6ec: movs         r7, #0
0051a6ee: vldr         s4, [r2, #0x18]
0051a6f2: vldr         s17, [r2, #0x1c]
0051a6f6: vldr         s18, [r2, #0x10]
0051a6fa: vcvt.u32.f32 s0, s0
0051a6fe: vldr         s19, [r2, #0x14]
0051a702: ldr.w        lr, [pc, #0xc8] ; literal 0x1001001a
0051a706: vmov         r3, s0
0051a70a: vmov         s0, r4
0051a70e: ldr          r4, [pc, #0xb8] ; literal 0x3040f
0051a710: strd         r7, r3, [sp, #0x18]
0051a714: str          r2, [sp, #0x34]
0051a716: str          r6, [sp, #0x3c]
0051a718: vcvt.f32.u32 s0, s0
0051a71c: str          r0, [sp, #0x24]
0051a71e: str          r0, [sp, #0x10]
0051a720: mov          sb, r0
0051a722: vmul.f32     s0, s0, s5
0051a726: vcvt.u32.f32 s0, s0
0051a72a: vmov         r3, s0
0051a72e: str          r3, [sp, #0x20]
0051a730: ldr.w        r3, [sl, #0x10]
0051a734: vmov         s0, r3
0051a738: vcvt.f32.u32 s0, s0
0051a73c: vmul.f32     s0, s0, s5
0051a740: vcvt.u32.f32 s0, s0
0051a744: vmov         r3, s0
0051a748: str          r3, [sp, #0x2c]
0051a74a: ldr.w        r3, [sl, #0xc]
0051a74e: vmov         s0, r3
0051a752: vcvt.f32.u32 s0, s0
0051a756: vmul.f32     s0, s0, s5
0051a75a: vcvt.u32.f32 s0, s0
0051a75e: vmov         r3, s0
0051a762: str          r3, [sp, #0x28]
0051a764: add.w        r3, r1, #0x8000
0051a768: ldr.w        r8, [r3]
0051a76c: movs         r3, #0
0051a76e: str          r3, [sp, #0x30]
0051a770: lsls         r3, r0, #0x1c
0051a772: adds         r3, #0x18
0051a774: ldr          r1, [pc, #0x4c] ; literal 0x3030b
0051a776: cmp          r5, #1
0051a778: ldr          r5, [pc, #0x44] ; literal 0x4002000a
0051a77a: str          r3, [sp, #0x38]
0051a77c: bne.w        #0x51aa22
0051a780: ldr          r2, [pc, #0x38] ; literal 0x30408
0051a782: cmp          r8, r2
0051a784: beq          #0x51a7a8
0051a786: cmp          r8, r1
0051a788: beq          #0x51a7a8
0051a78a: cmp          r8, r4
0051a78c: beq          #0x51a7a8
0051a78e: cmp          r8, r3
0051a790: beq          #0x51a7a8
0051a792: cmp          r8, lr
0051a794: beq          #0x51a7a8
0051a796: ldr          r3, [pc, #0x20] ; literal 0x1001001b
0051a798: cmp          r8, r3
0051a79a: beq          #0x51a7a8
0051a79c: cmp          r8, r5
0051a79e: beq          #0x51a7a8
0051a7a0: cmp.w        r8, #0x60000000
0051a7a4: bne.w        #0x51a916
0051a7a8: ldrd         r2, sb, [sp, #0x1c]
0051a7ac: vldr         s16, [pc, #4]
0051a7b0: b            #0x51a7d0
0051a7b2: trap         
0051a7b4: movs         r0, r0
0051a7b6: cmn          r0, r1
0051a7b8: movs         r3, r3
0051a7ba: asrs         r1, r0, #0x20
0051a7bc: lsls         r0, r1, #0x10
0051a7be: movs         r3, r0
0051a7c0: movs         r2, r1
0051a7c2: ands         r2, r0
0051a7c4: lsls         r3, r1, #0xc
0051a7c6: movs         r3, r0
0051a7c8: lsls         r7, r1, #0x10
0051a7ca: movs         r3, r0
0051a7cc: movs         r2, r3
0051a7ce: asrs         r1, r0, #0x20
0051a7d0: ldr          r1, [pc, #0x3b4] ; literal 0x58ae88 BF Single window fovWidth=%d statsWidth=%d  horizontalClipRatio*100 = %d
0051a7d2: ldr          r0, [pc, #0x3b0] ; literal 0x5ee968
0051a7d4: vmov         s0, r2
0051a7d8: vmov         s1, sb
0051a7dc: vcvt.f32.u32 s0, s0
0051a7e0: vcvt.f32.u32 s1, s1
0051a7e4: vmul.f32     s2, s0, s4
0051a7e8: vmul.f32     s3, s1, s17
0051a7ec: vldr         s0, [pc, #0x328]
0051a7f0: vsub.f32     s1, s2, s0
0051a7f4: vmul.f32     s2, s4, s16
0051a7f8: vcvt.u32.f32 s1, s1
0051a7fc: vldr         s0, [pc, #0x314]
0051a800: vsub.f32     s0, s3, s0
0051a804: vcvt.u32.f32 s2, s2
0051a808: vcvt.u32.f32 s0, s0
0051a80c: vmov         r7, s1
0051a810: vmov         r5, s0
0051a814: vmov         r4, s2
0051a818: mov          r3, r7
0051a81a: strd         r5, r7, [sp, #0x14]
0051a81e: str          r4, [sp]
0051a820: bl           #0x426700
0051a824: vmul.f32     s0, s17, s16
0051a828: ldr          r1, [pc, #0x354] ; literal 0x58b008 BF Single window fovHeight=%d statsHeight=%d verticalClipRatio*100=%d
0051a82a: ldr          r0, [pc, #0x350] ; literal 0x5ee928
0051a82c: mov          r3, r5
0051a82e: vcvt.u32.f32 s0, s0
0051a832: mov          r2, sb
0051a834: vmov         r4, s0
0051a838: str          r4, [sp]
0051a83a: bl           #0x426700
0051a83e: ldr          r3, [sp, #0x8c]
0051a840: vldr         s0, [pc, #0x334]
0051a844: vldr         s1, [r3]
0051a848: vcmp.f32     s1, s0
0051a84c: vmrs         apsr_nzcv, fpscr
0051a850: bne          #0x51a878
0051a852: movw         r3, #0x235
0051a856: adds         r1, r7, r3
0051a858: ldr          r3, [pc, #0x318] ; literal 0xe79372e3
0051a85a: umull        r3, r2, r1, r3
0051a85e: movw         r3, #0x5d3
0051a862: lsrs         r4, r2, #9
0051a864: adds         r1, r5, r3
0051a866: ldr          r3, [pc, #0x308] ; literal 0x5f664343
0051a868: umull        r3, r2, r1, r3
0051a86c: subs         r3, r1, r2
0051a86e: add.w        r3, r2, r3, lsr #1
0051a872: lsr.w        sb, r3, #0xa
0051a876: b            #0x51a8a2
0051a878: ldr          r2, [r6, #0x20]
0051a87a: ldr          r3, [pc, #0x2f0] ; literal 0x20d40
0051a87c: ldr          r1, [pc, #0x2e8] ; literal 0x58b358 CStatsBayerFocusConfiguration::GetRegionNumber VFE0 H = %d VFE0 V = %d VFE1 H = %d VFE1 V = %d
0051a87e: ldr          r0, [pc, #0x2e4] ; literal 0x5eea58
0051a880: add          r3, r2
0051a882: ldrh.w       r5, [r3, #0xa0]
0051a886: ldrh.w       sb, [r3, #0xa2]
0051a88a: ldrh.w       r4, [r3, #0xa4]
0051a88e: ldrh.w       r3, [r3, #0xa6]
0051a892: mov          r2, r5
0051a894: str          r4, [sp]
0051a896: str          r3, [sp, #4]
0051a898: mov          r3, sb
0051a89a: bl           #0x426700
0051a89e: add          r4, r5
0051a8a0: ldr          r5, [sp, #0x14]
0051a8a2: ldr          r3, [sp, #0x8c]
0051a8a4: mov          r2, r4
0051a8a6: str          r4, [sp, #0x10]
0051a8a8: vldr         s0, [r3]
0051a8ac: mov          r3, sb
0051a8ae: vmul.f32     s0, s0, s16
0051a8b2: vcvt.f64.f32 d0, s0
0051a8b6: vmov         r1, r0, d0
0051a8ba: str          r1, [sp]
0051a8bc: ldr          r1, [pc, #0x2a0] ; literal 0x58b050 BF Single window noOfHRegions=%d, noOfVRegions=%d rDsRatio*100=%d 
0051a8be: str          r0, [sp, #4]
0051a8c0: ldr          r0, [pc, #0x298] ; literal 0x5eea88
0051a8c2: bl           #0x426700
0051a8c6: ldr          r2, [r6, #0x20]
0051a8c8: ldr          r3, [pc, #0x23c] ; literal 0x21104
0051a8ca: ldrb         r2, [r2, r3]
0051a8cc: cbz          r2, #0x51a8e8
0051a8ce: ldr.w        r4, [sl]
0051a8d2: add          r2, sp, #0x10
0051a8d4: ldrb.w       r3, [sp, #0x78]
0051a8d8: ldr          r4, [r4, #0xc]
0051a8da: str          r2, [sp, #4]
0051a8dc: ldr          r2, [sp, #0x34]
0051a8de: mov          r1, r6
0051a8e0: mov          r0, sl
0051a8e2: str          r7, [sp, #0x18]
0051a8e4: str          r7, [sp]
0051a8e6: blx          r4
0051a8e8: ldr          r3, [sp, #0x8c]
0051a8ea: vldr         s0, [pc, #0x234]
0051a8ee: ldr          r7, [sp, #0x18]
0051a8f0: ldr          r1, [pc, #0x264] ; literal 0x58af80 (ratio %d/1000) Single window H %d V %d, Stats W %d H %d
0051a8f2: vldr         s1, [r3]
0051a8f6: ldr          r0, [pc, #0x25c] ; literal 0x5ee9d8
0051a8f8: ldr          r3, [sp, #0x10]
0051a8fa: str          r5, [sp, #8]
0051a8fc: vmul.f32     s0, s1, s0
0051a900: str          r7, [sp, #4]
0051a902: str.w        sb, [sp]
0051a906: vcvt.s32.f32 s0, s0
0051a90a: vmov         r2, s0
0051a90e: bl           #0x426700
0051a912: ldr          r0, [sp, #0x10]
0051a914: str          r0, [sp, #0x24]
0051a916: ldr          r4, [sp, #0x1c]
0051a918: mov          r1, r7
0051a91a: cbnz         r0, #0x51a91e
0051a91c: .byte        0xf9, 0xde
0051a91e: bl           #0x401484
0051a922: vmov         s0, r4
0051a926: ldr          r2, [sp, #0x2c]
0051a928: ldr          r7, [sp, #0x7c]
0051a92a: movw         r5, #0xfffe
0051a92e: vcvt.f32.u32 s0, s0
0051a932: mov          r6, r0
0051a934: mov          r0, sb
0051a936: vmul.f32     s0, s0, s18
0051a93a: vcvt.u32.f32 s0, s0
0051a93e: vmov         r3, s0
0051a942: add.w        r3, r3, r1, lsr #1
0051a946: add          r3, r2
0051a948: ldr          r1, [sp, #0x14]
0051a94a: adds         r3, #0x15
0051a94c: ands         r3, r5
0051a94e: strh         r3, [r7]
0051a950: cbnz         r0, #0x51a954
0051a952: .byte        0xf9, 0xde
0051a954: bl           #0x401484
0051a958: ldr          r3, [sp, #0x20]
0051a95a: ldr          r2, [sp, #0x18]
0051a95c: str.w        sb, [sp, #4]
0051a960: vmov         s0, r3
0051a964: ldr          r3, [sp, #0x28]
0051a966: vcvt.f32.u32 s0, s0
0051a96a: vmul.f32     s0, s0, s19
0051a96e: vcvt.u32.f32 s0, s0
0051a972: vmov         r4, s0
0051a976: add.w        r1, r4, r1, lsr #1
0051a97a: add          r1, r3
0051a97c: adds         r1, r1, #3
0051a97e: ands         r1, r5
0051a980: strh         r1, [r7, #2]
0051a982: and.w        r1, r6, r5
0051a986: adds         r4, r5, #1
0051a988: add          r1, r4
0051a98a: ldr          r3, [sp, #0x14]
0051a98c: strh         r1, [r7, #4]
0051a98e: and.w        r1, r0, r5
0051a992: add          r1, r4
0051a994: ldr          r0, [pc, #0x1b8] ; literal 0x5eea78
0051a996: strh         r1, [r7, #6]
0051a998: ldr          r1, [pc, #0x1b0] ; literal 0x58b0f8 BF statsWidth=%d noOfHRegions=%d statsHeight=%d noOfVRegions=%d
0051a99a: str          r3, [sp]
0051a99c: ldr          r3, [sp, #0x24]
0051a99e: bl           #0x426700
0051a9a2: ldrd         r3, r2, [sp, #0x28]
0051a9a6: ldr          r1, [pc, #0x1a0] ; literal 0x58b138 BF firstPixel=%d firstLine=%d
0051a9a8: ldr          r0, [pc, #0x198] ; literal 0x5ee9a8
0051a9aa: adds         r3, r3, #1
0051a9ac: adds         r2, r2, #1
0051a9ae: bl           #0x426700
0051a9b2: ldrh         r3, [r7, #6]
0051a9b4: ldrh         r2, [r7]
0051a9b6: ldr          r1, [pc, #0x188] ; literal 0x58b094 BF  rgnHOffset=%d rgnWidth=%d rgnVOffset=%d rgnHeight=%d
0051a9b8: adds         r3, r3, #1
0051a9ba: str          r3, [sp, #4]
0051a9bc: ldrh         r3, [r7, #2]
0051a9be: ldr          r0, [pc, #0x17c] ; literal 0x5ee938
0051a9c0: str          r3, [sp]
0051a9c2: ldrh         r3, [r7, #4]
0051a9c4: adds         r3, r3, #1
0051a9c6: bl           #0x426700
0051a9ca: ldr          r3, [sp, #0x10]
0051a9cc: ldr          r0, [sp, #0x80]
0051a9ce: add.w        r2, sb, #0xff
0051a9d2: adds         r3, #0xff
0051a9d4: strb         r3, [r0]
0051a9d6: ldr          r3, [sp, #0x84]
0051a9d8: strb         r2, [r3]
0051a9da: ldr          r3, [pc, #0x15c] ; literal 0x30408
0051a9dc: cmp          r8, r3
0051a9de: beq          #0x51aaa4
0051a9e0: ldr          r3, [pc, #0x150] ; literal 0x3030b
0051a9e2: cmp          r8, r3
0051a9e4: beq          #0x51aaa4
0051a9e6: ldr          r3, [pc, #0x148] ; literal 0x3040f
0051a9e8: cmp          r8, r3
0051a9ea: beq          #0x51aaa4
0051a9ec: ldr          r3, [pc, #0x13c] ; literal 0x4002000a
0051a9ee: cmp          r8, r3
0051a9f0: beq          #0x51aa90
0051a9f2: ldr          r3, [sp, #0x38]
0051a9f4: cmp          r8, r3
0051a9f6: beq          #0x51aa90
0051a9f8: ldr          r3, [pc, #0x12c] ; literal 0x1001001a
0051a9fa: cmp          r8, r3
0051a9fc: beq          #0x51aa90
0051a9fe: ldr          r3, [pc, #0x124] ; literal 0x1001001b
0051aa00: cmp          r8, r3
0051aa02: beq          #0x51aa90
0051aa04: cmp.w        r8, #0x60000000
0051aa08: bne          #0x51aacc
0051aa0a: ldrh         r3, [r7, #4]
0051aa0c: movw         r2, #0x235
0051aa10: cmp          r3, r2
0051aa12: it           hi
0051aa14: movhi        r3, r2
0051aa16: cmp          r3, #9
0051aa18: it           lo
0051aa1a: movlo        r3, #9
0051aa1c: movw         r2, #0x5d3
0051aa20: b            #0x51aaba
0051aa22: ldrd         r4, r3, [sp, #0x1c]
0051aa26: vldr         s2, [pc, #0xf8]
0051aa2a: vldr         s18, [pc, #0xf0]
0051aa2e: ldrh.w       sb, [r2, #4]
0051aa32: vmov         s0, r4
0051aa36: vmov         s1, r3
0051aa3a: vcvt.f32.u32 s3, s0
0051aa3e: vcvt.f32.u32 s4, s1
0051aa42: vldr         s0, [pc, #0xd4]
0051aa46: vsub.f32     s0, s3, s0
0051aa4a: vldr         s1, [pc, #0xc8]
0051aa4e: vmul.f32     s2, s5, s2
0051aa52: vsub.f32     s1, s4, s1
0051aa56: vcvt.u32.f32 s0, s0
0051aa5a: vcvt.u32.f32 s1, s1
0051aa5e: ldrh         r3, [r2, #2]
0051aa60: vcvt.s32.f32 s2, s2
0051aa64: ldr          r1, [pc, #0xa8] ; literal 0x58afc0 BF Multi (ratio %d/1000) Multi-region H %d V %d, Stats W %d H %d
0051aa66: ldr          r0, [pc, #0xa4] ; literal 0x5ee918
0051aa68: vmov         r7, s0
0051aa6c: vmov         r5, s1
0051aa70: strd         r3, r5, [sp, #0x10]
0051aa74: vmov         r2, s2
0051aa78: str.w        sb, [sp]
0051aa7c: vmov.f32     s19, s18
0051aa80: str          r7, [sp, #0x18]
0051aa82: str          r7, [sp, #4]
0051aa84: str          r5, [sp, #8]
0051aa86: bl           #0x426700
0051aa8a: ldr          r0, [sp, #0x10]
0051aa8c: str          r0, [sp, #0x24]
0051aa8e: b            #0x51a918
0051aa90: ldrh         r3, [r7, #4]
0051aa92: movw         r2, #0x1e7
0051aa96: cmp          r3, r2
0051aa98: it           hi
0051aa9a: movhi        r3, r2
0051aa9c: cmp          r3, #7
0051aa9e: bhs          #0x51aab6
0051aaa0: movs         r3, #7
0051aaa2: b            #0x51aab6
0051aaa4: ldrh         r3, [r7, #4]
0051aaa6: movw         r2, #0x1e7
0051aaaa: cmp          r3, r2
0051aaac: it           hi
0051aaae: movhi        r3, r2
0051aab0: cmp          r3, #5
0051aab2: it           lo
0051aab4: movlo        r3, #5
0051aab6: movw         r2, #0x16d
0051aaba: strh         r3, [r7, #4]
0051aabc: ldrh         r3, [r7, #6]
0051aabe: cmp          r3, r2
0051aac0: it           hi
0051aac2: movhi        r3, r2
0051aac4: cmp          r3, #1
0051aac6: it           lo
0051aac8: movlo        r3, #1
0051aaca: strh         r3, [r7, #6]
0051aacc: ldr          r1, [sp, #0x3c]
0051aace: ldr          r3, [pc, #0x38] ; literal 0x21104
0051aad0: ldr          r2, [r1, #0x20]
0051aad2: ldrb         r2, [r2, r3]
0051aad4: cbz          r2, #0x51aaec
0051aad6: ldr          r2, [sp, #0x88]
0051aad8: ldr.w        r4, [sl]
0051aadc: str          r0, [sp]
0051aade: str          r2, [sp, #4]
0051aae0: ldr          r2, [sp, #0x40]
0051aae2: ldr          r4, [r4, #0x10]
0051aae4: mov          r3, r7
0051aae6: mov          r0, sl
0051aae8: blx          r4
0051aaea: str          r0, [sp, #0x30]
0051aaec: ldr          r1, [pc, #0x14] ; literal 0x58b0d0 Bayer Focus stats updated values.
0051aaee: ldr          r0, [pc, #0x10] ; literal 0x5ee888
0051aaf0: bl           #0x426700
0051aaf4: ldr          r0, [sp, #0x30]
0051aaf6: add          sp, #0x44
0051aaf8: vpop         {d8, d9}
0051aafc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
