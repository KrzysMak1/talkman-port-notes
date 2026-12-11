00539970: ldr      r1, [pc, #0x39c] ; =005943ec 'NokiaElfsPlugIn: aResults.AECResults.ExposureTimeUs = %d'
00539972: ldr      r0, [pc, #0x398] ; =005f2790 .rdata:005f2790
00539974: bl       #0x426700
00539978: ldrh     r2, [r6, #0x14]
0053997a: ldr      r1, [pc, #0x38c] ; =00594428 'NokiaElfsPlugIn: aResults.AECResults.AnalogGain = %d'
0053997c: ldr      r0, [pc, #0x384] ; =005f1af8 .rdata:005f1af8
0053997e: bl       #0x426700
00539982: ldrh     r2, [r6, #0x18]
00539984: ldr      r1, [pc, #0x378] ; =0059456c 'NokiaElfsPlugIn: aResults.AECResults.DigitalGain = %d'
00539986: ldr      r0, [pc, #0x374] ; =005f17c8 .rdata:005f17c8
00539988: bl       #0x426700
0053998c: ldrh     r2, [r6, #0x1c]
0053998e: ldr      r1, [pc, #0x368] ; =005945a8 'NokiaElfsPlugIn: aResults.AECResults.DigitalGainISPPreStats = %d'
00539990: ldr      r0, [pc, #0x360] ; =005f1f08 .rdata:005f1f08
00539992: bl       #0x426700
00539996: ldr.w    r2, [r5, #0x244]
0053999a: ldr      r1, [pc, #0x354] ; =005944e8 'NokiaElfsPlugIn: m_previouslyUpdatedAECResults.ExposureTimeUs = %d'
0053999c: ldr      r0, [pc, #0x34c] ; =005f18d8 .rdata:005f18d8
0053999e: bl       #0x426700
005399a2: ldrh.w   r2, [r5, #0x24c]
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
