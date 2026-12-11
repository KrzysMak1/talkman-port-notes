1001ea60: lsrs     r0, r1, #0x1c
1001ea62: str      r0, [sp, #0x308]
1001ea64: beq      #0x1001ea7e
1001ea66: movw     r2, #0x2df0
1001ea6a: movt     r2, #0x100d ; =100d2df0 .rdata:100d2df0
1001ea6e: movw     r3, #0xa16c
1001ea72: movt     r3, #0x100d ; =100da16c 'CProcessor_Run3a::FillAfParams'
1001ea76: ldrd     r0, r1, [r7]
1001ea7a: bl       #0x10005c90
1001ea7e: ldr.w    sb, [sp, #0x334]
1001ea82: mov      r0, sp
1001ea84: mov.w    r2, #0x2fc
1001ea88: ldrd     r3, r4, [sb, #0x24]
1001ea8c: add.w    r1, sb, #0x58
1001ea90: str      r3, [sp, #0x300]
1001ea92: ldrh.w   r3, [sb, #0xc]
1001ea96: str      r4, [sp, #0x304]
1001ea98: str      r3, [sp, #0x2fc]
1001ea9a: bl       #0x1007e144
1001ea9e: ldr      r4, [sp, #0x308]
1001eaa0: ldrd     r1, r2, [sb, #0x4c]
1001eaa4: ldr.w    r3, [sb, #0x54]
1001eaa8: ldr.w    r0, [r4, #0xd0]
1001eaac: bl       #0x10032514
1001eab0: ldr      r3, [sp, #0x330]
1001eab2: movs     r1, #0
1001eab4: cbnz     r0, #0x1001eac6
1001eab6: strb     r1, [r3]
1001eab8: strd     r1, r1, [r5, #0x10]
1001eabc: strd     r1, r1, [r5, #0x1c]
1001eac0: strd     r1, r1, [r5, #4]
1001eac4: b        #0x1001eaf2
1001eac6: movs     r2, #1
1001eac8: strb     r2, [r3]
1001eaca: ldr.w    r2, [r4, #0xd0]
1001eace: ldr      r3, [r2, #0x10]
1001ead0: str      r3, [r5, #0x10]
1001ead2: ldr      r3, [r2, #0x14]
1001ead4: str      r3, [r5, #0x14]
1001ead6: ldr.w    r2, [r4, #0xd0]
1001eada: ldr      r3, [r2, #0x1c]
1001eadc: str      r3, [r5, #0x1c]
1001eade: ldr      r3, [r2, #0x20]
1001eae0: str      r3, [r5, #0x20]
1001eae2: ldr.w    r3, [r4, #0xd0]
1001eae6: ldr      r3, [r3, #0x78]
1001eae8: str      r3, [r5, #4]
1001eaea: ldr.w    r3, [r4, #0xd0]
1001eaee: ldr      r3, [r3, #0x7c]
1001eaf0: str      r3, [r5, #8]
1001eaf2: str.w    r8, [r6, #4]
1001eaf6: ldrb.w   r2, [sb, #0x38]
1001eafa: movs     r3, #0x64
1001eafc: strb     r2, [r6, #8]
1001eafe: ldr.w    r2, [sb, #0x34]
1001eb02: cmp      r8, r2
1001eb04: beq      #0x1001eb08
1001eb06: strb     r3, [r6, #8]
1001eb08: cmp.w    r8, #1
1001eb0c: bgt      #0x1001eb12
1001eb0e: str      r1, [r6, #4]
1001eb10: strb     r3, [r6, #8]
1001eb12: ldr.w    r2, [sl]
1001eb16: tst.w    r2, #8
1001eb1a: beq      #0x1001eb3e
1001eb1c: movw     r2, #0x31a8
1001eb20: movt     r2, #0x100d ; =100d31a8 .rdata:100d31a8
1001eb24: movw     r3, #0xa16c
1001eb28: movt     r3, #0x100d ; =100da16c 'CProcessor_Run3a::FillAfParams'
1001eb2c: ldrd     r0, r1, [r7]
1001eb30: bl       #0x10005c90
1001eb34: movs     r0, #0
1001eb36: add.w    sp, sp, #0x30c
1001eb3a: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
1001eb3e: movs     r0, #0
1001eb40: add.w    sp, sp, #0x30c
1001eb44: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
1001eb48: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1001eb4c: add.w    fp, sp, #0x1c
1001eb50: sub      sp, #0x14
1001eb52: movw     sl, #0x9400
1001eb56: movt     sl, #0x100f ; =100f9400 .data:100f9400
1001eb5a: movw     r7, #0x9598
1001eb5e: movt     r7, #0x100f ; =100f9598 .data:100f9598
1001eb62: mov      sb, r3
1001eb64: ldr.w    r4, [sl]
1001eb68: mov      r5, r2
1001eb6a: mov      r8, r1
1001eb6c: tst.w    r4, #8
1001eb70: mov      r6, r0
1001eb72: beq      #0x1001eb8c
1001eb74: movw     r2, #0x2df0
1001eb78: movt     r2, #0x100d ; =100d2df0 .rdata:100d2df0
1001eb7c: movw     r3, #0xa18c
1001eb80: movt     r3, #0x100d ; =100da18c 'CProcessor_Run3a::FillExposureParams'
1001eb84: ldrd     r0, r1, [r7]
1001eb88: bl       #0x10005c90
1001eb8c: ldr.w    r4, [r6, #0xe4]
1001eb90: movw     r3, #0x8c1
1001eb94: movw     r2, #0xa1b8
1001eb98: movt     r2, #0x100d ; =100da1b8 .rdata:100da1b8
1001eb9c: str      r4, [sp, #8]
1001eb9e: ldr.w    r4, [sb, #0x3c]
1001eba2: str      r3, [sp]
1001eba4: movw     r3, #0x8694
1001eba8: movt     r3, #0x100d ; =100d8694 '..\\src\\CProcessor_Run3a.cpp'
1001ebac: movw     r1, #0xffff
1001ebb0: movs     r0, #4
1001ebb2: str      r4, [sp, #4]
1001ebb4: bl       #0x10005d0c
