00467870: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00467874: add.w    fp, sp, #0x1c
00467878: sub      sp, #0x8c
0046787a: mov      r4, r0
0046787c: ldr      r3, [r4, #4]
0046787e: str      r4, [sp, #0x80]
00467880: cbnz     r3, #0x467894
00467882: bl       #0x4a3050
00467886: str      r0, [r4, #4]
00467888: cbnz     r0, #0x467894
0046788a: mvn      r0, #0x102
0046788e: add      sp, #0x8c
00467890: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00467894: ldr      r3, [r4, #4]
00467896: ldrb     r2, [r4, #0x10]
00467898: movw     r1, #0xa804
0046789c: movt     r1, #0x57 ; =0057a804 'iVersion'
004678a0: mov      r0, r3
004678a2: ldr      r3, [r3]
004678a4: ldr      r3, [r3, #0x14]
004678a6: blx      r3
004678a8: ldr      r3, [r4, #4]
004678aa: str      r0, [sp, #0x84]
004678ac: ldrb     r2, [r4, #0x11]
004678ae: mov      r0, r3
004678b0: ldr      r3, [r3]
004678b2: movw     r1, #0xd02c
004678b6: movt     r1, #0x57 ; =0057d02c 'iLensActuatorType'
004678ba: ldr      r3, [r3, #0x14]
004678bc: blx      r3
004678be: ldr      r3, [r4, #4]
004678c0: str      r0, [sp, #0x7c]
004678c2: ldrb     r2, [r4, #0x12]
004678c4: mov      r0, r3
004678c6: ldr      r3, [r3]
004678c8: movw     r1, #0xd040
004678cc: movt     r1, #0x57 ; =0057d040 'iStillOisBehavior'
004678d0: ldr      r3, [r3, #0x14]
004678d2: blx      r3
004678d4: ldr      r3, [r4, #4]
004678d6: str      r0, [sp, #0x74]
004678d8: ldrb     r2, [r4, #0x13]
004678da: mov      r0, r3
004678dc: ldr      r3, [r3]
004678de: movw     r1, #0xd054
004678e2: movt     r1, #0x57 ; =0057d054 'iPostureCompensationPercentage'
004678e6: ldr      r3, [r3, #0x14]
004678e8: blx      r3
004678ea: ldr      r3, [r4, #4]
004678ec: str      r0, [sp, #0x6c]
004678ee: ldrb     r2, [r4, #0x14]
004678f0: mov      r0, r3
004678f2: ldr      r3, [r3]
004678f4: movw     r1, #0xd074
004678f8: movt     r1, #0x57 ; =0057d074 'iFocusRangeLimitFarEndPct'
004678fc: ldr      r3, [r3, #0x14]
004678fe: blx      r3
00467900: ldr      r3, [r4, #4]
00467902: str      r0, [sp, #0x64]
00467904: ldrb     r2, [r4, #0x15]
00467906: mov      r0, r3
00467908: ldr      r3, [r3]
0046790a: movw     r1, #0xd090
0046790e: movt     r1, #0x57 ; =0057d090 'iFocusRangeLimitNearEndPct'
00467912: ldr      r3, [r3, #0x14]
00467914: blx      r3
00467916: ldr      r3, [r4, #4]
00467918: str      r0, [sp, #0x5c]
0046791a: ldrh     r2, [r4, #0x16]
0046791c: mov      r0, r3
0046791e: ldr      r3, [r3]
00467920: movw     r1, #0xd0ac
00467924: movt     r1, #0x57 ; =0057d0ac 'iFocusLensSettlingTimeMs'
00467928: ldr      r3, [r3, #0x18]
0046792a: blx      r3
0046792c: ldr      r3, [r4, #4]
0046792e: str      r0, [sp, #0x54]
00467930: ldrh     r2, [r4, #0x18]
00467932: mov      r0, r3
00467934: ldr      r3, [r3]
00467936: movw     r1, #0xd0c8
0046793a: movt     r1, #0x57 ; =0057d0c8 'iFocusProcessingTimeMs'
0046793e: ldr      r3, [r3, #0x18]
00467940: blx      r3
00467942: ldr      r3, [r4, #4]
00467944: str      r0, [sp, #0x4c]
00467946: ldrh     r2, [r4, #0x1a]
00467948: mov      r0, r3
0046794a: ldr      r3, [r3]
0046794c: movw     r1, #0xd0e0
00467950: movt     r1, #0x57 ; =0057d0e0 'iFocusStepLengthAdjustmentPml'
00467954: ldr      r3, [r3, #0x18]
00467956: blx      r3
00467958: ldr      r3, [r4, #4]
0046795a: str      r0, [sp, #0x44]
0046795c: ldrh     r2, [r4, #0x1c]
0046795e: mov      r0, r3
00467960: ldr      r3, [r3]
00467962: movw     r1, #0xd100
00467966: movt     r1, #0x57 ; =0057d100 'iSafeLuxLevelStill'
0046796a: ldr      r3, [r3, #0x18]
0046796c: blx      r3
0046796e: ldr      r3, [r4, #4]
00467970: str      r0, [sp, #0x3c]
00467972: mov      r0, r3
00467974: ldr      r3, [r3]
00467976: ldrh     r2, [r4, #0x1e]
00467978: movw     r1, #0xd114
0046797c: movt     r1, #0x57 ; =0057d114 'iUnsafeLuxLevelStill'
00467980: ldr      r3, [r3, #0x18]
00467982: blx      r3
00467984: ldr      r3, [r4, #4]
00467986: str      r0, [sp, #0x34]
00467988: ldrh     r2, [r4, #0x20]
0046798a: mov      r0, r3
0046798c: ldr      r3, [r3]
0046798e: movw     r1, #0xd12c
00467992: movt     r1, #0x57 ; =0057d12c 'iLuxLevelHysteresisStill'
00467996: ldr      r3, [r3, #0x18]
00467998: blx      r3
0046799a: ldr      r3, [r4, #4]
0046799c: str      r0, [sp, #0x2c]
0046799e: ldrh     r2, [r4, #0x22]
004679a0: mov      r0, r3
004679a2: ldr      r3, [r3]
004679a4: movw     r1, #0xd148
004679a8: movt     r1, #0x57 ; =0057d148 'iSafeLuxLevelVideo'
004679ac: ldr      r3, [r3, #0x18]
004679ae: blx      r3
004679b0: ldr      r3, [r4, #4]
004679b2: str      r0, [sp, #0x24]
004679b4: ldrh     r2, [r4, #0x24]
004679b6: mov      r0, r3
004679b8: ldr      r3, [r3]
004679ba: movw     r1, #0xd15c
004679be: movt     r1, #0x57 ; =0057d15c 'iUnsafeLuxLevelVideo'
004679c2: ldr      r3, [r3, #0x18]
004679c4: blx      r3
004679c6: ldr      r3, [r4, #4]
004679c8: str      r0, [sp, #0x1c]
004679ca: ldrh     r2, [r4, #0x26]
004679cc: mov      r0, r3
004679ce: ldr      r3, [r3]
004679d0: movw     r1, #0xd174
004679d4: movt     r1, #0x57 ; =0057d174 'iLuxLevelHysteresisVideo'
004679d8: ldr      r3, [r3, #0x18]
004679da: blx      r3
004679dc: ldr      r3, [r4, #4]
004679de: str      r0, [sp, #0x14]
004679e0: ldrh     r2, [r4, #0x28]
004679e2: mov      r0, r3
004679e4: ldr      r3, [r3]
004679e6: movw     r1, #0xd190
004679ea: movt     r1, #0x57 ; =0057d190 'iFOVBrightnessBiasPml'
004679ee: ldr      r3, [r3, #0x18]
004679f0: blx      r3
004679f2: ldr      r3, [r4, #4]
004679f4: str      r0, [sp, #0xc]
004679f6: ldrb.w   r2, [r4, #0x2a]
004679fa: mov      r0, r3
004679fc: ldr      r3, [r3]
004679fe: movw     r1, #0xd1a8
00467a02: movt     r1, #0x57 ; =0057d1a8 'iAllowSearchOverFarLimit'
00467a06: ldr      r3, [r3, #0x14]
00467a08: blx      r3
00467a0a: ldr      r3, [r4, #4]
00467a0c: str      r0, [sp, #4]
00467a0e: ldr      r2, [r4, #0x2c]
00467a10: mov      r0, r3
00467a12: ldr      r3, [r3]
00467a14: movw     r1, #0xd1c4
00467a18: movt     r1, #0x57 ; =0057d1c4 'iActuatorMaxPos'
00467a1c: ldr      r3, [r3, #0x1c]
00467a1e: blx      r3
00467a20: ldr      r3, [r4, #4]
00467a22: str      r0, [sp]
00467a24: ldrb.w   r2, [r4, #0x30]
00467a28: mov      r0, r3
00467a2a: ldr      r3, [r3]
00467a2c: movw     r1, #0xd1d4
00467a30: movt     r1, #0x57 ; =0057d1d4 'iPdafSensorType'
00467a34: ldr      r3, [r3, #0x14]
00467a36: blx      r3
00467a38: ldr      r3, [r4, #4]
00467a3a: str      r0, [sp, #0x40]
00467a3c: ldrh     r2, [r4, #0x32]
00467a3e: mov      r0, r3
00467a40: ldr      r3, [r3]
00467a42: movw     r1, #0xd1e4
00467a46: movt     r1, #0x57 ; =0057d1e4 'iFocusStepLengthAdjustmentPmlStill'
00467a4a: ldr      r3, [r3, #0x18]
00467a4c: blx      r3
00467a4e: ldr      r3, [r4, #4]
00467a50: ldrh     r2, [r4, #0x34]
00467a52: str      r0, [sp, #0x60]
00467a54: mov      r0, r3
00467a56: ldr      r3, [r3]
00467a58: movw     r1, #0xd208
00467a5c: movt     r1, #0x57 ; =0057d208 'iFocusStepLengthAdjustmentPmlVideo'
00467a60: ldr      r3, [r3, #0x18]
00467a62: blx      r3
00467a64: ldr      r3, [r4, #4]
00467a66: str      r0, [sp, #0x38]
00467a68: ldrh     r2, [r4, #0x36]
00467a6a: mov      r0, r3
00467a6c: ldr      r3, [r3]
00467a6e: movw     r1, #0xd22c
00467a72: movt     r1, #0x57 ; =0057d22c 'iFocusStepLengthAdjustmentPmlStillMin'
00467a76: ldr      r3, [r3, #0x18]
00467a78: blx      r3
00467a7a: ldr      r3, [r4, #4]
00467a7c: str      r0, [sp, #0x70]
00467a7e: ldrh     r2, [r4, #0x38]
00467a80: mov      r0, r3
00467a82: ldr      r3, [r3]
00467a84: movw     r1, #0xd254
00467a88: movt     r1, #0x57 ; =0057d254 'iFocusStepLengthAdjustmentPmlStillMax'
00467a8c: ldr      r3, [r3, #0x18]
00467a8e: blx      r3
00467a90: ldr      r3, [r4, #4]
00467a92: str      r0, [sp, #0x30]
00467a94: ldrh     r2, [r4, #0x3a]
00467a96: mov      r0, r3
00467a98: ldr      r3, [r3]
00467a9a: movw     r1, #0xd27c
00467a9e: movt     r1, #0x57 ; =0057d27c 'iFocusStepLengthAdjustmentPmlVideoMin'
00467aa2: ldr      r3, [r3, #0x18]
00467aa4: blx      r3
00467aa6: ldr      r3, [r4, #4]
00467aa8: str      r0, [sp, #0x58]
00467aaa: ldrh     r2, [r4, #0x3c]
00467aac: mov      r0, r3
00467aae: ldr      r3, [r3]
00467ab0: movw     r1, #0xd2a4
00467ab4: movt     r1, #0x57 ; =0057d2a4 'iFocusStepLengthAdjustmentPmlVideoMax'
00467ab8: ldr      r3, [r3, #0x18]
00467aba: blx      r3
