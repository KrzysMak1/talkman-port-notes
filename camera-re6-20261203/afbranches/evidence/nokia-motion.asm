0053c60c: mov.w    sb, #0
0053c610: ldr      r3, [r3, #4]
0053c612: ldrd     r4, sl, [sp, #0x60]
0053c616: strb.w   r1, [r3, #0x13d]
0053c61a: str.w    r2, [r6, #0x110]
0053c61e: str.w    sb, [r6, #0x120]
0053c622: ldr      r0, [r4, #8]
0053c624: cbz      r0, #0x53c646
0053c626: ldrb.w   r3, [r0, #0x28]
0053c62a: cbz      r3, #0x53c646
0053c62c: movs     r3, #2
0053c62e: str      r3, [sp, #8]
0053c630: movs     r3, #3
0053c632: str      r3, [sp]
0053c634: movs     r3, #2
0053c636: str      r2, [sp, #4]
0053c638: movs     r1, #5
0053c63a: movw     r2, #0x105
0053c63e: str.w    sb, [sp, #0xc]
0053c642: bl       #0x444990
0053c646: ldr      r2, [sp, #0x5c]
0053c648: cbz      r2, #0x53c662
0053c64a: ldrb.w   r3, [r2, #0x28]
0053c64e: cbz      r3, #0x53c662
0053c650: ldr      r3, [r2, #0x10]
0053c652: subs     r3, r3, #1
0053c654: str      r3, [r2, #0x10]
0053c656: b        #0x53c662
0053c658: cbz      r3, #0x53c662
0053c65a: ldr      r1, [pc, #0x178] ; =00596680 'NokiaElfsPlugIn: RunNokiaComponents: Error: Unsupported camera sensor orientation information.'
0053c65c: ldr      r0, [pc, #0x170] ; =005f12a8 .rdata:005f12a8
0053c65e: bl       #0x426700
0053c662: ldr      r0, [r7, #0x20]
0053c664: bl       #0x442e80
0053c668: mov      r5, r0
0053c66a: ldr      r0, [r7, #0x20]
0053c66c: bl       #0x442f4c
0053c670: ldr.w    r3, [r7, #0x498]
0053c674: mov      r6, r0
0053c676: ldr      r3, [r3, #4]
0053c678: ldr      r3, [r3, #4]
0053c67a: cmp      r3, #0
0053c67c: beq.w    #0x53c79e
0053c680: movs     r3, #0
0053c682: str      r3, [sp, #0x10]
0053c684: mvn      r3, #0x7f
0053c688: strb.w   r3, [sp, #0x14]
0053c68c: ldr      r3, [r7, #0x1c]
0053c68e: add      r1, sp, #0x14
0053c690: mov      r0, r3
0053c692: ldr      r3, [r3]
0053c694: ldr.w    r3, [r3, #0x8c]
0053c698: blx      r3
0053c69a: ldrsb.w  r3, [sp, #0x14]
0053c69e: cmn.w    r3, #0x80
0053c6a2: it       eq
0053c6a4: moveq    r2, #0
0053c6a6: beq      #0x53c6b2
0053c6a8: addw     r3, r3, #0x111
0053c6ac: add.w    r3, r3, r3, lsl #2
0053c6b0: lsls     r2, r3, #1
0053c6b2: ldr      r1, [pc, #0x118] ; =005966e0 'NokiaElfsPlugIn: SensorTemperaturePerFrame %lu'
0053c6b4: ldr      r0, [pc, #0x110] ; =005f2570 .rdata:005f2570
0053c6b6: str      r2, [sp, #0x10]
0053c6b8: bl       #0x426700
0053c6bc: movs     r3, #0x24
0053c6be: str      r3, [sp, #4]
0053c6c0: add      r3, sp, #0x68
0053c6c2: str      r3, [sp]
0053c6c4: ldr.w    r3, [r7, #0x498]
0053c6c8: ldr      r1, [pc, #0xf8] ; =0022241c 
0053c6ca: add      r2, sp, #0x10
0053c6cc: ldr      r0, [r3, #4]
0053c6ce: movs     r3, #4
0053c6d0: bl       #0x43db04
0053c6d4: ldr      r3, [sp, #0x68]
0053c6d6: cbz      r3, #0x53c6dc
0053c6d8: movs     r3, #1
0053c6da: b        #0x53c6de
0053c6dc: movs     r3, #0
0053c6de: strb.w   r3, [r7, #0x1b4]
0053c6e2: ldr      r3, [sp, #0x6c]
0053c6e4: str.w    r3, [r7, #0x1b8]
0053c6e8: ldr      r3, [sp, #0x70]
0053c6ea: str.w    r3, [r7, #0x1bc]
0053c6ee: ldr      r3, [sp, #0x74]
0053c6f0: str.w    r3, [r7, #0x1c0]
0053c6f4: ldr      r3, [sp, #0x78]
0053c6f6: cbz      r3, #0x53c6fc
0053c6f8: movs     r2, #1
0053c6fa: b        #0x53c6fe
0053c6fc: movs     r2, #0
0053c6fe: vldr     s5, [sp, #0x84]
0053c702: vldr     s16, [pc, #0xbc]
0053c706: vldr     s4, [sp, #0x7c]
0053c70a: vldr     s3, [sp, #0x80]
0053c70e: ldr      r1, [pc, #0xac] ; =005967a8 'NokiaElfsPlugin: GyroX = %11d , GyroY = %11d, GyroZ = %11d'
0053c710: vmul.f32 s2, s5, s16
0053c714: vmul.f32 s0, s3, s16
0053c718: vmul.f32 s1, s4, s16
0053c71c: vcvt.s32.f32 s2, s2
0053c720: vcvt.s32.f32 s0, s0
0053c724: ldr      r0, [pc, #0x90] ; =005f18f8 .rdata:005f18f8
0053c726: vcvt.s32.f32 s1, s1
0053c72a: strb.w   r2, [r7, #0x1c4]
0053c72e: vmov     r4, s2
0053c732: vstr     s4, [r7, #0x1c8]
0053c736: vmov     r3, s0
0053c73a: vstr     s3, [r7, #0x1cc]
0053c73e: vmov     r2, s1
0053c742: vstr     s5, [r7, #0x1d0]
0053c746: str      r4, [sp]
0053c748: bl       #0x426700
0053c74c: vldr     s0, [sp, #0x74]
0053c750: vldr     s1, [sp, #0x70]
0053c754: vldr     s2, [sp, #0x6c]
0053c758: ldr      r1, [pc, #0x58] ; =005967e4 'NokiaElfsPlugin: AccX = %11d, AccY = %11d, AccZ = %11d'
0053c75a: vmul.f32 s0, s0, s16
0053c75e: vmul.f32 s1, s1, s16
0053c762: vmul.f32 s2, s2, s16
0053c766: vcvt.s32.f32 s3, s0
0053c76a: vcvt.s32.f32 s0, s2
0053c76e: ldr      r0, [pc, #0x40] ; =005f14e8 .rdata:005f14e8
0053c770: vcvt.s32.f32 s1, s1
0053c774: vmov     r4, s3
0053c778: vmov     r2, s0
0053c77c: vmov     r3, s1
0053c780: str      r4, [sp]
0053c782: bl       #0x426700
0053c786: ldr      r1, [pc, #0x24] ; =00596754 'NokiaElfsPlugin: thermal=%d'
0053c788: ldr      r0, [pc, #0x1c] ; =005f1898 .rdata:005f1898
0053c78a: ldr      r2, [sp, #0x88]
0053c78c: bl       #0x426700
0053c790: ldr      r0, [r7, #0x10]
0053c792: ldr      r1, [sp, #0x88]
0053c794: ldr      r3, [r0]
0053c796: ldr.w    r3, [r3, #0x7a0]
0053c79a: blx      r3
0053c79c: b        #0x53c890
0053c79e: vldr     s0, [pc, #4]
0053c7a2: b        #0x53c870
0053c7a4: movs     r0, r0
0053c7a6: movs     r0, r0
0053c7a8: adds     r0, r3, r2
0053c7aa: lsls     r7, r3, #1
0053c7ac: str      r4, [r2, #0x74]
0053c7ae: lsls     r1, r3, #1
0053c7b0: asrs     r0, r5, #0x13
0053c7b2: lsls     r7, r3, #1
0053c7b4: str      r4, [r4, #0x7c]
0053c7b6: lsls     r1, r3, #1
0053c7b8: adds     r0, r7, r3
0053c7ba: lsls     r7, r3, #1
0053c7bc: str      r0, [r5, #0x78]
0053c7be: lsls     r1, r3, #1
0053c7c0: movs     r0, r0
0053c7c2: cmn      r0, r1
0053c7c4: movs     r4, #0x1c
0053c7c6: movs     r2, r4
0053c7c8: movs     r5, #0x70
0053c7ca: lsls     r7, r3, #1
0053c7cc: str      r0, [r4, #0x6c]
0053c7ce: lsls     r1, r3, #1
0053c7d0: asrs     r0, r5, #0xa
0053c7d2: lsls     r7, r3, #1
0053c7d4: str      r0, [r0, #0x68]
0053c7d6: lsls     r1, r3, #1
0053c7d8: lsrs     r0, r3, #0x1e
0053c7da: lsls     r7, r3, #1
0053c7dc: str      r0, [r2, #0x70]
0053c7de: lsls     r1, r3, #1
0053c7e0: asrs     r0, r3, #7
0053c7e2: lsls     r7, r3, #1
0053c7e4: lsls     r0, r7
0053c7e6: lsls     r1, r3, #1
0053c7e8: movs     r0, #0xd8
0053c7ea: lsls     r7, r3, #1
0053c7ec: subs     r7, #0x20
0053c7ee: lsls     r1, r3, #1
0053c7f0: movs     r1, #0x98
0053c7f2: lsls     r7, r3, #1
0053c7f4: str      r0, [r6, #0x54]
0053c7f6: lsls     r1, r3, #1
0053c7f8: movs     r1, #0xa8
0053c7fa: lsls     r7, r3, #1
0053c7fc: str      r0, [r3, #0x50]
0053c7fe: lsls     r1, r3, #1
0053c800: movs     r7, #0xe0
0053c802: lsls     r7, r3, #1
0053c804: str      r0, [r4, #0x60]
0053c806: lsls     r1, r3, #1
0053c808: subs     r0, r1, r6
0053c80a: lsls     r7, r3, #1
0053c80c: str      r0, [r1, #0x5c]
0053c80e: lsls     r1, r3, #1
0053c810: subs     r0, r7, r2
0053c812: lsls     r7, r3, #1
0053c814: str      r0, [r7, #0x40]
0053c816: lsls     r1, r3, #1
0053c818: movs     r3, #0x90
0053c81a: lsls     r7, r3, #1
0053c81c: str      r0, [r5, #0x3c]
0053c81e: lsls     r1, r3, #1
0053c820: movs     r3, #0xb0
0053c822: lsls     r7, r3, #1
0053c824: str      r0, [r2, #0x4c]
0053c826: lsls     r1, r3, #1
0053c828: adds     r0, r1, #6
0053c82a: lsls     r7, r3, #1
0053c82c: str      r0, [r1, #0x48]
0053c82e: lsls     r1, r3, #1
0053c830: subs     r0, r3, r4
0053c832: lsls     r7, r3, #1
0053c834: str      r0, [r0, #0x2c]
0053c836: lsls     r1, r3, #1
0053c838: subs     r0, r5, #0
0053c83a: lsls     r7, r3, #1
0053c83c: str      r0, [r2, #0x30]
0053c83e: lsls     r1, r3, #1
0053c840: adds     r0, r3, r1
0053c842: lsls     r7, r3, #1
0053c844: str      r0, [r3, #0x38]
0053c846: lsls     r1, r3, #1
0053c848: adds     r0, r7, r1
0053c84a: lsls     r7, r3, #1
0053c84c: str      r0, [r3, #0x34]
0053c84e: lsls     r1, r3, #1
0053c850: asrs     r0, r1, #0xd
0053c852: lsls     r7, r3, #1
0053c854: str      r4, [r5, #0x20]
0053c856: lsls     r1, r3, #1
0053c858: subs     r0, r7, r6
0053c85a: lsls     r7, r3, #1
0053c85c: str      r0, [r6, #0x1c]
0053c85e: lsls     r1, r3, #1
0053c860: asrs     r0, r3, #0x18
0053c862: lsls     r7, r3, #1
0053c864: str      r4, [r1, #0x28]
0053c866: lsls     r1, r3, #1
0053c868: lsrs     r0, r1, #0x1d
0053c86a: lsls     r7, r3, #1
0053c86c: str      r0, [r4, #0x24]
0053c86e: lsls     r1, r3, #1
0053c870: strb.w   sb, [r7, #0x1b4]
0053c874: strb.w   sb, [r7, #0x1c4]
0053c878: vstr     s0, [r7, #0x1b8]
0053c87c: vstr     s0, [r7, #0x1bc]
0053c880: vstr     s0, [r7, #0x1c0]
0053c884: vstr     s0, [r7, #0x1c8]
0053c888: vstr     s0, [r7, #0x1cc]
0053c88c: vstr     s0, [r7, #0x1d0]
0053c890: ldr.w    r3, [r5, #0xbe0]
0053c894: ldr.w    r2, [r7, #0x310]
0053c898: ldr.w    r1, [pc, #0x714] ; =00596770 'NokiaElfsPlugIn: frame: %d, 3A state: %d, 3A mode: %d'
0053c89c: ldr.w    r0, [pc, #0x70c] ; =005f1d78 .rdata:005f1d78
0053c8a0: str      r6, [sp]
0053c8a2: bl       #0x426700
0053c8a6: ldr.w    r3, [r5, #0xbe0]
0053c8aa: cmp      r3, #6
0053c8ac: bne      #0x53c8c8
0053c8ae: cmp      r6, #2
0053c8b0: bne      #0x53c8c8
0053c8b2: ldr.w    r1, [pc, #0x6f4] ; =00596900 'NokiaElfsPlugIn: 3A on hold'
0053c8b6: ldr.w    r0, [pc, #0x6ec] ; =005f1ec8 .rdata:005f1ec8
0053c8ba: bl       #0x426700
0053c8be: mov.w    sl, #0
0053c8c2: str.w    sl, [r7, #0x310]
0053c8c6: b        #0x53c8e4
0053c8c8: mov      r1, sl
0053c8ca: mov      r0, r7
0053c8cc: bl       #0x5393f8
0053c8d0: mov      r8, r0
0053c8d2: cbz      r0, #0x53c8e0
0053c8d4: ldr.w    r1, [pc, #0x6c8] ; =005968b0 'NokiaElfsPlugIn::RunViewFinderStats: Error in running NIPS3A and NokiaAnalyzer'
0053c8d8: ldr.w    r0, [pc, #0x6c0] ; =005f1ba8 .rdata:005f1ba8
