004923f0: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004923f4: add.w    fp, sp, #0x1c
004923f8: sub      sp, #0x6c
004923fa: mov      r4, r0
004923fc: movw     r0, #0xe9b8
00492400: movt     r0, #0x57 ; =0057e9b8 '#NIPS3A Statistics# >>> Enter CStatistics::Set3AStatistics(aNoFlashStatistics = 0x%08x) ###'
00492404: mov      r5, r1
00492406: mov      r1, r2
00492408: mov      sl, r3
0049240a: bl       #0x442b80
0049240e: ldrb.w   r2, [r4, #0x2e6]
00492412: mov.w    r8, #0
00492416: movs     r7, #0
00492418: movs     r3, #0
0049241a: movs     r6, #0
0049241c: strb.w   r8, [sp, #0x11]
00492420: strb.w   r7, [sp, #0x10]
00492424: strb.w   r3, [sp, #0x12]
00492428: str      r3, [sp, #0x14]
0049242a: strb.w   r3, [sp, #0x13]
0049242e: mov      sb, r6
00492430: cbz      r2, #0x492436
00492432: str.w    r3, [r4, #0xa14]
00492436: ldrb.w   r3, [r4, #0x2e9]
0049243a: strb.w   r3, [r4, #0x2f4]
0049243e: ldr.w    r3, [r5, #0x120]
00492442: cmp      r3, #0
00492444: ble      #0x49245c
00492446: ldr.w    r3, [r5, #0x124]
0049244a: cmp.w    r3, #0x100
0049244e: blt      #0x49245c
00492450: ldr.w    r3, [r5, #0x128]
00492454: cmp.w    r3, #0x100
00492458: it       ge
0049245a: movge    r6, #1
0049245c: ldr.w    r3, [r5, #0x170]
00492460: cmp      r3, #0
00492462: ble      #0x492468
00492464: mov.w    sb, #1
00492468: addw     r3, r4, #0x9c8
0049246c: add.w    r2, r5, #0x11c
00492470: add.w    r1, r4, #0x48
00492474: bl       #0x492a50
00492478: ldrb.w   r3, [r4, #0x9c8]
0049247c: cbz      r3, #0x492482
0049247e: movs     r3, #0
00492480: b        #0x492488
00492482: ldr.w    r3, [r4, #0xa18]
00492486: adds     r3, r3, #1
00492488: str.w    r3, [r4, #0xa18]
0049248c: ldrb.w   r3, [r5, #0x8c]
00492490: cbz      r3, #0x4924c6
00492492: cbz      r6, #0x4924c6
00492494: add      r2, sp, #0x10
00492496: mov      r1, r5
00492498: mov      r0, r4
0049249a: bl       #0x492ad8
0049249e: ldrb.w   r3, [r4, #0x284]
004924a2: cbz      r3, #0x4924c2
004924a4: add.w    r3, r4, #0x264
004924a8: str      r3, [sp, #8]
004924aa: ldrsh.w  r3, [r4, #0x160]
004924ae: ldrd     r1, r2, [r4, #0x110]
004924b2: str      r3, [sp, #4]
004924b4: ldrsh.w  r3, [r4, #0x15e]
004924b8: str      r3, [sp]
004924ba: ldr.w    r3, [r4, #0x118]
004924be: bl       #0x4928f8
004924c2: ldrb.w   r7, [sp, #0x10]
004924c6: ldrb.w   r3, [r5, #0xb4]
004924ca: cbz      r3, #0x4924de
004924cc: cbz      r6, #0x4924de
004924ce: add.w    r2, sp, #0x11
004924d2: mov      r1, r5
004924d4: mov      r0, r4
004924d6: bl       #0x492c98
004924da: ldrb.w   r8, [sp, #0x11]
004924de: ldrb.w   r3, [r5, #0xf0]
004924e2: cbz      r3, #0x4924fe
004924e4: cbz      r6, #0x4924fe
004924e6: cmp.w    sb, #0
004924ea: beq      #0x4924fe
004924ec: add.w    r2, sp, #0x12
004924f0: mov      r1, r5
004924f2: mov      r0, r4
004924f4: bl       #0x492d3c
004924f8: ldrb.w   sb, [sp, #0x12]
004924fc: b        #0x492502
004924fe: mov.w    sb, #0
00492502: ldrb.w   r3, [r5, #0x118]
00492506: cbz      r3, #0x49251a
00492508: add.w    r2, sp, #0x13
0049250c: mov      r1, r5
0049250e: mov      r0, r4
00492510: bl       #0x493188
00492514: ldrb.w   r3, [sp, #0x13]
00492518: str      r3, [sp, #0x14]
0049251a: movw     r2, #0x8768
0049251e: movt     r2, #0x5e ; =005e8768 .rdata:005e8768
00492522: cmp.w    r8, #0
00492526: beq      #0x4925b2
00492528: add      r0, sp, #0x18
0049252a: add.w    r1, r5, #0x11c
0049252e: bl       #0x492844
00492532: ldrb.w   r3, [r0, #0x2a]
00492536: strb.w   r3, [r4, #0x6e]
0049253a: ldr      r3, [r0, #8]
0049253c: str      r3, [r4, #0x4c]
0049253e: ldrh     r3, [r0, #0x18]
00492540: strh.w   r3, [r4, #0x5c]
00492544: ldr      r3, [r0, #0xc]
00492546: str      r3, [r4, #0x50]
00492548: ldr      r3, [r0, #0x10]
0049254a: str      r3, [r4, #0x54]
0049254c: ldr      r3, [r0, #0x14]
0049254e: str      r3, [r4, #0x58]
00492550: ldr      r3, [r0, #4]
00492552: str      r3, [r4, #0x48]
00492554: ldrb.w   r3, [r0, #0x20]
00492558: strb.w   r3, [r4, #0x64]
0049255c: ldr      r3, [r0, #0x24]
0049255e: str      r3, [r4, #0x68]
00492560: ldr      r3, [r0, #0x1c]
00492562: str      r3, [r4, #0x60]
00492564: ldrb.w   r3, [r0, #0x28]
00492568: strb.w   r3, [r4, #0x6c]
0049256c: ldrb.w   r3, [r0, #0x29]
00492570: strb.w   r3, [r4, #0x6d]
00492574: ldrb     r3, [r0, #0x1a]
00492576: strb.w   r3, [r4, #0x5e]
0049257a: ldrb     r3, [r0, #0x1b]
0049257c: strb.w   r3, [r4, #0x5f]
00492580: ldr      r3, [r0, #0x3c]
00492582: str      r3, [r4, #0x78]
00492584: ldrh     r3, [r0, #0x34]
00492586: strh.w   r3, [r4, #0x70]
0049258a: ldrh     r3, [r0, #0x36]
0049258c: strh.w   r3, [r4, #0x72]
00492590: ldrh     r3, [r0, #0x38]
00492592: strh.w   r3, [r4, #0x74]
00492596: str      r2, [r0, #0x40]
00492598: str      r2, [r0]
0049259a: ldr.w    r3, [r5, #0x1b0]
0049259e: str.w    r3, [r4, #0xb0]
004925a2: ldr.w    r3, [r5, #0x1b4]
004925a6: str.w    r3, [r4, #0xb4]
004925aa: ldr.w    r3, [r5, #0x1ac]
004925ae: str.w    r3, [r4, #0xb8]
004925b2: cmp      r7, #0
004925b4: beq      #0x492650
004925b6: add      r0, sp, #0x18
004925b8: add.w    r1, r5, #0x11c
004925bc: bl       #0x492844
004925c0: ldrb.w   r3, [r0, #0x2a]
004925c4: strb.w   r3, [r4, #0x206]
004925c8: ldr      r3, [r0, #8]
004925ca: str.w    r3, [r4, #0x1e4]
004925ce: ldrh     r3, [r0, #0x18]
004925d0: strh.w   r3, [r4, #0x1f4]
004925d4: ldr      r3, [r0, #0xc]
004925d6: str.w    r3, [r4, #0x1e8]
004925da: ldr      r3, [r0, #0x10]
004925dc: str.w    r3, [r4, #0x1ec]
004925e0: ldr      r3, [r0, #0x14]
004925e2: str.w    r3, [r4, #0x1f0]
004925e6: ldr      r3, [r0, #4]
004925e8: str.w    r3, [r4, #0x1e0]
004925ec: ldrb.w   r3, [r0, #0x20]
004925f0: strb.w   r3, [r4, #0x1fc]
004925f4: ldr      r3, [r0, #0x24]
004925f6: str.w    r3, [r4, #0x200]
004925fa: ldr      r3, [r0, #0x1c]
004925fc: str.w    r3, [r4, #0x1f8]
00492600: ldrb.w   r3, [r0, #0x28]
00492604: strb.w   r3, [r4, #0x204]
00492608: ldrb.w   r3, [r0, #0x29]
0049260c: strb.w   r3, [r4, #0x205]
00492610: ldrb     r3, [r0, #0x1a]
00492612: strb.w   r3, [r4, #0x1f6]
00492616: ldrb     r3, [r0, #0x1b]
00492618: strb.w   r3, [r4, #0x1f7]
0049261c: ldr      r3, [r0, #0x3c]
0049261e: str.w    r3, [r4, #0x210]
00492622: ldrh     r3, [r0, #0x34]
00492624: strh.w   r3, [r4, #0x208]
00492628: ldrh     r3, [r0, #0x36]
0049262a: strh.w   r3, [r4, #0x20a]
0049262e: ldrh     r3, [r0, #0x38]
00492630: strh.w   r3, [r4, #0x20c]
00492634: str      r2, [r0, #0x40]
00492636: str      r2, [r0]
00492638: ldr.w    r3, [r5, #0x1b0]
0049263c: str.w    r3, [r4, #0x248]
00492640: ldr.w    r3, [r5, #0x1b4]
00492644: str.w    r3, [r4, #0x24c]
00492648: ldr.w    r3, [r5, #0x1ac]
0049264c: str.w    r3, [r4, #0x250]
00492650: ldr.w    r3, [r5, #0x170]
00492654: ldr.w    r2, [r4, #0x2f0]
00492658: movs     r1, #0
0049265a: str.w    r3, [r4, #0x2dc]
0049265e: ldrb.w   r3, [r5, #0x174]
00492662: cmp      r2, #0
00492664: strb.w   r3, [r4, #0x2e0]
00492668: ble      #0x4926ae
0049266a: ldr.w    r3, [r5, #0x138]
0049266e: cmp      r3, #2
00492670: bne      #0x492686
00492672: ldrb.w   r3, [r5, #0x145]
00492676: cbz      r3, #0x492686
00492678: ldr.w    r3, [r4, #0x2ec]
0049267c: adds     r3, r3, #1
0049267e: str.w    r3, [r4, #0x2ec]
00492682: movs     r0, #0
00492684: b        #0x49268c
00492686: movs     r0, #0
00492688: str.w    r0, [r4, #0x2ec]
0049268c: ldr.w    r3, [r4, #0x2ec]
00492690: cmp      r3, r2
00492692: blt      #0x4926ae
00492694: cbz      r6, #0x49270c
00492696: movs     r1, #1
00492698: movs     r3, #0x64
0049269a: strb.w   r3, [r4, #0x64]
0049269e: strb.w   r3, [r4, #0x1fc]
004926a2: str.w    r0, [r4, #0x2ec]
004926a6: strb.w   r0, [r4, #0x6d]
004926aa: strb.w   r0, [r4, #0x205]
004926ae: cbz      r6, #0x49270c
004926b0: ldrsb.w  r3, [r5, #0x13c]
004926b4: cmp      r3, #1
004926b6: bge      #0x4926fa
004926b8: ldrb.w   r3, [r5, #0x145]
004926bc: cbnz     r3, #0x4926fa
004926be: ldrb.w   r3, [r5, #0x146]
004926c2: cbnz     r3, #0x4926fa
004926c4: cbnz     r1, #0x492726
004926c6: cmp.w    r8, #0
004926ca: beq      #0x4926d4
004926cc: cbz      r7, #0x4926d4
004926ce: mov      r0, r4
004926d0: bl       #0x493f08
004926d4: movs     r6, #0
004926d6: strb.w   r6, [r4, #0x2e9]
004926da: movs     r2, #1
004926dc: ldrb.w   r3, [r4, #0x9c9]
004926e0: cbz      r3, #0x4926ec
004926e2: ldrb.w   r3, [r5, #0x145]
004926e6: cmp      r3, #0
004926e8: it       ne
004926ea: movne    r2, #0
004926ec: cmp.w    r8, #0
