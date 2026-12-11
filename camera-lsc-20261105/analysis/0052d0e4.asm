0052d0e4: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
0052d0e8: add.w        fp, sp, #0x20
0052d0ec: mov          r4, r1
0052d0ee: mov          r6, r2
0052d0f0: mov          r5, r0
0052d0f2: cbnz         r4, #0x52d0f8
0052d0f4: movs         r7, #0x14
0052d0f6: b            #0x52d58a
0052d0f8: movs         r3, #0
0052d0fa: str          r3, [sp, #4]
0052d0fc: ldr          r3, [r4]
0052d0fe: add          r2, sp, #4
0052d100: mov.w        r1, #0x1300000
0052d104: ldr          r3, [r3]
0052d106: mov          r0, r4
0052d108: blx          r3
0052d10a: mov          r2, r0
0052d10c: cmp          r2, #0
0052d10e: bne.w        #0x52d580
0052d112: ldr          r3, [sp, #4]
0052d114: cmp          r3, #0
0052d116: beq.w        #0x52d580
0052d11a: movs         r3, #0
0052d11c: str          r3, [sp, #8]
0052d11e: ldr          r3, [r4]
0052d120: add          r2, sp, #8
0052d122: mov.w        r1, #0x1500000
0052d126: ldr          r3, [r3]
0052d128: mov          r0, r4
0052d12a: blx          r3
0052d12c: mov          r2, r0
0052d12e: cbz          r2, #0x52d13a
0052d130: ldr.w        r1, [pc, #0x568] ; literal 0x58f238 Autotuner: Query interface CAMERAIID_INokiaImgAlgLib_AT_Update failed = %d
0052d134: ldr.w        r0, [pc, #0x560] ; literal 0x5ef684
0052d138: b            #0x52d584
0052d13a: ldr          r4, [sp, #8]
0052d13c: cbz          r4, #0x52d15c
0052d13e: mov.w        r3, #0x10000000
0052d142: adds         r1, r3, #1
0052d144: ldr          r3, [r4]
0052d146: mov          r2, r6
0052d148: mov          r0, r4
0052d14a: ldr          r3, [r3, #0x5c]
0052d14c: blx          r3
0052d14e: mov          r2, r0
0052d150: cbz          r2, #0x52d15c
0052d152: ldr.w        r1, [pc, #0x540] ; literal 0x58f284 Autotuner: Update VFE Autotuner failed = %d
0052d156: ldr.w        r0, [pc, #0x538] ; literal 0x5ef644
0052d15a: b            #0x52d584
0052d15c: ldr          r1, [r5, #4]
0052d15e: mov          r0, sp
0052d160: bl           #0x43c2b0
0052d164: mov          r7, r0
0052d166: cmp          r7, #0
0052d168: bne.w        #0x52d58a
0052d16c: ldr          r5, [sp]
0052d16e: cmp          r5, #0
0052d170: beq.w        #0x52d58a
0052d174: ldr          r4, [sp, #4]
0052d176: cbz          r4, #0x52d18a
0052d178: mov          r2, r6
0052d17a: mov          r1, r5
0052d17c: mov          r0, r4
0052d17e: bl           #0x52d6a0
0052d182: ldrd         r5, r4, [sp]
0052d186: mov          r2, r0
0052d188: b            #0x52d18c
0052d18a: movs         r2, #0x14
0052d18c: cbz          r2, #0x52d19e
0052d18e: ldr.w        r1, [pc, #0x4fc] ; literal 0x58f378 OverrideLinearization failed = %d
0052d192: ldr.w        r0, [pc, #0x4f4] ; literal 0x5ef5e4
0052d196: bl           #0x426700
0052d19a: ldrd         r5, r4, [sp]
0052d19e: cbz          r4, #0x52d1b2
0052d1a0: mov          r2, r6
0052d1a2: mov          r1, r5
0052d1a4: mov          r0, r4
0052d1a6: bl           #0x52d7a4
0052d1aa: ldrd         r5, r4, [sp]
0052d1ae: mov          r2, r0
0052d1b0: b            #0x52d1b4
0052d1b2: movs         r2, #0x14
0052d1b4: cbz          r2, #0x52d1c6
0052d1b6: ldr.w        r1, [pc, #0x4cc] ; literal 0x58f39c OverrideRolloff failed = %d
0052d1ba: ldr.w        r0, [pc, #0x4c4] ; literal 0x5ef2f8
0052d1be: bl           #0x426700
0052d1c2: ldrd         r5, r4, [sp]
0052d1c6: cbz          r4, #0x52d1da
0052d1c8: mov          r2, r6
0052d1ca: mov          r1, r5
0052d1cc: mov          r0, r4
0052d1ce: bl           #0x52d8ac
0052d1d2: ldrd         r5, r4, [sp]
0052d1d6: mov          r2, r0
0052d1d8: b            #0x52d1dc
0052d1da: movs         r2, #0x14
0052d1dc: cbz          r2, #0x52d1ee
0052d1de: ldr.w        r1, [pc, #0x49c] ; literal 0x58f330 OverrideChannelGain failed = %d
0052d1e2: ldr.w        r0, [pc, #0x494] ; literal 0x5ef3f8
0052d1e6: bl           #0x426700
0052d1ea: ldrd         r5, r4, [sp]
0052d1ee: cbz          r4, #0x52d202
0052d1f0: mov          r2, r6
0052d1f2: mov          r1, r5
0052d1f4: mov          r0, r4
0052d1f6: bl           #0x52da34
0052d1fa: ldrd         r5, r4, [sp]
0052d1fe: mov          r2, r0
0052d200: b            #0x52d204
0052d202: movs         r2, #0x14
0052d204: cbz          r2, #0x52d216
0052d206: ldr.w        r1, [pc, #0x46c] ; literal 0x58f350 OverrideBadPixelCorrection failed = %d
0052d20a: ldr.w        r0, [pc, #0x464] ; literal 0x5ef3a8
0052d20e: bl           #0x426700
0052d212: ldrd         r5, r4, [sp]
0052d216: cbz          r4, #0x52d22a
0052d218: mov          r2, r6
0052d21a: mov          r1, r5
0052d21c: mov          r0, r4
0052d21e: bl           #0x52dbf8
0052d222: ldrd         r5, r4, [sp]
0052d226: mov          r2, r0
0052d228: b            #0x52d22c
0052d22a: movs         r2, #0x14
0052d22c: cbz          r2, #0x52d23e
0052d22e: ldr.w        r1, [pc, #0x43c] ; literal 0x58f3fc OverrideBadClusterCorrection failed = %d
0052d232: ldr.w        r0, [pc, #0x434] ; literal 0x5ef554
0052d236: bl           #0x426700
0052d23a: ldrd         r5, r4, [sp]
0052d23e: cbz          r4, #0x52d252
0052d240: mov          r2, r6
0052d242: mov          r1, r5
0052d244: mov          r0, r4
0052d246: bl           #0x52ddbc
0052d24a: ldrd         r5, r4, [sp]
0052d24e: mov          r2, r0
0052d250: b            #0x52d254
0052d252: movs         r2, #0x14
0052d254: cbz          r2, #0x52d266
0052d256: ldr.w        r1, [pc, #0x40c] ; literal 0x58f428 OverrideAdaptiveBayerFilter failed = %d
0052d25a: ldr.w        r0, [pc, #0x404] ; literal 0x5ef2d8
0052d25e: bl           #0x426700
0052d262: ldrd         r5, r4, [sp]
0052d266: cbz          r4, #0x52d27a
0052d268: mov          r2, r6
0052d26a: mov          r1, r5
0052d26c: mov          r0, r4
0052d26e: bl           #0x52dec8
0052d272: ldrd         r5, r4, [sp]
0052d276: mov          r2, r0
0052d278: b            #0x52d27c
0052d27a: movs         r2, #0x14
0052d27c: cbz          r2, #0x52d28a
0052d27e: ldr          r1, [pc, #0x3dc] ; literal 0x58f3b8 OverrideDemosaic failed = %d
0052d280: ldr          r0, [pc, #0x3d4] ; literal 0x5ef6e4
0052d282: bl           #0x426700
0052d286: ldrd         r5, r4, [sp]
0052d28a: ldr          r1, [pc, #0x3c8] ; literal 0x58fbf8 CAutoTunerConfiguration: OverrideWhiteBalance
0052d28c: ldr          r0, [pc, #0x3c0] ; literal 0x5ef544
0052d28e: bl           #0x426700
0052d292: cbz          r4, #0x52d2a2
0052d294: mov          r2, r6
0052d296: mov          r1, r5
0052d298: mov          r0, r4
0052d29a: bl           #0x52dfe4
0052d29e: mov          r2, r0
0052d2a0: b            #0x52d2a4
0052d2a2: movs         r2, #0x14
0052d2a4: cbz          r2, #0x52d2ae
0052d2a6: ldr          r1, [pc, #0x3a4] ; literal 0x58f3d8 OverrideWhiteBalance failed = %d
0052d2a8: ldr          r0, [pc, #0x39c] ; literal 0x5ef388
0052d2aa: bl           #0x426700
0052d2ae: ldr          r0, [sp, #4]
0052d2b0: cbz          r0, #0x52d2c0
0052d2b2: ldr          r1, [sp]
0052d2b4: mov          r2, r6
0052d2b6: bl           #0x52e1b4
0052d2ba: mov          r2, r0
0052d2bc: ldr          r0, [sp, #4]
0052d2be: b            #0x52d2c2
0052d2c0: movs         r2, #0x14
0052d2c2: cbz          r2, #0x52d2ce
0052d2c4: ldr          r1, [pc, #0x37c] ; literal 0x58f4a4 OverrideColorCorrection failed = %d
0052d2c6: ldr          r0, [pc, #0x378] ; literal 0x5ef6f4
0052d2c8: bl           #0x426700
0052d2cc: ldr          r0, [sp, #4]
0052d2ce: cbz          r0, #0x52d2de
0052d2d0: ldr          r1, [sp]
0052d2d2: mov          r2, r6
0052d2d4: bl           #0x52e8f8
0052d2d8: mov          r2, r0
0052d2da: ldr          r0, [sp, #4]
0052d2dc: b            #0x52d2e0
0052d2de: movs         r2, #0x14
0052d2e0: cbz          r2, #0x52d2ec
0052d2e2: ldr          r1, [pc, #0x358] ; literal 0x58f4c8 OverrideColorConversion failed = %d
0052d2e4: ldr          r0, [pc, #0x350] ; literal 0x5ef834
0052d2e6: bl           #0x426700
0052d2ea: ldr          r0, [sp, #4]
0052d2ec: ldr          r5, [sp]
0052d2ee: cbz          r0, #0x52d316
0052d2f0: cbz          r5, #0x52d316
0052d2f2: ldr          r4, [r5]
0052d2f4: ldr          r1, [pc, #0x33c] ; literal 0x8150001b
0052d2f6: movs         r3, #0
0052d2f8: ldr          r4, [r4, #4]
0052d2fa: movs         r2, #1
0052d2fc: mov          r0, r5
0052d2fe: blx          r4
0052d300: ldr          r4, [r5]
0052d302: ldr          r1, [pc, #0x32c] ; literal 0x8150001a
0052d304: movs         r3, #0
0052d306: ldr          r4, [r4, #4]
0052d308: movs         r2, #1
0052d30a: mov          r0, r5
0052d30c: blx          r4
0052d30e: ldr          r5, [sp]
0052d310: mov          r2, r0
0052d312: ldr          r0, [sp, #4]
0052d314: b            #0x52d318
0052d316: movs         r2, #0x14
0052d318: cbz          r2, #0x52d326
0052d31a: ldr          r1, [pc, #0x310] ; literal 0x58f450 OverrideColorTransform failed = %d
0052d31c: ldr          r0, [pc, #0x308] ; literal 0x5ef524
0052d31e: bl           #0x426700
0052d322: ldrd         r5, r0, [sp]
0052d326: cbz          r0, #0x52d338
0052d328: mov          r2, r6
0052d32a: mov          r1, r5
0052d32c: bl           #0x52e2c0
0052d330: ldr          r5, [sp]
0052d332: mov          r2, r0
0052d334: ldr          r0, [sp, #4]
0052d336: b            #0x52d33a
0052d338: movs         r2, #0x14
0052d33a: cbz          r2, #0x52d348
0052d33c: ldr          r1, [pc, #0x2e4] ; literal 0x58f474 OverrideChromaAbberationCorrection failed = %d
0052d33e: ldr          r0, [pc, #0x2e0] ; literal 0x5ef604
0052d340: bl           #0x426700
0052d344: ldrd         r5, r0, [sp]
0052d348: cbz          r0, #0x52d35a
0052d34a: mov          r2, r6
0052d34c: mov          r1, r5
0052d34e: bl           #0x52e3dc
0052d352: ldr          r5, [sp]
0052d354: mov          r2, r0
0052d356: ldr          r0, [sp, #4]
0052d358: b            #0x52d35c
0052d35a: movs         r2, #0x14
0052d35c: cbz          r2, #0x52d36a
0052d35e: ldr          r1, [pc, #0x2bc] ; literal 0x58f538 OverrideGreenImbalanceCorrection failed = %d
0052d360: ldr          r0, [pc, #0x2b4] ; literal 0x5ef514
0052d362: bl           #0x426700
0052d366: ldrd         r5, r0, [sp]
0052d36a: cbz          r0, #0x52d37c
0052d36c: mov          r2, r6
0052d36e: mov          r1, r5
0052d370: bl           #0x52e4ec
0052d374: ldr          r5, [sp]
0052d376: mov          r2, r0
0052d378: ldr          r0, [sp, #4]
0052d37a: b            #0x52d37e
0052d37c: movs         r2, #0x14
0052d37e: cbz          r2, #0x52d38c
0052d380: ldr          r1, [pc, #0x290] ; literal 0x58f568 OverridePedestalTable failed = %d
0052d382: ldr          r0, [pc, #0x28c] ; literal 0x5ef824
0052d384: bl           #0x426700
0052d388: ldrd         r5, r0, [sp]
0052d38c: cbz          r0, #0x52d39e
0052d38e: mov          r2, r6
0052d390: mov          r1, r5
0052d392: bl           #0x52e5fc
0052d396: ldr          r5, [sp]
0052d398: mov          r2, r0
0052d39a: ldr          r0, [sp, #4]
0052d39c: b            #0x52d3a0
0052d39e: movs         r2, #0x14
0052d3a0: cbz          r2, #0x52d3ae
0052d3a2: ldr          r1, [pc, #0x268] ; literal 0x58f4ec OverrideLocalToneMapping failed = %d
0052d3a4: ldr          r0, [pc, #0x260] ; literal 0x5ef7c4
0052d3a6: bl           #0x426700
0052d3aa: ldrd         r5, r0, [sp]
0052d3ae: cbz          r0, #0x52d3c0
0052d3b0: mov          r2, r6
0052d3b2: mov          r1, r5
0052d3b4: bl           #0x52e6e0
0052d3b8: ldr          r5, [sp]
0052d3ba: mov          r2, r0
0052d3bc: ldr          r0, [sp, #4]
0052d3be: b            #0x52d3c2
0052d3c0: movs         r2, #0x14
0052d3c2: cbz          r2, #0x52d3d0
0052d3c4: ldr          r1, [pc, #0x23c] ; literal 0x58f514 OverrideGammaCorrection failed = %d
0052d3c6: ldr          r0, [pc, #0x238] ; literal 0x5ef774
0052d3c8: bl           #0x426700
0052d3cc: ldrd         r5, r0, [sp]
0052d3d0: cbz          r0, #0x52d3e2
0052d3d2: mov          r2, r6
0052d3d4: mov          r1, r5
0052d3d6: bl           #0x52ea00
0052d3da: ldr          r5, [sp]
0052d3dc: mov          r2, r0
0052d3de: ldr          r0, [sp, #4]
0052d3e0: b            #0x52d3e4
0052d3e2: movs         r2, #0x14
0052d3e4: cbz          r2, #0x52d3f2
0052d3e6: ldr          r1, [pc, #0x214] ; literal 0x58f5dc OverrideAdaptiveSpatialFilter failed = %d
0052d3e8: ldr          r0, [pc, #0x20c] ; literal 0x5ef674
0052d3ea: bl           #0x426700
0052d3ee: ldrd         r5, r0, [sp]
0052d3f2: cbz          r0, #0x52d404
0052d3f4: mov          r2, r6
0052d3f6: mov          r1, r5
0052d3f8: bl           #0x52eb10
0052d3fc: ldr          r5, [sp]
0052d3fe: mov          r2, r0
0052d400: ldr          r0, [sp, #4]
0052d402: b            #0x52d406
0052d404: movs         r2, #0x14
0052d406: cbz          r2, #0x52d414
0052d408: ldr          r1, [pc, #0x1e8] ; literal 0x58f608 OverrideChromaSuppression failed = %d
0052d40a: ldr          r0, [pc, #0x1e4] ; literal 0x5ef2e8
0052d40c: bl           #0x426700
0052d410: ldrd         r5, r0, [sp]
0052d414: cbz          r0, #0x52d426
0052d416: mov          r2, r6
0052d418: mov          r1, r5
0052d41a: bl           #0x52e7ec
0052d41e: ldr          r5, [sp]
0052d420: mov          r2, r0
0052d422: ldr          r0, [sp, #4]
0052d424: b            #0x52d428
0052d426: movs         r2, #0x14
0052d428: cbz          r2, #0x52d436
0052d42a: ldr          r1, [pc, #0x1c0] ; literal 0x58f58c OverrideLumaAdaptation failed = %d
0052d42c: ldr          r0, [pc, #0x1b8] ; literal 0x5ef804
0052d42e: bl           #0x426700
0052d432: ldrd         r5, r0, [sp]
0052d436: cbz          r0, #0x52d448
0052d438: mov          r2, r6
0052d43a: mov          r1, r5
0052d43c: bl           #0x52ec1c
0052d440: ldr          r5, [sp]
0052d442: mov          r2, r0
0052d444: ldr          r0, [sp, #4]
0052d446: b            #0x52d44a
0052d448: movs         r2, #0x14
0052d44a: cbz          r2, #0x52d458
0052d44c: ldr          r1, [pc, #0x194] ; literal 0x58f5b0 OverrideMemoryColorEnhancement failed = %d
0052d44e: ldr          r0, [pc, #0x190] ; literal 0x5ef794
0052d450: bl           #0x426700
0052d454: ldrd         r5, r0, [sp]
0052d458: cbz          r0, #0x52d46a
0052d45a: mov          r2, r6
0052d45c: mov          r1, r5
0052d45e: bl           #0x52ed28
0052d462: ldr          r5, [sp]
0052d464: mov          r2, r0
0052d466: ldr          r0, [sp, #4]
0052d468: b            #0x52d46c
0052d46a: movs         r2, #0x14
0052d46c: cbz          r2, #0x52d47a
0052d46e: ldr          r1, [pc, #0x16c] ; literal 0x58f688 OverrideSkinColorEnhancement failed = %d
0052d470: ldr          r0, [pc, #0x164] ; literal 0x5ef7a4
0052d472: bl           #0x426700
0052d476: ldrd         r5, r0, [sp]
0052d47a: cbz          r0, #0x52d48c
0052d47c: mov          r2, r6
0052d47e: mov          r1, r5
0052d480: bl           #0x52eee4
0052d484: ldr          r5, [sp]
0052d486: mov          r2, r0
0052d488: ldr          r0, [sp, #4]
0052d48a: b            #0x52d48e
0052d48c: movs         r2, #0x14
0052d48e: cbz          r2, #0x52d49c
0052d490: ldr          r1, [pc, #0x140] ; literal 0x58f6b4 OverrideSpatialWaveletDenoise failed = %d
0052d492: ldr          r0, [pc, #0x13c] ; literal 0x5ef474
0052d494: bl           #0x426700
0052d498: ldrd         r5, r0, [sp]
0052d49c: cbz          r0, #0x52d4ae
0052d49e: mov          r2, r6
0052d4a0: mov          r1, r5
0052d4a2: bl           #0x52efbc
0052d4a6: ldr          r5, [sp]
0052d4a8: mov          r2, r0
0052d4aa: ldr          r0, [sp, #4]
0052d4ac: b            #0x52d4b0
0052d4ae: movs         r2, #0x14
0052d4b0: cbz          r2, #0x52d4bc
0052d4b2: ldr          r1, [pc, #0x118] ; literal 0x58f630 OverrideTemporalWaveletDenoise failed = %d
0052d4b4: ldr          r0, [pc, #0x110] ; literal 0x5ef874
0052d4b6: bl           #0x426700
0052d4ba: b            #0x52d4c6
0052d4bc: cbz          r0, #0x52d4dc
0052d4be: mov          r2, r6
0052d4c0: mov          r1, r5
0052d4c2: bl           #0x52f4bc
0052d4c6: ldr          r0, [sp, #4]
0052d4c8: cbz          r0, #0x52d4da
0052d4ca: ldr          r1, [sp]
0052d4cc: mov          r2, r6
0052d4ce: bl           #0x52f0a0
0052d4d2: ldr          r5, [sp]
0052d4d4: mov          r2, r0
0052d4d6: ldr          r0, [sp, #4]
0052d4d8: b            #0x52d4de
0052d4da: ldr          r5, [sp]
0052d4dc: movs         r2, #0x14
0052d4de: cbz          r2, #0x52d4ec
0052d4e0: ldr          r1, [pc, #0xe0] ; literal 0x58f65c OverrideBayerGridsConfiguration failed = %d
0052d4e2: ldr          r0, [pc, #0xdc] ; literal 0x5ef4a4
0052d4e4: bl           #0x426700
0052d4e8: ldrd         r5, r0, [sp]
0052d4ec: cbz          r0, #0x52d4fe
0052d4ee: mov          r2, r6
0052d4f0: mov          r1, r5
0052d4f2: bl           #0x52f174
0052d4f6: ldr          r5, [sp]
0052d4f8: mov          r2, r0
0052d4fa: ldr          r0, [sp, #4]
0052d4fc: b            #0x52d500
0052d4fe: movs         r2, #0x14
0052d500: cbz          r2, #0x52d50e
0052d502: ldr          r1, [pc, #0xb8] ; literal 0x58f730 OverrideRowColSumConfiguration failed = %d
0052d504: ldr          r0, [pc, #0xb0] ; literal 0x5ef734
0052d506: bl           #0x426700
0052d50a: ldrd         r5, r0, [sp]
0052d50e: cbz          r0, #0x52d520
0052d510: mov          r2, r6
0052d512: mov          r1, r5
0052d514: bl           #0x52f23c
0052d518: ldr          r5, [sp]
0052d51a: mov          r2, r0
0052d51c: ldr          r0, [sp, #4]
0052d51e: b            #0x52d522
0052d520: movs         r2, #0x14
0052d522: cbz          r2, #0x52d530
0052d524: ldr          r1, [pc, #0x8c] ; literal 0x58f75c OverrideBayerFocusConfiguration failed = %d
0052d526: ldr          r0, [pc, #0x88] ; literal 0x5ef754
0052d528: bl           #0x426700
0052d52c: ldrd         r5, r0, [sp]
0052d530: cbz          r0, #0x52d540
0052d532: mov          r2, r6
0052d534: mov          r1, r5
0052d536: bl           #0x52f3e8
0052d53a: ldr          r5, [sp]
0052d53c: mov          r7, r0
0052d53e: b            #0x52d542
0052d540: movs         r7, #0x14
0052d542: cbz          r7, #0x52d550
0052d544: ldr          r1, [pc, #0x64] ; literal 0x58f6e0 OverrideBayerHistogramConfiguration failed = %d
0052d546: ldr          r0, [pc, #0x60] ; literal 0x5ef614
0052d548: mov          r2, r7
0052d54a: bl           #0x426700
0052d54e: ldr          r5, [sp]
0052d550: ldr          r4, [r5]
0052d552: ldr          r1, [pc, #0x50] ; literal 0x85000030
0052d554: movs         r3, #0
0052d556: ldr          r4, [r4, #4]
0052d558: movs         r2, #0
0052d55a: mov          r0, r5
0052d55c: blx          r4
0052d55e: ldr          r4, [sp]
0052d560: ldr          r1, [pc, #0x3c] ; literal 0x85000031
0052d562: movs         r3, #0
0052d564: mov          r0, r4
0052d566: ldr          r4, [r4]
0052d568: movs         r2, #0
0052d56a: ldr          r4, [r4, #4]
0052d56c: blx          r4
0052d56e: ldr          r4, [sp]
0052d570: ldr          r1, [pc, #0x28] ; literal 0x85000032
0052d572: movs         r3, #0
0052d574: mov          r0, r4
0052d576: ldr          r4, [r4]
0052d578: movs         r2, #0
0052d57a: ldr          r4, [r4, #4]
0052d57c: blx          r4
0052d57e: b            #0x52d58a
0052d580: ldr          r1, [pc, #0x14] ; literal 0x58f2e8 Autotuner: Query interface CAMERAIID_IAutotunerProxy_VFE failed = %d
0052d582: ldr          r0, [pc, #0x10] ; literal 0x5ef4f4
0052d584: bl           #0x426700
0052d588: movs         r7, #1
0052d58a: mov          r0, r7
0052d58c: add          sp, #0x10
0052d58e: pop.w        {r4, r5, r6, r7, fp, pc}
