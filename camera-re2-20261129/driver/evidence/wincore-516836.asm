00516836: adds     r0, r6, r7
00516838: ldr      r3, [r3]
0051683a: blx      r3
0051683c: ldrb.w   r3, [r5, #0xc0]
00516840: cbz      r3, #0x516868
00516842: ldr.w    r3, [r5, #0xb4]
00516846: movw     r7, #0x1130
0051684a: ldr      r6, [r3, #0x20]
0051684c: adds     r0, r6, r7
0051684e: bl       #0x507fdc
00516852: mov      r4, r0
00516854: cbnz     r4, #0x516862
00516856: ldr      r3, [r6, r7]
00516858: adds     r0, r6, r7
0051685a: ldr      r3, [r3]
0051685c: blx      r3
0051685e: mov      r4, r0
00516860: cbz      r4, #0x516868
00516862: ldr      r1, [pc, #0xd0] ; =00588a00 'CSnapshotConfigurer::ConfigureASF failed = %d'
00516864: ldr      r0, [pc, #0xc8] ; =005edef0 .rdata:005edef0
00516866: b        #0x5168fa
00516868: ldr.w    r3, [r5, #0xb4]
0051686c: ldr      r1, [r5, #4]
0051686e: movw     r7, #0x5690
00516872: ldr      r6, [r3, #0x20]
00516874: adds     r0, r6, r7
00516876: bl       #0x502e0c
0051687a: mov      r4, r0
0051687c: cbnz     r4, #0x5168f0
0051687e: ldr      r3, [r6, r7]
00516880: adds     r0, r6, r7
00516882: ldr      r3, [r3]
00516884: blx      r3
00516886: ldr.w    r3, [r5, #0xb4]
0051688a: movw     r7, #0x57e0
0051688e: ldr      r6, [r3, #0x20]
00516890: adds     r0, r6, r7
00516892: bl       #0x5249f4
00516896: mov      r4, r0
00516898: cbnz     r4, #0x5168ea
0051689a: ldr      r3, [r6, r7]
0051689c: adds     r0, r6, r7
0051689e: ldr      r3, [r3]
005168a0: blx      r3
005168a2: ldr.w    r3, [r5, #0xb4]
005168a6: movw     r7, #0x4cec
005168aa: ldr      r6, [r3, #0x20]
005168ac: adds     r0, r6, r7
005168ae: bl       #0x5061e8
005168b2: mov      r4, r0
005168b4: cbnz     r4, #0x5168e4
005168b6: ldr      r3, [r6, r7]
005168b8: adds     r0, r6, r7
005168ba: ldr      r3, [r3]
005168bc: blx      r3
005168be: ldr.w    r3, [r5, #0xb4]
005168c2: movw     r6, #0x5624
005168c6: ldr      r5, [r3, #0x20]
005168c8: adds     r0, r5, r6
005168ca: bl       #0x521060
005168ce: mov      r4, r0
005168d0: cbnz     r4, #0x5168de
005168d2: ldr      r3, [r5, r6]
005168d4: adds     r0, r5, r6
005168d6: ldr      r3, [r3]
005168d8: blx      r3
005168da: mov      r4, r0
005168dc: b        #0x516900
005168de: ldr      r1, [pc, #0x4c] ; =00588adc 'CSnapshotConfigurer::ConfigureCPPFlipRotate failed = %d'
005168e0: ldr      r0, [pc, #0x44] ; =005ee0e0 .rdata:005ee0e0
005168e2: b        #0x5168fa
005168e4: ldr      r1, [pc, #0x3c] ; =00588b50 'CSnapshotConfigurer::ConfigureCPPDenoise failed = %d'
005168e6: ldr      r0, [pc, #0x38] ; =005ee0d0 .rdata:005ee0d0
005168e8: b        #0x5168fa
005168ea: ldr      r1, [pc, #0x30] ; =00588b14 'CSnapshotConfigurer::ConfigureCPPOutputFormat failed = %d'
005168ec: ldr      r0, [pc, #0x28] ; =005edf8c .rdata:005edf8c
005168ee: b        #0x5168fa
005168f0: ldr      r1, [pc, #0x20] ; =00588a30 'CSnapshotConfigurer::ConfigureCPPInputFormat failed = %d'
005168f2: ldr      r0, [pc, #0x1c] ; =005edf4c .rdata:005edf4c
005168f4: b        #0x5168fa
