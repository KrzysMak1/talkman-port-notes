00494532: str.w    r3, [r2, #0x8a8]
00494536: ldrb.w   r3, [r2, #0x31c]
0049453a: cbz      r3, #0x49455e
0049453c: ldr.w    r3, [r2, #0x2cc]
00494540: str.w    r3, [r2, #0x824]
00494544: ldr.w    r3, [r2, #0x2d0]
00494548: str.w    r3, [r2, #0x828]
0049454c: ldr.w    r3, [r2, #0x2d8]
00494550: str.w    r3, [r2, #0x830]
00494554: ldr.w    r3, [r2, #0x2d4]
00494558: str.w    r3, [r2, #0x82c]
0049455c: b        #0x49456e
0049455e: str.w    r1, [r2, #0x824]
00494562: str.w    r1, [r2, #0x828]
00494566: str.w    r1, [r2, #0x830]
0049456a: str.w    r1, [r2, #0x82c]
0049456e: movw     r0, #0xf6a8
00494572: movt     r0, #0x57 ; =0057f6a8 '#NIPS3A Statistics# <<< Exit CStatistics::GetAFInputData(), return 0x%08x ###'
00494576: add.w    r1, r2, #0x7f0
0049457a: bl       #0x442b80
0049457e: add.w    r0, r2, #0x7f0
00494582: pop.w    {fp, pc}
00494586: trap     
00494588: movs     r0, r0
0049458a: movs     r0, r0
0049458c: movs     r0, r0
0049458e: subs     r7, #0x70
00494590: push.w   {r4, r5, r6, r7, fp, lr}
