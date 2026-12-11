00513dd4: adds     r0, r6, r7
00513dd6: ldr      r3, [r3]
00513dd8: blx      r3
00513dda: ldrb.w   r3, [r5, #0xb8]
00513dde: cbz      r3, #0x513e06
00513de0: ldr.w    r3, [r5, #0xb4]
00513de4: movw     r7, #0x1130
00513de8: ldr      r6, [r3, #0x20]
00513dea: adds     r0, r6, r7
00513dec: bl       #0x507fdc
00513df0: mov      r4, r0
00513df2: cbnz     r4, #0x513e00
00513df4: ldr      r3, [r6, r7]
00513df6: adds     r0, r6, r7
00513df8: ldr      r3, [r3]
00513dfa: blx      r3
00513dfc: mov      r4, r0
00513dfe: cbz      r4, #0x513e06
00513e00: ldr      r1, [pc, #0x124] ; =00587690 'CPreviewConfigurer::ConfigureASF failed = %d'
00513e02: ldr      r0, [pc, #0x120] ; =005ed734 .rdata:005ed734
00513e04: b        #0x513ee4
00513e06: ldr.w    r3, [r5, #0xb4]
00513e0a: ldr      r1, [r5, #4]
00513e0c: movw     r7, #0x5690
00513e10: ldr      r6, [r3, #0x20]
00513e12: adds     r0, r6, r7
00513e14: bl       #0x502e0c
00513e18: mov      r4, r0
00513e1a: cmp      r4, #0
00513e1c: bne      #0x513eda
00513e1e: ldr      r3, [r6, r7]
00513e20: adds     r0, r6, r7
00513e22: ldr      r3, [r3]
00513e24: blx      r3
00513e26: ldr.w    r3, [r5, #0xb4]
00513e2a: movw     r7, #0x57e0
00513e2e: ldr      r6, [r3, #0x20]
00513e30: adds     r0, r6, r7
00513e32: bl       #0x5249f4
00513e36: mov      r4, r0
00513e38: cmp      r4, #0
00513e3a: bne      #0x513ed4
00513e3c: ldr      r3, [r6, r7]
00513e3e: adds     r0, r6, r7
00513e40: ldr      r3, [r3]
00513e42: blx      r3
00513e44: ldr.w    r3, [r5, #0xb4]
00513e48: movw     r6, #0x4cec
00513e4c: ldr      r4, [r3, #0x20]
00513e4e: adds     r0, r4, r6
00513e50: bl       #0x5061e8
00513e54: mov      r2, r0
00513e56: cbnz     r2, #0x513e62
00513e58: ldr      r3, [r4, r6]
00513e5a: adds     r0, r4, r6
00513e5c: ldr      r3, [r3]
00513e5e: blx      r3
00513e60: b        #0x513e6a
00513e62: ldr      r1, [pc, #0xbc] ; =00587730 'CPreviewConfigurer::ConfigureCPPDenoise failed = %d'
00513e64: ldr      r0, [pc, #0xb4] ; =005ed714 .rdata:005ed714
00513e66: bl       #0x426700
00513e6a: ldr.w    r3, [r5, #0xb4]
00513e6e: movw     r7, #0x5624
00513e72: ldr      r6, [r3, #0x20]
00513e74: adds     r0, r6, r7
00513e76: bl       #0x521060
00513e7a: mov      r4, r0
00513e7c: cbnz     r4, #0x513ece
00513e7e: ldr      r3, [r6, r7]
00513e80: adds     r0, r6, r7
00513e82: ldr      r3, [r3]
00513e84: blx      r3
00513e86: ldr      r3, [r5, #4]
00513e88: mov      r1, sp
00513e8a: movs     r4, #0
00513e8c: mov      r0, r3
00513e8e: ldr      r3, [r3]
00513e90: ldr.w    r3, [r3, #0x50c]
