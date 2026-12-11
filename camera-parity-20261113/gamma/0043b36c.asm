0043b36c: push.w       {r4, r5, r6, r7, fp, lr}
0043b370: add.w        fp, sp, #0x10
0043b374: ldr          r4, [pc, #0x290] ; 0x85000032
0043b376: movs         r7, #0
0043b378: mov          r6, r3
0043b37a: cmp          r1, r4
0043b37c: mov          r5, r2
0043b37e: bhi.w        #0x43b4e2
0043b382: ldr          r2, [pc, #0x280] ; 0x85000030
0043b384: cmp          r1, r2
0043b386: bhs.w        #0x43b4d2
0043b38a: ldr          r4, [pc, #0x274] ; 0x7eb00000
0043b38c: adds         r3, r1, r4
0043b38e: cmp          r3, #0x24
0043b390: bhi.w        #0x43b4e2
0043b394: tbb          [pc, r3]
0043b398: adds         r3, r2, r0
0043b39a: movs         r0, #0x1c
0043b39c: movs         r7, #0x24
0043b39e: adds         r3, #0x2b
0043b3a0: bxns         r6
0043b3a2: orrs         r7, r7
0043b3a4: strh         r5, [r4, r6]
0043b3a6: ldrsb        r3, [r3, r5]
0043b3a8: ldrsh        r3, [r7, r4]
0043b3aa: cmp          r7, #0x67
0043b3ac: ldrb         r1, [r5, #0x15]
0043b3ae: ldrb         r1, [r6, #5]
0043b3b0: ldr          r1, [r0, #0x58]
0043b3b2: ldr          r3, [pc, #0x13c] ; 0x29528
0043b3b4: str          r5, [r4, #0x38]
0043b3b6: str          r1, [sp, #0x214]
0043b3b8: ldrh         r5, [r1, #0xc]
0043b3ba: str          r5, [sp, #0x264]
0043b3bc: strb         r5, [r6, #0x15]
0043b3be: ldr          r1, [pc, #0x23c] ; 0x295a8
0043b3c0: ldr          r3, [pc, #0x234] ; 0x22922
0043b3c2: strb         r5, [r0, r1]
0043b3c4: strb         r6, [r0, r3]
0043b3c6: b            #0x43b4e4
0043b3c8: ldr          r3, [pc, #0x228] ; 0x295aa
0043b3ca: strb         r5, [r0, r3]
0043b3cc: ldr          r3, [pc, #0x220] ; 0x22a44
0043b3ce: b            #0x43b3c4
0043b3d0: ldr          r3, [pc, #0x218] ; 0x295ab
0043b3d2: strb         r5, [r0, r3]
0043b3d4: ldr          r3, [pc, #0x210] ; 0x23830
0043b3d6: b            #0x43b3c4
0043b3d8: ldr          r3, [pc, #0x208] ; 0x295ac
0043b3da: strb         r5, [r0, r3]
0043b3dc: ldr          r3, [pc, #0x200] ; 0x23844
0043b3de: b            #0x43b3c4
0043b3e0: ldr          r3, [pc, #0x1f8] ; 0x295ad
0043b3e2: strb         r5, [r0, r3]
0043b3e4: b            #0x43b4e4
0043b3e6: ldr          r3, [pc, #0x1f0] ; 0x295af
0043b3e8: strb         r5, [r0, r3]
0043b3ea: ldr          r3, [pc, #0x1e8] ; 0x25910
0043b3ec: b            #0x43b3c4
0043b3ee: ldr          r3, [pc, #0x1e0] ; 0x295b0
0043b3f0: strb         r5, [r0, r3]
0043b3f2: ldr          r3, [pc, #0x1d8] ; 0x25f14
0043b3f4: b            #0x43b3c4
0043b3f6: ldr          r3, [pc, #0x1d0] ; 0x295b1
0043b3f8: strb         r5, [r0, r3]
0043b3fa: ldr          r3, [pc, #0x1c8] ; 0x25f15
0043b3fc: b            #0x43b3c4
0043b3fe: ldr          r3, [pc, #0x1c0] ; 0x295b2
0043b400: strb         r5, [r0, r3]
0043b402: ldr          r3, [pc, #0x1b8] ; 0x2608c
0043b404: b            #0x43b3c4
0043b406: ldr          r3, [pc, #0x1b0] ; 0x295b3
0043b408: strb         r5, [r0, r3]
0043b40a: ldr          r3, [pc, #0x1a8] ; 0x260a8
0043b40c: b            #0x43b3c4
0043b40e: ldr          r3, [pc, #0x1a0] ; 0x295b4
0043b410: strb         r5, [r0, r3]
0043b412: ldr          r3, [pc, #0x198] ; 0x26154
0043b414: b            #0x43b3c4
0043b416: ldr          r3, [pc, #0x190] ; 0x295b5
0043b418: strb         r5, [r0, r3]
0043b41a: ldr          r3, [pc, #0x188] ; 0x26184
0043b41c: b            #0x43b3c4
0043b41e: ldr          r3, [pc, #0x180] ; 0x295b6
0043b420: strb         r5, [r0, r3]
0043b422: ldr          r3, [pc, #0x178] ; 0x26d86
0043b424: b            #0x43b3c4
0043b426: ldr          r3, [pc, #0x170] ; 0x295b7
0043b428: strb         r5, [r0, r3]
0043b42a: ldr          r3, [pc, #0x168] ; 0x26f8c
0043b42c: b            #0x43b3c4
0043b42e: ldr          r3, [pc, #0x160] ; 0x295cd
0043b430: strb         r5, [r0, r3]
0043b432: ldr          r3, [pc, #0x158] ; 0x26fc4
0043b434: b            #0x43b3c4
0043b436: ldr          r3, [pc, #0x150] ; 0x295cc
0043b438: strb         r5, [r0, r3]
0043b43a: ldr          r3, [pc, #0x148] ; 0x26fea
0043b43c: b            #0x43b3c4
0043b43e: ldr          r3, [pc, #0x140] ; 0x295b9
0043b440: strb         r5, [r0, r3]
0043b442: ldr          r3, [pc, #0x138] ; 0x27010
0043b444: b            #0x43b3c4
0043b446: ldr          r3, [pc, #0x130] ; 0x295ba
0043b448: strb         r5, [r0, r3]
0043b44a: ldr          r3, [pc, #0x128] ; 0x27017
0043b44c: b            #0x43b3c4
0043b44e: ldr          r3, [pc, #0x120] ; 0x295bb
0043b450: strb         r5, [r0, r3]
0043b452: ldr          r3, [pc, #0x118] ; 0x27048
0043b454: b            #0x43b3c4
0043b456: ldr          r3, [pc, #0x110] ; 0x295bc
0043b458: strb         r5, [r0, r3]
0043b45a: ldr          r3, [pc, #0x108] ; 0x27154
0043b45c: b            #0x43b3c4
0043b45e: ldr          r3, [pc, #0x100] ; 0x295bd
0043b460: strb         r5, [r0, r3]
0043b462: ldr          r3, [pc, #0xf8] ; 0x27318
0043b464: b            #0x43b3c4
0043b466: ldr          r3, [pc, #0xf0] ; 0x295a9
0043b468: b            #0x43b3e2
0043b46a: ldr          r3, [pc, #0xe8] ; 0x295be
0043b46c: strb         r5, [r0, r3]
0043b46e: ldr          r3, [pc, #0xe0] ; 0x295bf
0043b470: b            #0x43b3c4
0043b472: ldr          r3, [pc, #0xd8] ; 0x295ca
0043b474: strb         r5, [r0, r3]
0043b476: ldr          r3, [pc, #0xd0] ; 0x295cb
0043b478: b            #0x43b3c4
0043b47a: ldr          r3, [pc, #0xc8] ; 0x295c2
0043b47c: strb         r5, [r0, r3]
0043b47e: ldr          r3, [pc, #0xc0] ; 0x295c3
0043b480: b            #0x43b3c4
0043b482: ldr          r3, [pc, #0xb8] ; 0x295c4
0043b484: strb         r5, [r0, r3]
0043b486: ldr          r3, [pc, #0xb0] ; 0x295c5
0043b488: b            #0x43b3c4
0043b48a: ldr          r3, [pc, #0xa8] ; 0x295c6
0043b48c: strb         r5, [r0, r3]
0043b48e: ldr          r3, [pc, #0xa0] ; 0x295c7
0043b490: b            #0x43b3c4
0043b492: ldr          r3, [pc, #0x98] ; 0x295c0
0043b494: strb         r5, [r0, r3]
0043b496: ldr          r3, [pc, #0x90] ; 0x295c1
0043b498: b            #0x43b3c4
0043b49a: ldr          r3, [pc, #0x88] ; 0x295c8
0043b49c: strb         r5, [r0, r3]
0043b49e: ldr          r3, [pc, #0x80] ; 0x295c9
0043b4a0: b            #0x43b3c4
0043b4a2: ldr          r3, [pc, #0x78] ; 0x295cf
0043b4a4: strb         r5, [r0, r3]
0043b4a6: ldr          r3, [pc, #0x70] ; 0x2751c
0043b4a8: b            #0x43b3c4
0043b4aa: ldr          r3, [pc, #0x68] ; 0x295d1
0043b4ac: strb         r5, [r0, r3]
0043b4ae: ldr          r3, [pc, #0x60] ; 0x28174
0043b4b0: b            #0x43b3c4
0043b4b2: ldr          r3, [pc, #0x58] ; 0x295d0
0043b4b4: strb         r5, [r0, r3]
0043b4b6: ldr          r3, [pc, #0x50] ; 0x27ec4
0043b4b8: b            #0x43b3c4
0043b4ba: ldr          r3, [pc, #0x48] ; 0x295d2
0043b4bc: strb         r5, [r0, r3]
0043b4be: ldr          r3, [pc, #0x40] ; 0x28b90
0043b4c0: b            #0x43b3c4
0043b4c2: ldr          r3, [pc, #0x38] ; 0x295d3
0043b4c4: strb         r5, [r0, r3]
0043b4c6: ldr          r3, [pc, #0x30] ; 0x28c20
0043b4c8: b            #0x43b3c4
0043b4ca: ldr          r3, [pc, #0x28] ; 0x295d5
0043b4cc: strb         r5, [r0, r3]
0043b4ce: ldr          r3, [pc, #0x20] ; 0x29528
0043b4d0: b            #0x43b3c4
0043b4d2: bic          r3, r1, #0xf
0043b4d6: cmp          r3, r2
0043b4d8: bne          #0x43b4e4
0043b4da: ldr          r3, [pc, #0x10] ; 0x7b0295a6
0043b4dc: adds         r2, r1, r0
0043b4de: strb         r5, [r2, r3]
0043b4e0: b            #0x43b4e4
0043b4e2: movs         r7, #0xe
0043b4e4: mov          r0, r7
0043b4e6: pop.w        {r4, r5, r6, r7, fp, pc}
