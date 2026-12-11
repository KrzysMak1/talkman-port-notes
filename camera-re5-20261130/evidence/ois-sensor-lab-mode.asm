0040e644: ldr.w    sb, [pc, #0x3cc] ; =00831ef0 .data:00831ef0
0040e648: movs     r4, #1
0040e64a: cmp.w    sl, #0
0040e64e: beq.w    #0x40e85c
0040e652: cmp.w    r8, #0
0040e656: beq.w    #0x40e85c
0040e65a: ldrsb    r1, [r5, #-0x11]
0040e65e: ldrsb    r3, [sb, #-0xe]
0040e662: cmp      r1, r3
0040e664: ldrsb    r3, [sb, #-0x36]
0040e668: blt.w    #0x40e856
0040e66c: cmp      r1, r3
0040e66e: bgt.w    #0x40e85c
0040e672: ldrh.w   r1, [sb, #0x6c]
0040e676: ldr      r3, [pc, #0x3d4] ; =55555556 
0040e678: smull    r3, r2, r1, r3
0040e67c: vldr     d1, [pc, #0x3c4]
0040e680: vldr     d0, [pc, #0x3b8]
0040e684: add.w    r3, r2, r2, lsr #31
0040e688: uxth     r3, r3
0040e68a: str      r3, [sp, #0x10]
0040e68c: bl       #0x422110
0040e690: ldr      r3, [pc, #0x3a4] ; =00831ecf .data:00831ecf
0040e692: movs     r4, #0
0040e694: movs     r2, #2
0040e696: str      r3, [sp, #4]
0040e698: movs     r3, #1
0040e69a: movw     r1, #0x526
0040e69e: movs     r0, #0x7c
0040e6a0: vmov.f64 d8, d0
0040e6a4: str      r4, [sp]
0040e6a6: bl       #0x40b5f4
0040e6aa: ldr      r3, [pc, #0x388] ; =00831ee3 .data:00831ee3
0040e6ac: movs     r2, #2
0040e6ae: movw     r1, #0x527
0040e6b2: str      r3, [sp, #4]
0040e6b4: movs     r3, #1
0040e6b6: movs     r0, #0x7c
0040e6b8: str      r4, [sp]
0040e6ba: bl       #0x40b5f4
0040e6be: movs     r3, #3
0040e6c0: strb.w   r3, [sp, #8]
0040e6c4: add      r3, sp, #8
0040e6c6: str      r3, [sp, #4]
0040e6c8: movs     r3, #1
0040e6ca: movs     r2, #2
0040e6cc: mov.w    r1, #0x520
0040e6d0: movs     r0, #0x7c
0040e6d2: str      r4, [sp]
0040e6d4: bl       #0x40b5f4
0040e6d8: ldrsb    r4, [r5, #-0x11]
0040e6dc: mov      r6, r0
0040e6de: vmov     s0, r4
0040e6e2: vcvt.f64.s32 d1, s0
0040e6e6: vmov.f64 d0, d8
0040e6ea: bl       #0x422110
0040e6ee: ldr.w    r2, [sb, #0x38]
0040e6f2: ldr      r1, [pc, #0x33c] ; =0042b1b8 'Gain margin - Pitch gain %d (iteration %d)'
0040e6f4: ldr      r0, [pc, #0x334] ; =004384b8 .rdata:004384b8
0040e6f6: lsrs     r2, r2, #2
0040e6f8: mov      r3, r4
0040e6fa: vmov     s4, r2
0040e6fe: vcvt.f64.u32 d2, s4
0040e702: vmul.f64 d0, d0, d2
0040e706: vcvt.s32.f64 s0, d0
0040e70a: vmov     r2, s0
0040e70e: str      r2, [sp, #0xc]
0040e710: bl       #0x41f458
0040e714: add      r3, sp, #0xc
0040e716: str      r3, [sp, #4]
0040e718: movs     r7, #1
0040e71a: movs     r3, #4
0040e71c: movs     r2, #2
0040e71e: movw     r1, #0x8168
0040e722: movs     r0, #0x7c
0040e724: str      r7, [sp]
0040e726: bl       #0x40b5f4
0040e72a: ldr      r3, [pc, #0x2ec] ; =00460d9c .data:00460d9c
0040e72c: mov      r5, r0
0040e72e: ldrsb    r4, [r3, #-0x11]
0040e732: vmov     s0, r4
0040e736: vcvt.f64.s32 d1, s0
0040e73a: vmov.f64 d0, d8
0040e73e: bl       #0x422110
0040e742: ldr.w    r2, [sb]
0040e746: ldr      r1, [pc, #0x2e0] ; =0042b1e4 'Gain margin - Yaw gain %d (iteration %d)'
0040e748: ldr      r0, [pc, #0x2d8] ; =00439008 .rdata:00439008
0040e74a: lsrs     r2, r2, #2
0040e74c: mov      r3, r4
0040e74e: vmov     s4, r2
0040e752: vcvt.f64.u32 d2, s4
0040e756: vmul.f64 d0, d0, d2
0040e75a: vcvt.s32.f64 s0, d0
0040e75e: vmov     r2, s0
0040e762: str      r2, [sp, #0xc]
0040e764: bl       #0x41f458
0040e768: add      r3, sp, #0xc
0040e76a: str      r3, [sp, #4]
0040e76c: movs     r3, #4
0040e76e: movs     r2, #2
0040e770: movw     r1, #0x8204
0040e774: movs     r0, #0x7c
0040e776: str      r7, [sp]
0040e778: bl       #0x40b5f4
0040e77c: movs     r3, #0
0040e77e: str      r3, [sp, #0xc]
0040e780: add      r3, sp, #0xc
0040e782: str      r3, [sp, #4]
0040e784: mov      r4, r0
0040e786: movs     r3, #4
0040e788: movs     r2, #2
0040e78a: movw     r1, #0x85c0
0040e78e: movs     r0, #0x7c
0040e790: str      r7, [sp]
0040e792: bl       #0x40b5f4
0040e796: orr.w    r3, r0, r6
0040e79a: orrs     r3, r4
0040e79c: orr.w    r7, r3, r5
0040e7a0: ldrh.w   r3, [sb, #0x6c]
0040e7a4: movs     r5, #0
0040e7a6: cmp      r3, #0
0040e7a8: beq      #0x40e842
0040e7aa: movs     r6, #0
0040e7ac: add.w    r3, r5, sl
0040e7b0: str      r3, [sp, #4]
0040e7b2: movs     r3, #0
0040e7b4: str      r3, [sp]
0040e7b6: movs     r3, #1
0040e7b8: movs     r2, #2
0040e7ba: movw     r1, #0x54a
0040e7be: movs     r0, #0x7c
0040e7c0: bl       #0x40b594
0040e7c4: add.w    r3, r5, r8
0040e7c8: str      r3, [sp, #4]
0040e7ca: mov      r4, r0
0040e7cc: movs     r5, #0
0040e7ce: movs     r3, #1
0040e7d0: movs     r2, #2
0040e7d2: movw     r1, #0x54b
0040e7d6: movs     r0, #0x7c
0040e7d8: str      r5, [sp]
0040e7da: bl       #0x40b594
0040e7de: orr.w    r3, r0, r4
0040e7e2: orrs     r7, r3
0040e7e4: ldr      r3, [sp, #0x10]
0040e7e6: cmp      r6, r3
0040e7e8: bne      #0x40e834
0040e7ea: movs     r3, #0x58
0040e7ec: strb.w   r3, [sp, #8]
0040e7f0: ldr      r3, [pc, #0x22c] ; =00831eae .data:00831eae
0040e7f2: movs     r2, #2
0040e7f4: movw     r1, #0x526
0040e7f8: str      r3, [sp, #4]
0040e7fa: movs     r3, #1
0040e7fc: movs     r0, #0x7c
0040e7fe: str      r5, [sp]
0040e800: bl       #0x40b5f4
0040e804: ldr      r3, [pc, #0x214] ; =00831ebb .data:00831ebb
0040e806: movs     r2, #2
0040e808: movw     r1, #0x527
0040e80c: str      r3, [sp, #4]
0040e80e: movs     r3, #1
0040e810: movs     r0, #0x7c
0040e812: str      r5, [sp]
0040e814: bl       #0x40b5f4
0040e818: movs     r3, #3
0040e81a: strb.w   r3, [sp, #8]
0040e81e: add      r3, sp, #8
0040e820: str      r3, [sp, #4]
0040e822: movs     r3, #1
0040e824: movs     r2, #2
0040e826: movs     r0, #0x7c
0040e828: mov.w    r1, #0x520
0040e82c: str      r5, [sp]
0040e82e: bl       #0x40b5f4
0040e832: mov      r7, r0
0040e834: adds     r3, r6, #1
0040e836: uxth     r5, r3
0040e838: ldrh.w   r3, [sb, #0x6c]
0040e83c: mov      r6, r5
0040e83e: cmp      r5, r3
0040e840: blo      #0x40e7ac
0040e842: ldr      r2, [pc, #0x1d4] ; =00460d9c .data:00460d9c
0040e844: ldrb     r3, [r2, #-0x11]
0040e848: adds     r3, r3, #1
0040e84a: sxtb     r1, r3
0040e84c: ldrsb    r3, [sb, #-0x36]
0040e850: strb     r1, [r2, #-0x11]
0040e854: movs     r4, #1
0040e856: cmp      r1, r3
0040e858: ble.w    #0x40e9de
0040e85c: mov      r3, sb
0040e85e: adds     r3, #0x38
0040e860: str      r3, [sp, #4]
0040e862: movs     r3, #4
0040e864: movs     r2, #2
0040e866: movw     r1, #0x8168
0040e86a: movs     r0, #0x7c
0040e86c: str      r4, [sp]
0040e86e: bl       #0x40b5f4
0040e872: mov      r6, r0
0040e874: movs     r0, #0x7c
0040e876: movs     r3, #4
0040e878: movs     r2, #2
0040e87a: movw     r1, #0x8204
0040e87e: str.w    sb, [sp, #4]
0040e882: str      r4, [sp]
0040e884: bl       #0x40b5f4
0040e888: mov      r3, sb
0040e88a: adds     r3, #0x48
0040e88c: str      r3, [sp, #4]
0040e88e: mov      r5, r0
0040e890: movs     r3, #4
0040e892: movs     r2, #2
0040e894: movw     r1, #0x8270
0040e898: movs     r0, #0x7c
0040e89a: str      r4, [sp]
0040e89c: bl       #0x40b5f4
0040e8a0: mov      r3, sb
0040e8a2: adds     r3, #0x68
0040e8a4: str      r3, [sp, #4]
0040e8a6: movs     r3, #1
0040e8a8: str      r3, [sp]
0040e8aa: mov      r4, r0
0040e8ac: movs     r3, #4
0040e8ae: movs     r2, #2
0040e8b0: movw     r1, #0x8278
0040e8b4: movs     r0, #0x7c
0040e8b6: bl       #0x40b5f4
0040e8ba: orr.w    r3, r0, r4
0040e8be: orrs     r3, r5
0040e8c0: orrs     r3, r6
0040e8c2: orrs     r7, r3
0040e8c4: movs     r3, #0
0040e8c6: strb     r3, [sb, #-0x36]
0040e8ca: strb     r3, [sb, #-0xe]
0040e8ce: ldr      r3, [pc, #0x148] ; =00460d9c .data:00460d9c
0040e8d0: movs     r2, #0x7f
0040e8d2: strb     r2, [r3, #-0x11]
0040e8d6: b        #0x40e9de
0040e8d8: cmp.w    sl, #0
0040e8dc: beq.w    #0x40e606
0040e8e0: cmp.w    r8, #0
0040e8e4: beq.w    #0x40e606
0040e8e8: ldr.w    sb, [pc, #0x128] ; =00831ef0 .data:00831ef0
0040e8ec: ldrb.w   r3, [r8]
0040e8f0: ldrb.w   r2, [sl]
0040e8f4: mov.w    sl, #1
0040e8f8: strb     r3, [sb, #-0x36]
0040e8fc: mov      r3, sb
0040e8fe: adds     r3, #0x48
0040e900: str      r3, [sp, #4]
0040e902: strb     r2, [sb, #-0xe]
0040e906: strb     r2, [r5, #-0x11]
0040e90a: movs     r3, #4
0040e90c: movs     r2, #2
0040e90e: movw     r1, #0x8270
0040e912: movs     r0, #0x7c
0040e914: str.w    sl, [sp]
0040e918: bl       #0x40b594
0040e91c: ldr.w    r3, [sb, #0x48]
0040e920: movs     r2, #7
0040e922: mov      r8, r0
0040e924: bfi      r3, r2, #0x18, #8
0040e928: str      r3, [sp, #0xc]
0040e92a: add      r3, sp, #0xc
0040e92c: str      r3, [sp, #4]
0040e92e: movs     r3, #4
0040e930: movs     r2, #2
0040e932: movw     r1, #0x8270
0040e936: movs     r0, #0x7c
0040e938: str.w    sl, [sp]
0040e93c: bl       #0x40b5f4
0040e940: mov      r3, sb
0040e942: adds     r3, #0x68
0040e944: str      r3, [sp, #4]
0040e946: mov      r7, r0
0040e948: movs     r3, #4
0040e94a: movs     r2, #2
0040e94c: movw     r1, #0x8278
0040e950: movs     r0, #0x7c
0040e952: str.w    sl, [sp]
0040e956: bl       #0x40b594
0040e95a: ldr.w    r3, [sb, #0x68]
0040e95e: movs     r2, #7
0040e960: mov      r6, r0
0040e962: bfi      r3, r2, #8, #8
0040e966: str      r3, [sp, #0xc]
0040e968: add      r3, sp, #0xc
0040e96a: str      r3, [sp, #4]
0040e96c: movs     r3, #4
0040e96e: movs     r2, #2
0040e970: movw     r1, #0x8278
0040e974: movs     r0, #0x7c
0040e976: str.w    sl, [sp]
0040e97a: bl       #0x40b5f4
0040e97e: mov      r3, sb
0040e980: adds     r3, #0x38
0040e982: str      r3, [sp, #4]
0040e984: mov      r5, r0
0040e986: movs     r3, #4
0040e988: movs     r2, #2
0040e98a: movw     r1, #0x8168
0040e98e: movs     r0, #0x7c
0040e990: str.w    sl, [sp]
0040e994: bl       #0x40b594
0040e998: mov      r4, r0
0040e99a: movs     r0, #0x7c
0040e99c: movs     r3, #4
0040e99e: movs     r2, #2
0040e9a0: movw     r1, #0x8204
0040e9a4: str.w    sb, [sp, #4]
0040e9a8: str.w    sl, [sp]
0040e9ac: bl       #0x40b594
0040e9b0: orr.w    r3, r0, r8
0040e9b4: orrs     r3, r4
0040e9b6: orrs     r3, r5
0040e9b8: orrs     r3, r6
0040e9ba: ldr      r1, [pc, #0x54] ; =0042b210 'Gain margin - Base pitch gain %d, base yaw gain %d'
0040e9bc: ldr      r0, [pc, #0x4c] ; =00438b78 .rdata:00438b78
0040e9be: ldr.w    r2, [sb, #0x38]
0040e9c2: orrs     r7, r3
0040e9c4: ldr.w    r3, [sb]
0040e9c8: bl       #0x41f458
0040e9cc: b        #0x40e9de
0040e9ce: ldr      r1, [pc, #0x38] ; =0042b244 '  OIS Center'
0040e9d0: ldr      r0, [pc, #0x30] ; =00438a28 .rdata:00438a28
0040e9d2: b        #0x40e9da
