0065282c: push.w   {r4, r5, r6, r7, r8, sb, fp, lr}
00652830: add.w    fp, sp, #0x18
00652834: sub      sp, #0x18
00652836: mov      r5, r0
00652838: movw     r2, #0x1574
0065283c: ldr      r2, [r5, r2]
0065283e: ldr      r3, [r5, #0x30]
00652840: ldr.w    r8, [r0, #0x20]
00652844: ldr      r2, [r2, #4]
00652846: add.w    r3, r0, r3, lsl #2
0065284a: ldr.w    sb, [r3, #0x74]
0065284e: ldr      r0, [r2]
00652850: ldrb     r3, [r5, #0x14]
00652852: movs     r2, #1
00652854: mov      r1, r5
00652856: bl       #0x651bbc
0065285a: ldrb.w   r3, [r8, #4]
0065285e: movw     r6, #0x28bc
00652862: movt     r6, #0x60 ; =006028bc .data:006028bc
00652866: movw     r7, #0x76cc
0065286a: movt     r7, #0x66 ; =006676cc 'af_single_is_scan_end_fine'
0065286e: cmp      r3, #1
00652870: movw     r3, #0x11bc
00652874: ldr      r3, [r5, r3]
00652876: it       hs
00652878: movhs    r4, #1
0065287a: it       lo
0065287c: movlo    r4, #0
0065287e: cmp      r3, #3
00652880: bne      #0x6528be
00652882: movw     r3, #0x1534
00652886: ldr      r3, [r5, r3]
00652888: cmp      r3, #2
0065288a: bne      #0x6528be
0065288c: ldrb.w   r3, [r5, #0xd08]
00652890: cmp      r3, #1
00652892: ldr      r3, [r6]
00652894: it       hs
00652896: movhs    r4, #1
00652898: tst.w    r3, #0x800
0065289c: beq      #0x6528be
0065289e: movw     r3, #0x76e8
006528a2: movt     r3, #0x66 ; =006676e8 '%s: SW stats showed a peak_down, stopping fine_search'
006528a6: movw     r2, #0x6cd0
006528aa: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
006528ae: movs     r1, #3
006528b0: str      r3, [sp]
006528b2: movw     r3, #0x559
006528b6: movs     r0, #2
006528b8: str      r7, [sp, #4]
006528ba: bl       #0x543bf4
006528be: ldr      r3, [r6]
006528c0: tst.w    r3, #0x800
006528c4: beq      #0x652900
006528c6: ldrb.w   r3, [r5, #0xd08]
006528ca: movw     r2, #0x6cd0
006528ce: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
006528d2: movs     r1, #3
006528d4: str      r3, [sp, #0x10]
006528d6: ldrb.w   r3, [r8, #4]
006528da: movs     r0, #2
006528dc: str.w    sb, [sp, #0x14]
006528e0: str      r3, [sp, #0xc]
006528e2: movw     r3, #0x768c
006528e6: movt     r3, #0x66 ; =0066768c '%s:Rtn %d, peakdown %d, SW peakdown %d stats_pos %d'
006528ea: str      r4, [sp, #8]
006528ec: str      r7, [sp, #4]
006528ee: str      r3, [sp]
006528f0: movw     r3, #0x55e
006528f4: bl       #0x543bf4
006528f8: mov      r0, r4
006528fa: add      sp, #0x18
006528fc: pop.w    {r4, r5, r6, r7, r8, sb, fp, pc}
00652900: mov      r0, r4
00652902: add      sp, #0x18
00652904: pop.w    {r4, r5, r6, r7, r8, sb, fp, pc}
