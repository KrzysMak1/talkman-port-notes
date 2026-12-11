00517814: ldr      r3, [r3]
00517816: blx      r3
00517818: ldrb.w   r3, [r5, #0xb8]
0051781c: movs     r4, #0
0051781e: cbnz     r3, #0x51783e
00517820: ldr.w    r3, [r5, #0xb4]
00517824: movw     r7, #0x1130
00517828: ldr      r6, [r3, #0x20]
0051782a: adds     r0, r6, r7
0051782c: bl       #0x507fdc
00517830: mov      r4, r0
00517832: cbnz     r4, #0x517840
00517834: ldr      r3, [r6, r7]
00517836: adds     r0, r6, r7
00517838: ldr      r3, [r3]
0051783a: blx      r3
0051783c: mov      r4, r0
0051783e: cbz      r4, #0x517846
00517840: ldr      r1, [pc, #0xd4] ; =00589584 'COfflineConfigurer::ConfigureASF failed = %d'
00517842: ldr      r0, [pc, #0xd0] ; =005ee28c .rdata:005ee28c
00517844: b        #0x5178e0
00517846: ldrb.w   r3, [r5, #0xb8]
0051784a: cmp      r3, #0
0051784c: bne      #0x5178e6
0051784e: ldr.w    r3, [r5, #0xb4]
00517852: ldr      r1, [r5, #4]
00517854: movw     r7, #0x5690
00517858: ldr      r6, [r3, #0x20]
0051785a: adds     r0, r6, r7
0051785c: bl       #0x502e0c
00517860: mov      r4, r0
00517862: cbnz     r4, #0x5178d6
00517864: ldr      r3, [r6, r7]
00517866: adds     r0, r6, r7
00517868: ldr      r3, [r3]
0051786a: blx      r3
0051786c: ldr.w    r3, [r5, #0xb4]
00517870: movw     r7, #0x57e0
00517874: ldr      r6, [r3, #0x20]
00517876: adds     r0, r6, r7
00517878: bl       #0x5249f4
0051787c: mov      r4, r0
0051787e: cbnz     r4, #0x5178d0
00517880: ldr      r3, [r6, r7]
00517882: adds     r0, r6, r7
00517884: ldr      r3, [r3]
00517886: blx      r3
00517888: ldr.w    r3, [r5, #0xb4]
0051788c: movw     r7, #0x4cec
00517890: ldr      r6, [r3, #0x20]
00517892: adds     r0, r6, r7
00517894: bl       #0x5061e8
00517898: mov      r4, r0
0051789a: cbnz     r4, #0x5178ca
0051789c: ldr      r3, [r6, r7]
0051789e: adds     r0, r6, r7
005178a0: ldr      r3, [r3]
005178a2: blx      r3
005178a4: ldr.w    r3, [r5, #0xb4]
005178a8: movw     r6, #0x5624
005178ac: ldr      r5, [r3, #0x20]
005178ae: adds     r0, r5, r6
005178b0: bl       #0x521060
005178b4: mov      r4, r0
005178b6: cbnz     r4, #0x5178c4
005178b8: ldr      r3, [r5, r6]
005178ba: adds     r0, r5, r6
005178bc: ldr      r3, [r3]
005178be: blx      r3
005178c0: mov      r4, r0
005178c2: b        #0x5178e6
005178c4: ldr      r1, [pc, #0x48] ; =005895e8 'COfflineConfigurer::ConfigureCPPFlipRotate failed = %d'
005178c6: ldr      r0, [pc, #0x44] ; =005ee29c .rdata:005ee29c
005178c8: b        #0x5178e0
005178ca: ldr      r1, [pc, #0x3c] ; =005895b4 'COfflineConfigurer::ConfigureCPPDenoise failed = %d'
005178cc: ldr      r0, [pc, #0x34] ; =005ee2ec .rdata:005ee2ec
005178ce: b        #0x5178e0
005178d0: ldr      r1, [pc, #0x2c] ; =00589514 'COfflineConfigurer::ConfigureCPPOutputFormat failed = %d'
005178d2: ldr      r0, [pc, #0x28] ; =005ee42c .rdata:005ee42c
