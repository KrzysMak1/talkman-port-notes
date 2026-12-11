0040e66c: push         {r0, r1}
0040e66e: push.w       {r4, fp, lr}
0040e672: add.w        fp, sp, #4
0040e676: bl           #0x4018dc
0040e67a: sub          sp, #0x78
0040e67c: ldr          r2, [pc, #0x2c0] ; literal 0x5653c0
0040e67e: ldr          r3, [sp, #0x88]
0040e680: adds         r3, #0x18
0040e682: ldr          r3, [r3]
0040e684: rsb.w        r1, r3, #0x7d000
0040e688: ldr          r3, [sp, #0x88]
0040e68a: add.w        r0, r3, #0x14
0040e68e: ldr          r3, [sp, #0x88]
0040e690: adds         r3, #0x18
0040e692: ldr          r0, [r0]
0040e694: ldr          r3, [r3]
0040e696: add          r0, r3
0040e698: bl           #0x55abb0
0040e69c: str          r0, [sp, #0x34]
0040e69e: ldr          r3, [sp, #0x88]
0040e6a0: adds         r3, #0x18
0040e6a2: ldr          r2, [r3]
0040e6a4: ldr          r3, [sp, #0x34]
0040e6a6: add          r2, r3
0040e6a8: ldr          r3, [sp, #0x88]
0040e6aa: adds         r3, #0x18
0040e6ac: str          r2, [r3]
0040e6ae: movs         r3, #0
0040e6b0: str          r3, [sp, #0x10]
0040e6b2: movs         r3, #0
0040e6b4: str          r3, [sp, #0x44]
0040e6b6: movs         r2, #0x24
0040e6b8: movs         r1, #0
0040e6ba: add          r0, sp, #0x50
0040e6bc: bl           #0x40997c
0040e6c0: ldr          r0, [sp, #0x88]
0040e6c2: bl           #0x411308
0040e6c6: str          r0, [sp, #0x1c]
0040e6c8: ldr          r3, [sp, #0x1c]
0040e6ca: cmp          r3, #0
0040e6cc: bne.w        #0x40e904
0040e6d0: add          r3, sp, #0x44
0040e6d2: str          r3, [sp, #8]
0040e6d4: movs         r3, #0x24
0040e6d6: str          r3, [sp, #4]
0040e6d8: add          r3, sp, #0x50
0040e6da: str          r3, [sp]
0040e6dc: movs         r3, #0
0040e6de: movs         r2, #0
0040e6e0: movs         r1, #0x4a
0040e6e2: ldr          r0, [sp, #0x88]
0040e6e4: adds         r0, #0x10
0040e6e6: ldr          r0, [r0]
0040e6e8: bl           #0x4122cc
0040e6ec: str          r0, [sp, #0x24]
0040e6ee: ldr          r3, [sp, #0x24]
0040e6f0: str          r3, [sp, #0x10]
0040e6f2: ldr          r3, [sp, #0x10]
0040e6f4: cmp          r3, #0
0040e6f6: bne.w        #0x40e8d0
0040e6fa: ldr          r3, [sp, #0x50]
0040e6fc: ldr          r2, [pc, #0x23c] ; literal 0x5653dc
0040e6fe: ldr          r1, [sp, #0x88]
0040e700: adds         r1, #0x18
0040e702: ldr          r1, [r1]
0040e704: rsb.w        r1, r1, #0x7d000
0040e708: ldr          r0, [sp, #0x88]
0040e70a: add.w        r4, r0, #0x14
0040e70e: ldr          r0, [sp, #0x88]
0040e710: adds         r0, #0x18
0040e712: ldr          r4, [r4]
0040e714: ldr          r0, [r0]
0040e716: add          r0, r4
0040e718: bl           #0x55abb0
0040e71c: str          r0, [sp, #0x3c]
0040e71e: ldr          r3, [sp, #0x88]
0040e720: adds         r3, #0x18
0040e722: ldr          r2, [r3]
0040e724: ldr          r3, [sp, #0x3c]
0040e726: add          r2, r3
0040e728: ldr          r3, [sp, #0x88]
0040e72a: adds         r3, #0x18
0040e72c: str          r2, [r3]
0040e72e: ldr          r3, [sp, #0x54]
0040e730: ldr          r2, [pc, #0x204] ; literal 0x5653e8
0040e732: ldr          r1, [sp, #0x88]
0040e734: adds         r1, #0x18
0040e736: ldr          r1, [r1]
0040e738: rsb.w        r1, r1, #0x7d000
0040e73c: ldr          r0, [sp, #0x88]
0040e73e: add.w        r4, r0, #0x14
0040e742: ldr          r0, [sp, #0x88]
0040e744: adds         r0, #0x18
0040e746: ldr          r4, [r4]
0040e748: ldr          r0, [r0]
0040e74a: add          r0, r4
0040e74c: bl           #0x55abb0
0040e750: str          r0, [sp, #0x2c]
0040e752: ldr          r3, [sp, #0x88]
0040e754: adds         r3, #0x18
0040e756: ldr          r2, [r3]
0040e758: ldr          r3, [sp, #0x2c]
0040e75a: add          r2, r3
0040e75c: ldr          r3, [sp, #0x88]
0040e75e: adds         r3, #0x18
0040e760: str          r2, [r3]
0040e762: ldr          r3, [sp, #0x58]
0040e764: ldr          r2, [pc, #0x1cc] ; literal 0x565400
0040e766: ldr          r1, [sp, #0x88]
0040e768: adds         r1, #0x18
0040e76a: ldr          r1, [r1]
0040e76c: rsb.w        r1, r1, #0x7d000
0040e770: ldr          r0, [sp, #0x88]
0040e772: add.w        r4, r0, #0x14
0040e776: ldr          r0, [sp, #0x88]
0040e778: adds         r0, #0x18
0040e77a: ldr          r4, [r4]
0040e77c: ldr          r0, [r0]
0040e77e: add          r0, r4
0040e780: bl           #0x55abb0
0040e784: str          r0, [sp, #0x4c]
0040e786: ldr          r3, [sp, #0x88]
0040e788: adds         r3, #0x18
0040e78a: ldr          r2, [r3]
0040e78c: ldr          r3, [sp, #0x4c]
0040e78e: add          r2, r3
0040e790: ldr          r3, [sp, #0x88]
0040e792: adds         r3, #0x18
0040e794: str          r2, [r3]
0040e796: ldr          r3, [sp, #0x5c]
0040e798: ldr          r2, [pc, #0x194] ; literal 0x565418
0040e79a: ldr          r1, [sp, #0x88]
0040e79c: adds         r1, #0x18
0040e79e: ldr          r1, [r1]
0040e7a0: rsb.w        r1, r1, #0x7d000
0040e7a4: ldr          r0, [sp, #0x88]
0040e7a6: add.w        r4, r0, #0x14
0040e7aa: ldr          r0, [sp, #0x88]
0040e7ac: adds         r0, #0x18
0040e7ae: ldr          r4, [r4]
0040e7b0: ldr          r0, [r0]
0040e7b2: add          r0, r4
0040e7b4: bl           #0x55abb0
0040e7b8: str          r0, [sp, #0x14]
0040e7ba: ldr          r3, [sp, #0x88]
0040e7bc: adds         r3, #0x18
0040e7be: ldr          r2, [r3]
0040e7c0: ldr          r3, [sp, #0x14]
0040e7c2: add          r2, r3
0040e7c4: ldr          r3, [sp, #0x88]
0040e7c6: adds         r3, #0x18
0040e7c8: str          r2, [r3]
0040e7ca: ldr          r3, [sp, #0x60]
0040e7cc: ldr          r2, [pc, #0x15c] ; literal 0x565434
0040e7ce: ldr          r1, [sp, #0x88]
0040e7d0: adds         r1, #0x18
0040e7d2: ldr          r1, [r1]
0040e7d4: rsb.w        r1, r1, #0x7d000
0040e7d8: ldr          r0, [sp, #0x88]
0040e7da: add.w        r4, r0, #0x14
0040e7de: ldr          r0, [sp, #0x88]
0040e7e0: adds         r0, #0x18
0040e7e2: ldr          r4, [r4]
0040e7e4: ldr          r0, [r0]
0040e7e6: add          r0, r4
0040e7e8: bl           #0x55abb0
0040e7ec: str          r0, [sp, #0x18]
0040e7ee: ldr          r3, [sp, #0x88]
0040e7f0: adds         r3, #0x18
0040e7f2: ldr          r2, [r3]
0040e7f4: ldr          r3, [sp, #0x18]
0040e7f6: add          r2, r3
0040e7f8: ldr          r3, [sp, #0x88]
0040e7fa: adds         r3, #0x18
0040e7fc: str          r2, [r3]
0040e7fe: ldr          r3, [sp, #0x64]
0040e800: ldr          r2, [pc, #0x124] ; literal 0x565450
0040e802: ldr          r1, [sp, #0x88]
0040e804: adds         r1, #0x18
0040e806: ldr          r1, [r1]
0040e808: rsb.w        r1, r1, #0x7d000
0040e80c: ldr          r0, [sp, #0x88]
0040e80e: add.w        r4, r0, #0x14
0040e812: ldr          r0, [sp, #0x88]
0040e814: adds         r0, #0x18
0040e816: ldr          r4, [r4]
0040e818: ldr          r0, [r0]
0040e81a: add          r0, r4
0040e81c: bl           #0x55abb0
0040e820: str          r0, [sp, #0x20]
0040e822: ldr          r3, [sp, #0x88]
0040e824: adds         r3, #0x18
0040e826: ldr          r2, [r3]
0040e828: ldr          r3, [sp, #0x20]
0040e82a: add          r2, r3
0040e82c: ldr          r3, [sp, #0x88]
0040e82e: adds         r3, #0x18
0040e830: str          r2, [r3]
0040e832: ldr          r3, [sp, #0x68]
0040e834: ldr          r2, [pc, #0xec] ; literal 0x565468
0040e836: ldr          r1, [sp, #0x88]
0040e838: adds         r1, #0x18
0040e83a: ldr          r1, [r1]
0040e83c: rsb.w        r1, r1, #0x7d000
0040e840: ldr          r0, [sp, #0x88]
0040e842: add.w        r4, r0, #0x14
0040e846: ldr          r0, [sp, #0x88]
0040e848: adds         r0, #0x18
0040e84a: ldr          r4, [r4]
0040e84c: ldr          r0, [r0]
0040e84e: add          r0, r4
0040e850: bl           #0x55abb0
0040e854: str          r0, [sp, #0x28]
0040e856: ldr          r3, [sp, #0x88]
0040e858: adds         r3, #0x18
0040e85a: ldr          r2, [r3]
0040e85c: ldr          r3, [sp, #0x28]
0040e85e: add          r2, r3
0040e860: ldr          r3, [sp, #0x88]
0040e862: adds         r3, #0x18
0040e864: str          r2, [r3]
0040e866: ldr          r3, [sp, #0x6c]
0040e868: ldr          r2, [pc, #0xb4] ; literal 0x565484
0040e86a: ldr          r1, [sp, #0x88]
0040e86c: adds         r1, #0x18
0040e86e: ldr          r1, [r1]
0040e870: rsb.w        r1, r1, #0x7d000
0040e874: ldr          r0, [sp, #0x88]
0040e876: add.w        r4, r0, #0x14
0040e87a: ldr          r0, [sp, #0x88]
0040e87c: adds         r0, #0x18
0040e87e: ldr          r4, [r4]
0040e880: ldr          r0, [r0]
0040e882: add          r0, r4
0040e884: bl           #0x55abb0
0040e888: str          r0, [sp, #0x30]
0040e88a: ldr          r3, [sp, #0x88]
0040e88c: adds         r3, #0x18
0040e88e: ldr          r2, [r3]
0040e890: ldr          r3, [sp, #0x30]
0040e892: add          r2, r3
0040e894: ldr          r3, [sp, #0x88]
0040e896: adds         r3, #0x18
0040e898: str          r2, [r3]
0040e89a: ldr          r3, [sp, #0x70]
0040e89c: ldr          r2, [pc, #0x7c] ; literal 0x5654a8
0040e89e: ldr          r1, [sp, #0x88]
0040e8a0: adds         r1, #0x18
0040e8a2: ldr          r1, [r1]
0040e8a4: rsb.w        r1, r1, #0x7d000
0040e8a8: ldr          r0, [sp, #0x88]
0040e8aa: add.w        r4, r0, #0x14
0040e8ae: ldr          r0, [sp, #0x88]
0040e8b0: adds         r0, #0x18
0040e8b2: ldr          r4, [r4]
0040e8b4: ldr          r0, [r0]
0040e8b6: add          r0, r4
0040e8b8: bl           #0x55abb0
0040e8bc: str          r0, [sp, #0x38]
0040e8be: ldr          r3, [sp, #0x88]
0040e8c0: adds         r3, #0x18
0040e8c2: ldr          r2, [r3]
0040e8c4: ldr          r3, [sp, #0x38]
0040e8c6: add          r2, r3
0040e8c8: ldr          r3, [sp, #0x88]
0040e8ca: adds         r3, #0x18
0040e8cc: str          r2, [r3]
0040e8ce: b            #0x40e904
0040e8d0: ldr          r3, [sp, #0x10]
0040e8d2: ldr          r2, [pc, #0x44] ; literal 0x5654cc
0040e8d4: ldr          r1, [sp, #0x88]
0040e8d6: adds         r1, #0x18
0040e8d8: ldr          r1, [r1]
0040e8da: rsb.w        r1, r1, #0x7d000
0040e8de: ldr          r0, [sp, #0x88]
0040e8e0: add.w        r4, r0, #0x14
0040e8e4: ldr          r0, [sp, #0x88]
0040e8e6: adds         r0, #0x18
0040e8e8: ldr          r4, [r4]
0040e8ea: ldr          r0, [r0]
0040e8ec: add          r0, r4
0040e8ee: bl           #0x55abb0
0040e8f2: str          r0, [sp, #0x40]
0040e8f4: ldr          r3, [sp, #0x88]
0040e8f6: adds         r3, #0x18
0040e8f8: ldr          r2, [r3]
0040e8fa: ldr          r3, [sp, #0x40]
0040e8fc: add          r2, r3
0040e8fe: ldr          r3, [sp, #0x88]
0040e900: adds         r3, #0x18
0040e902: str          r2, [r3]
0040e904: ldr          r3, [sp, #0x10]
0040e906: str          r3, [sp, #0x48]
0040e908: ldr          r0, [sp, #0x48]
0040e90a: add          sp, #0x78
0040e90c: bl           #0x4018f4
0040e910: pop.w        {r4, fp}
0040e914: ldr          pc, [sp], #0xc
