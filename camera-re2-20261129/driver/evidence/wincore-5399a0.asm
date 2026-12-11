005399a0: mcr2     p8, #5, pc, c15, c5, #5
005399a4: movs     r2, #0x4c
005399a6: ldr      r1, [pc, #0x340] ; =0059452c 'NokiaElfsPlugIn: m_previouslyUpdatedAECResults.AnalogGain = %d'
005399a8: ldr      r0, [pc, #0x338] ; =005f1f78 .rdata:005f1f78
005399aa: bl       #0x426700
005399ae: ldr.w    r2, [r6, #0xbe0]
005399b2: ldr      r1, [pc, #0x32c] ; =0059464c 'NokiaElfsPlugIn: aResults.State = %d'
005399b4: ldr      r0, [pc, #0x324] ; =005f15b8 .rdata:005f15b8
005399b6: bl       #0x426700
005399ba: ldr      r3, [r6, #0x2c]
005399bc: ldr      r1, [pc, #0x318] ; =00594678 'NokiaElfsPlugIn: ConfigureDriver: FlashState = %d, FlashPower = %d, FlashCtrlPulseUs = %d, UseHighPowerMode = %d, UseAss'
005399be: ldr      r0, [pc, #0x314] ; =005f23d0 .rdata:005f23d0
005399c0: str.w    r3, [r5, #0x31c]
005399c4: ldrb.w   r3, [r6, #0x30]
005399c8: ldr.w    r2, [r5, #0x31c]
005399cc: strb.w   r3, [r5, #0x320]
005399d0: ldr      r3, [r6, #0x34]
005399d2: str.w    r3, [r5, #0x324]
005399d6: ldrb.w   r3, [r6, #0x38]
005399da: strb.w   r3, [r5, #0x328]
005399de: ldrb.w   r3, [r6, #0xb55]
005399e2: strb.w   r3, [r5, #0x329]
005399e6: ldrb.w   r3, [r6, #0x39]
005399ea: strb.w   r3, [r5, #0x32a]
005399ee: str      r3, [sp, #0xc]
005399f0: ldrb.w   r3, [r5, #0x329]
005399f4: str      r3, [sp, #8]
005399f6: ldrb.w   r3, [r5, #0x328]
005399fa: str      r3, [sp, #4]
005399fc: ldr.w    r3, [r5, #0x324]
00539a00: str      r3, [sp]
00539a02: ldrsb.w  r3, [r5, #0x320]
00539a06: bl       #0x426700
00539a0a: ldr      r3, [r5, #0x10]
00539a0c: add.w    r2, r5, #0x358
00539a10: add.w    r1, r5, #0x31c
00539a14: mov      r0, r3
00539a16: ldr      r3, [r3]
00539a18: ldr.w    r3, [r3, #0x6e8]
00539a1c: blx      r3
00539a1e: ldrh     r3, [r6, #0x14]
00539a20: strh.w   r3, [r5, #0x4a4]
00539a24: ldrh     r3, [r6, #0x20]
00539a26: strh.w   r3, [r5, #0x4a8]
00539a2a: ldrh     r3, [r6, #0x18]
00539a2c: strh.w   r3, [r5, #0x4a6]
00539a30: ldrh.w   r3, [r6, #0x40]
00539a34: strh.w   r3, [r5, #0x4c4]
00539a38: ldr      r3, [r6, #0xc]
00539a3a: str.w    r3, [r5, #0x4a0]
00539a3e: ldr      r3, [r6, #0x34]
00539a40: str.w    r3, [r5, #0x4b8]
00539a44: ldrb.w   r3, [r6, #0x30]
00539a48: strb.w   r3, [r5, #0x4b4]
00539a4c: ldr      r3, [r6, #0x2c]
00539a4e: str.w    r3, [r5, #0x4b0]
00539a52: vldr     s0, [r6, #0x24]
00539a56: vldr     s16, [pc, #0x278]
00539a5a: vcmpe.f32 s0, #0
