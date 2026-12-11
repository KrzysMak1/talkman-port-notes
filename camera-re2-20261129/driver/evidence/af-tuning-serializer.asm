004680d0: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004680d4: add.w    fp, sp, #0x1c
004680d8: sub      sp, #0x2c
004680da: mov      r4, r0
004680dc: ldr      r3, [r4, #4]
004680de: str      r4, [sp]
004680e0: cbnz     r3, #0x4680f4
004680e2: bl       #0x4a3050
004680e6: str      r0, [r4, #4]
004680e8: cbnz     r0, #0x4680f4
004680ea: mvn      r0, #0x102
004680ee: add      sp, #0x2c
004680f0: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004680f4: ldr      r3, [r4, #4]
004680f6: ldrb     r2, [r4, #0x10]
004680f8: movw     r1, #0xa804
004680fc: movt     r1, #0x57 ; =0057a804 'iVersion'
00468100: mov      r0, r3
00468102: ldr      r3, [r3]
00468104: ldr      r3, [r3, #0x14]
00468106: blx      r3
00468108: ldr      r3, [r4, #4]
0046810a: str      r0, [sp, #0x28]
0046810c: ldrb     r2, [r4, #0x11]
0046810e: mov      r0, r3
00468110: ldr      r3, [r3]
00468112: movw     r1, #0xd4e4
00468116: movt     r1, #0x57 ; =0057d4e4 'iHyperFocalDistance'
0046811a: ldr      r3, [r3, #0x14]
0046811c: blx      r3
0046811e: ldr      r3, [r4, #4]
00468120: str      r0, [sp, #0x24]
00468122: ldrb     r2, [r4, #0x12]
00468124: mov      r0, r3
00468126: ldr      r3, [r3]
00468128: movw     r1, #0xd02c
0046812c: movt     r1, #0x57 ; =0057d02c 'iLensActuatorType'
00468130: ldr      r3, [r3, #0x14]
00468132: blx      r3
00468134: ldr      r3, [r4, #4]
00468136: str      r0, [sp, #0x20]
00468138: ldrb     r2, [r4, #0x13]
0046813a: mov      r0, r3
0046813c: ldr      r3, [r3]
0046813e: movw     r1, #0xd4f8
00468142: movt     r1, #0x57 ; =0057d4f8 'iMaxPostureDeviation'
00468146: ldr      r3, [r3, #0x14]
00468148: blx      r3
0046814a: ldr      r3, [r4, #4]
0046814c: str      r0, [sp, #0x1c]
0046814e: ldrsb.w  r2, [r4, #0x14]
00468152: mov      r0, r3
00468154: ldr      r3, [r3]
00468156: movw     r1, #0xd510
0046815a: movt     r1, #0x57 ; =0057d510 'iMaxStartCurrentDeviation'
0046815e: ldr      r3, [r3, #4]
00468160: blx      r3
00468162: ldr      r3, [r4, #4]
00468164: str      r0, [sp, #0x18]
00468166: ldrb     r2, [r4, #0x15]
00468168: mov      r0, r3
0046816a: ldr      r3, [r3]
0046816c: movw     r1, #0xd52c
00468170: movt     r1, #0x57 ; =0057d52c 'iMaxLensActuatorDeviation'
00468174: ldr      r3, [r3, #0x14]
00468176: blx      r3
00468178: ldr      r3, [r4, #4]
0046817a: str      r0, [sp, #0x14]
0046817c: ldr      r2, [r4, #0x18]
0046817e: mov      r0, r3
00468180: ldr      r3, [r3]
00468182: movw     r1, #0xd548
00468186: movt     r1, #0x57 ; =0057d548 'iOISMinActivationDistanceFromSOCD'
0046818a: ldr      r3, [r3, #0x1c]
0046818c: blx      r3
0046818e: ldr      r3, [r4, #4]
00468190: str      r0, [sp, #0x10]
00468192: ldrb     r2, [r4, #0x1c]
00468194: mov      r0, r3
00468196: ldr      r3, [r3]
00468198: movw     r1, #0xd054
0046819c: movt     r1, #0x57 ; =0057d054 'iPostureCompensationPercentage'
004681a0: ldr      r3, [r3, #0x14]
004681a2: blx      r3
004681a4: ldr      r3, [r4, #4]
004681a6: str      r0, [sp, #0xc]
004681a8: ldrb     r2, [r4, #0x1d]
004681aa: mov      r0, r3
004681ac: ldr      r3, [r3]
004681ae: movw     r1, #0xd56c
004681b2: movt     r1, #0x57 ; =0057d56c 'iFocusWindowDefaultWidthPct'
004681b6: ldr      r3, [r3, #0x14]
004681b8: blx      r3
004681ba: ldr      r3, [r4, #4]
004681bc: str      r0, [sp, #8]
004681be: ldrb     r2, [r4, #0x1e]
004681c0: mov      r0, r3
004681c2: ldr      r3, [r3]
004681c4: movw     r1, #0xd588
004681c8: movt     r1, #0x57 ; =0057d588 'iFocusWindowDefaultHeightPct'
004681cc: ldr      r3, [r3, #0x14]
004681ce: blx      r3
004681d0: ldr      r3, [r4, #4]
004681d2: str      r0, [sp, #4]
004681d4: mov      r0, r3
004681d6: ldr      r3, [r3]
004681d8: ldrb     r2, [r4, #0x1f]
004681da: movw     r1, #0xd5a8
004681de: movt     r1, #0x57 ; =0057d5a8 'iFocusWindowMinWidthPct'
004681e2: ldr      r3, [r3, #0x14]
004681e4: blx      r3
004681e6: ldr      r3, [r4, #4]
004681e8: mov      sl, r0
004681ea: ldrb.w   r2, [r4, #0x20]
004681ee: mov      r0, r3
004681f0: ldr      r3, [r3]
004681f2: movw     r1, #0xd5c0
004681f6: movt     r1, #0x57 ; =0057d5c0 'iFocusWindowMinHeightPct'
004681fa: ldr      r3, [r3, #0x14]
004681fc: blx      r3
004681fe: ldr      r3, [r4, #4]
00468200: mov      sb, r0
00468202: ldrh     r2, [r4, #0x22]
00468204: mov      r0, r3
00468206: ldr      r3, [r3]
00468208: movw     r1, #0xd5dc
0046820c: movt     r1, #0x57 ; =0057d5dc 'iFocusCoarseStepLengthFarEndPml'
00468210: ldr      r3, [r3, #0x18]
00468212: blx      r3
00468214: ldr      r3, [r4, #4]
00468216: mov      r8, r0
00468218: ldrh     r2, [r4, #0x24]
0046821a: mov      r0, r3
0046821c: ldr      r3, [r3]
0046821e: movw     r1, #0xd5fc
00468222: movt     r1, #0x57 ; =0057d5fc 'iFocusCoarseStepLengthNearEndPml'
00468226: ldr      r3, [r3, #0x18]
00468228: blx      r3
0046822a: ldr      r3, [r4, #4]
0046822c: mov      r7, r0
0046822e: ldrb.w   r2, [r4, #0x26]
00468232: mov      r0, r3
00468234: ldr      r3, [r3]
00468236: movw     r1, #0xd074
0046823a: movt     r1, #0x57 ; =0057d074 'iFocusRangeLimitFarEndPct'
0046823e: ldr      r3, [r3, #0x14]
00468240: blx      r3
00468242: ldr      r3, [r4, #4]
00468244: mov      r6, r0
00468246: ldrb.w   r2, [r4, #0x27]
0046824a: mov      r0, r3
0046824c: ldr      r3, [r3]
0046824e: movw     r1, #0xd090
00468252: movt     r1, #0x57 ; =0057d090 'iFocusRangeLimitNearEndPct'
00468256: ldr      r3, [r3, #0x14]
00468258: blx      r3
0046825a: ldr      r3, [r4, #4]
0046825c: mov      r5, r0
0046825e: ldrh     r2, [r4, #0x28]
00468260: mov      r0, r3
00468262: ldr      r3, [r3]
00468264: movw     r1, #0xd0ac
00468268: movt     r1, #0x57 ; =0057d0ac 'iFocusLensSettlingTimeMs'
0046826c: ldr      r3, [r3, #0x18]
0046826e: blx      r3
00468270: ldr      r2, [sp]
00468272: mov      r4, r0
00468274: movw     r1, #0xd0c8
00468278: movt     r1, #0x57 ; =0057d0c8 'iFocusProcessingTimeMs'
0046827c: ldr      r3, [r2, #4]
0046827e: ldrh     r2, [r2, #0x2a]
00468280: mov      r0, r3
00468282: ldr      r3, [r3]
00468284: ldr      r3, [r3, #0x18]
00468286: blx      r3
00468288: orr.w    r3, r0, r4
0046828c: orrs     r3, r5
0046828e: orrs     r3, r6
00468290: orrs     r3, r7
00468292: orr.w    r3, r3, r8
00468296: ldr      r2, [sp, #4]
00468298: orr.w    r3, r3, sb
0046829c: orr.w    r3, r3, sl
004682a0: orrs     r3, r2
004682a2: ldr      r2, [sp, #8]
004682a4: orrs     r3, r2
004682a6: ldr      r2, [sp, #0xc]
004682a8: orrs     r3, r2
004682aa: ldr      r2, [sp, #0x10]
004682ac: orrs     r3, r2
004682ae: ldr      r2, [sp, #0x14]
004682b0: orrs     r3, r2
004682b2: ldr      r2, [sp, #0x18]
004682b4: orrs     r3, r2
004682b6: ldr      r2, [sp, #0x1c]
004682b8: orrs     r3, r2
004682ba: ldr      r2, [sp, #0x20]
004682bc: orrs     r3, r2
004682be: ldr      r2, [sp, #0x24]
004682c0: orrs     r3, r2
004682c2: ldr      r2, [sp, #0x28]
004682c4: orr.w    r0, r3, r2
004682c8: add      sp, #0x2c
004682ca: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004682ce: movs     r0, r0
