00515434: adds     r0, r3, r6
00515436: ldr      r3, [r3, r6]
00515438: ldr      r3, [r3, #8]
0051543a: blx      r3
0051543c: cbz      r0, #0x515458
0051543e: ldr.w    r3, [r5, #0xb4]
00515442: ldr      r7, [r3, #0x20]
00515444: adds     r0, r7, r6
00515446: bl       #0x507fdc
0051544a: mov      r4, r0
0051544c: cbnz     r4, #0x51545a
0051544e: ldr      r3, [r7, r6]
00515450: adds     r0, r7, r6
00515452: ldr      r3, [r3]
00515454: blx      r3
00515456: mov      r4, r0
00515458: cbz      r4, #0x515466
0051545a: cmp      r4, #0x1a
0051545c: beq.w    #0x515746
00515460: ldr      r1, [pc, #0x38c] ; =00587eac 'CUpdateConfigurer::ConfigureASF failed = %d'
00515462: ldr      r0, [pc, #0x388] ; =005eddf4 .rdata:005eddf4
00515464: b        #0x515696
00515466: ldr.w    r3, [r5, #0xb4]
0051546a: movw     r6, #0x4c6c
0051546e: cmp.w    sl, #0
00515472: ldr      r3, [r3, #0x20]
00515474: bne      #0x515480
00515476: adds     r0, r3, r6
00515478: ldr      r3, [r3, r6]
0051547a: ldr      r3, [r3, #8]
0051547c: blx      r3
0051547e: cbz      r0, #0x5154b0
00515480: ldr.w    r3, [r5, #0xb4]
00515484: ldr      r1, [r5, #4]
00515486: add      r0, sp, #0x10
00515488: ldr      r3, [r3, #0x20]
0051548a: add      r3, r6
0051548c: str      r3, [sp, #0x14]
0051548e: ldr      r3, [pc, #0x358] ; =005eda98 .rdata:005eda98
00515490: str      r3, [sp, #0x10]
00515492: bl       #0x523f3c
00515496: mov      r4, r0
00515498: cbnz     r4, #0x5154a4
0051549a: add      r0, sp, #0x10
0051549c: bl       #0x5243fc
005154a0: mov      r4, r0
005154a2: cbz      r4, #0x5154b0
005154a4: cmp      r4, #0x1a
005154a6: beq.w    #0x515746
005154aa: ldr      r1, [pc, #0x338] ; =00587fa8 'CUpdateConfigurer::ConfigureChromaSuppression failed = %d'
005154ac: ldr      r0, [pc, #0x330] ; =005edb3c .rdata:005edb3c
005154ae: b        #0x515696
005154b0: ldr.w    r3, [r5, #0xb4]
005154b4: movw     r6, #0xbcb4
005154b8: cmp.w    sl, #0
005154bc: ldr      r3, [r3, #0x20]
005154be: bne      #0x5154ca
005154c0: adds     r0, r3, r6
005154c2: ldr      r3, [r3, r6]
005154c4: ldr      r3, [r3, #8]
005154c6: blx      r3
005154c8: cbz      r0, #0x5154fc
005154ca: ldr.w    r3, [r5, #0xb4]
005154ce: ldr      r1, [r5, #4]
005154d0: ldr      r3, [r3, #0x20]
005154d2: add      r6, r3
005154d4: ldr      r3, [r6]
005154d6: mov      r0, r6
005154d8: ldr      r3, [r3, #0x10]
005154da: blx      r3
005154dc: mov      r4, r0
005154de: cbnz     r4, #0x5154f0
005154e0: ldr      r3, [pc, #0x2f8] ; =005edc28 'a R'
005154e2: add      r0, sp, #0x10
005154e4: strd     r3, r6, [sp, #0x10]
005154e8: bl       #0x522060
005154ec: mov      r4, r0
005154ee: cbz      r4, #0x5154fc
005154f0: cmp      r4, #0x1a
