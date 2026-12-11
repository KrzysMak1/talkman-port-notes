00652000: adds     r3, #0xf6
00652002: str      r5, [sp, #0xc]
00652004: str      r6, [sp, #8]
00652006: str.w    sb, [sp, #4]
0065200a: bl       #0x543bf4
0065200e: cbz      r6, #0x65201a
00652010: cbz      r5, #0x65201a
00652012: cbnz     r4, #0x652018
00652014: ldr      r3, [sp, #0x2c]
00652016: cbz      r3, #0x65201a
00652018: movs     r7, #1
0065201a: ldr.w    r3, [sl]
0065201e: tst.w    r3, r8
00652022: beq      #0x652064
00652024: cbz      r7, #0x652030
00652026: movw     r3, #0x7450
0065202a: movt     r3, #0x66 ; =00667450 'YES'
0065202e: b        #0x652038
00652030: movw     r3, #0x7454
00652034: movt     r3, #0x66 ; =00667454 PAGE:00667454
00652038: str      r3, [sp, #8]
0065203a: movw     r3, #0x7414
0065203e: movt     r3, #0x66 ; =00667414 '%s: Criteria Satisfy: %s'
00652042: movw     r2, #0x6cd0
00652046: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
0065204a: movs     r1, #3
0065204c: str      r3, [sp]
0065204e: mov.w    r3, #0x3fc
00652052: movs     r0, #2
00652054: str.w    sb, [sp, #4]
00652058: bl       #0x543bf4
0065205c: mov      r0, r7
0065205e: add      sp, #0x34
00652060: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00652064: mov      r0, r7
00652066: add      sp, #0x34
00652068: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0065206c: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00652070: add.w    fp, sp, #0x1c
00652074: sub      sp, #0x14
00652076: movw     r3, #0x1574
0065207a: ldr      r7, [r0, r3]
0065207c: movw     r3, #0x1298
00652080: adds     r2, r0, r3
00652082: ldr      r3, [r0, #0x28]
00652084: movs     r4, #0
00652086: mov      sl, r0
00652088: ldr      r3, [r3]
0065208a: add.w    r3, r0, r3, lsl #2
0065208e: ldr.w    r8, [r3, #0x74]
00652092: ldrh.w   r3, [r2, #0x28e]
00652096: ldrh.w   r1, [r2, r3, lsl #1]
0065209a: ldr      r3, [r0]
0065209c: str      r1, [sp, #0x10]
0065209e: cmp      r3, #1
006520a0: bne      #0x6520ea
006520a2: ldr      r3, [r7, #0xc]
006520a4: ldrb     r3, [r3]
006520a6: cmp      r3, #1
006520a8: bne      #0x6520ea
006520aa: movw     r3, #0x28bc
006520ae: movt     r3, #0x60 ; =006028bc .data:006028bc
006520b2: ldr      r3, [r3]
006520b4: tst.w    r3, #0x800
006520b8: beq      #0x6520e2
006520ba: movw     r3, #0x7430
006520be: movt     r3, #0x66 ; =00667430 'af_single_is_needed_fine_scan'
006520c2: movw     r2, #0x6cd0
006520c6: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
006520ca: movs     r1, #3
006520cc: str      r3, [sp, #4]
006520ce: movw     r3, #0x74a4
006520d2: movt     r3, #0x66 ; =006674a4 '%s: Video CAF no need for Fine Search'
006520d6: movs     r0, #2
006520d8: str      r3, [sp]
006520da: movw     r3, #0x416
006520de: bl       #0x543bf4
006520e2: movs     r0, #0
006520e4: add      sp, #0x14
006520e6: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006520ea: movw     sb, #0x28bc
006520ee: movt     sb, #0x60 ; =006028bc .data:006028bc
006520f2: movw     r6, #0x7430
006520f6: movt     r6, #0x66 ; =00667430 'af_single_is_needed_fine_scan'
006520fa: mov.w    r5, #0x800
006520fe: ldr.w    r2, [sb]
00652102: tst      r2, r5
00652104: beq      #0x652132
00652106: movw     r3, #0x74cc
0065210a: movt     r3, #0x66 ; =006674cc '%s: MaxPos %d, fineSearchTh %d'
0065210e: movw     r2, #0x6cd0
00652112: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652116: str      r1, [sp, #0xc]
00652118: str      r3, [sp]
0065211a: movs     r1, #3
0065211c: movw     r3, #0x41a
00652120: movs     r0, #2
00652122: str.w    r8, [sp, #8]
00652126: str      r6, [sp, #4]
00652128: bl       #0x543bf4
0065212c: ldr.w    r2, [sb]
00652130: ldr      r1, [sp, #0x10]
00652132: ldrb.w   r3, [sl, #0xc]
00652136: cmp      r3, #1
00652138: bne      #0x65216e
0065213a: ldr      r3, [r7, #0x10]
0065213c: ldr      r3, [r3]
0065213e: cmp      r3, #2
00652140: beq      #0x65216e
00652142: tst      r2, r5
00652144: beq      #0x652166
00652146: movw     r3, #0x7458
0065214a: movt     r3, #0x66 ; =00667458 '%s: First time search enable fine_search'
0065214e: movw     r2, #0x6cd0
00652152: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652156: movs     r1, #3
00652158: str      r3, [sp]
0065215a: movw     r3, #0x41d
0065215e: movs     r0, #2
00652160: str      r6, [sp, #4]
00652162: bl       #0x543bf4
00652166: movs     r0, #1
00652168: add      sp, #0x14
0065216a: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0065216e: cmp      r8, r1
00652170: blt      #0x6521a4
00652172: tst      r2, r5
00652174: beq      #0x6521d0
00652176: movw     r3, #0x7484
0065217a: movt     r3, #0x66 ; =00667484 '%s:Far object rough peak at %d'
0065217e: movw     r2, #0x6cd0
00652182: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652186: movs     r1, #3
00652188: str      r3, [sp]
0065218a: movw     r3, #0x422
0065218e: movs     r0, #2
00652190: str.w    r8, [sp, #8]
00652194: str      r6, [sp, #4]
00652196: bl       #0x543bf4
0065219a: movs     r4, #1
0065219c: mov      r0, r4
0065219e: add      sp, #0x14
006521a0: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006521a4: ldr      r3, [r7, #0x10]
006521a6: ldr      r3, [r3]
006521a8: cmp      r3, #1
006521aa: bne      #0x6521d2
006521ac: tst      r2, r5
006521ae: beq      #0x6521d0
006521b0: movw     r3, #0x752c
006521b4: movt     r3, #0x66 ; =0066752c '%s:Face detected, enable Fine search'
006521b8: movw     r2, #0x6cd0
006521bc: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
006521c0: movs     r1, #3
006521c2: str      r3, [sp]
006521c4: movw     r3, #0x425
006521c8: movs     r0, #2
006521ca: str      r6, [sp, #4]
006521cc: bl       #0x543bf4
006521d0: movs     r4, #1
006521d2: mov      r0, r4
006521d4: add      sp, #0x14
006521d6: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006521da: movs     r0, r0
006521dc: push.w   {r4, r5, r6, fp, lr}
006521e0: add.w    fp, sp, #0xc
006521e4: sub      sp, #0x14
006521e6: mov      r5, r0
006521e8: movw     r3, #0x12b0
006521ec: ldrh     r3, [r5, r3]
006521ee: mov      r6, r1
006521f0: mov      r1, r5
006521f2: cmp      r3, #0
006521f4: ldrb     r3, [r5, #0x14]
006521f6: it       eq
006521f8: moveq    r2, #1
006521fa: it       ne
006521fc: movne    r2, #2
006521fe: mov      r0, r6
00652200: bl       #0x651bbc
00652204: ldrb     r1, [r5, #0x14]
00652206: ldr      r3, [r5, #0x64]
00652208: mvn      r2, #0
0065220c: cmp      r1, #1
0065220e: it       eq
00652210: moveq    r2, #1
00652212: mla      r4, r3, r2, r6
00652216: cmp      r1, #1
00652218: bne      #0x652222
0065221a: ldr      r3, [r5, #0x48]
0065221c: cmp      r4, r3
0065221e: ble      #0x65222a
00652220: b        #0x652228
00652222: ldr      r3, [r5, #0x4c]
00652224: cmp      r4, r3
00652226: bge      #0x65222a
00652228: mov      r4, r3
0065222a: movw     r3, #0x28bc
0065222e: movt     r3, #0x60 ; =006028bc .data:006028bc
00652232: str      r4, [r5, #0x44]
00652234: ldr      r3, [r3]
00652236: tst.w    r3, #0x800
0065223a: beq      #0x652270
0065223c: movw     r3, #0x7554
00652240: movt     r3, #0x66 ; =00667554 'af_single_set_start_pos_reverse'
00652244: movw     r2, #0x6cd0
00652248: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
0065224c: movs     r1, #3
0065224e: str      r3, [sp, #4]
00652250: movw     r3, #0x74ec
00652254: movt     r3, #0x66 ; =006674ec '%s: Target %d Starting at %d'
00652258: movs     r0, #2
0065225a: str      r4, [sp, #0xc]
0065225c: str      r3, [sp]
0065225e: movw     r3, #0x45d
00652262: str      r6, [sp, #8]
00652264: bl       #0x543bf4
00652268: mov      r0, r4
0065226a: add      sp, #0x14
0065226c: pop.w    {r4, r5, r6, fp, pc}
00652270: mov      r0, r4
00652272: add      sp, #0x14
00652274: pop.w    {r4, r5, r6, fp, pc}
00652278: push.w   {r4, r5, fp, lr}
0065227c: add.w    fp, sp, #8
00652280: mov      r4, r0
00652282: movw     r3, #0x1298
00652286: adds     r5, r4, r3
00652288: bl       #0x6521dc
0065228c: ldrb     r3, [r4, #0x1b]
0065228e: str      r0, [r4, #0x40]
00652290: adds     r3, r3, #1
00652292: strb     r3, [r4, #0x1b]
00652294: movs     r3, #2
00652296: strb     r3, [r4, #0x19]
00652298: ldrb     r3, [r4, #0x14]
0065229a: cmp      r3, #1
0065229c: it       eq
0065229e: moveq    r3, #0
006522a0: it       ne
006522a2: movne    r3, #1
006522a4: strb     r3, [r4, #0x14]
006522a6: movs     r3, #0
006522a8: strb     r3, [r4, #0x16]
006522aa: ldrh     r3, [r5, #0x18]
006522ac: cbnz     r3, #0x6522bc
006522ae: movs     r3, #1
006522b0: strb     r3, [r4, #0xd]
006522b2: mov      r0, r4
006522b4: pop.w    {r4, r5, fp, lr}
006522b8: b.w      #0x652d18
006522bc: movs     r3, #0
006522be: strb     r3, [r4, #0xd]
006522c0: mov      r0, r4
006522c2: pop.w    {r4, r5, fp, lr}
006522c6: b.w      #0x652d18
006522ca: movs     r0, r0
006522cc: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
006522d0: add.w    fp, sp, #0x1c
006522d4: vpush    {d8}
006522d8: sub      sp, #0x3c
006522da: mov      r4, r0
006522dc: ldr      r3, [r4, #0x28]
006522de: movw     sl, #0x750c
006522e2: movt     sl, #0x66 ; =0066750c 'af_single_set_start_pos_fine'
006522e6: mov.w    r8, #0x800
006522ea: ldr      r2, [r3]
006522ec: ldr      r3, [r4, #0x20]
006522ee: add.w    r1, r0, r2, lsl #2
006522f2: add.w    r3, r3, r2, lsl #2
006522f6: ldrd     r0, r6, [r3, #0x34]
006522fa: ldr.w    lr, [r3, #0x3c]
006522fe: ldrd     r3, sb, [r1, #0x70]
00652302: strd     r0, lr, [sp, #0x30]
00652306: vmov     s0, r6
0065230a: sub.w    r2, r3, sb
0065230e: eor.w    r3, r2, r2, asr #31
00652312: vcvt.f32.u32 s1, s0
00652316: vmov     s0, r0
0065231a: sub.w    r5, r3, r2, asr #31
0065231e: ldr      r3, [r1, #0x78]
00652320: vcvt.f32.u32 s0, s0
00652324: sub.w    r2, r3, sb
00652328: eor.w    r3, r2, r2, asr #31
0065232c: vdiv.f32 s16, s0, s1
00652330: vmov     s0, lr
00652334: sub.w    r7, r3, r2, asr #31
00652338: movw     r3, #0x28bc
0065233c: movt     r3, #0x60 ; =006028bc .data:006028bc
00652340: vcvt.f32.u32 s0, s0
00652344: ldr      r1, [r3]
00652346: vdiv.f32 s17, s0, s1
0065234a: tst.w    r1, r8
0065234e: beq      #0x65239a
00652350: vcvt.f64.f32 d0, s17
00652354: movs     r1, #3
00652356: vmov     r3, r2, d0
0065235a: vcvt.f64.f32 d0, s16
0065235e: movs     r0, #2
