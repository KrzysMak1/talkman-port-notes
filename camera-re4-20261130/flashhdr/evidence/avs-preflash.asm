004a7620: push.w   {fp, lr}
004a7624: mov      fp, sp
004a7626: str.w    r1, [r0, #0xe8]
004a762a: pop.w    {fp, pc}
004a762e: movs     r0, r0
004a7630: push.w   {r3, r4, fp, lr}
004a7634: add.w    fp, sp, #8
004a7638: movw     r3, #0xd2e8
004a763c: movt     r3, #0x4b ; =004bd2e8 PAGE:004bd2e8
004a7640: movw     r1, #0xa602
004a7644: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a7648: mov      r4, r0
004a764a: movs     r2, #0
004a764c: movs     r0, #3
004a764e: bl       #0x42b974
004a7652: ldrb.w   r3, [r4, #0x1f1]
004a7656: cbz      r3, #0x4a7690
004a7658: movw     r3, #0x1a0
004a765c: movt     r3, #0x44 ; =004401a0 ntoskrnl.exe!KeSetEvent
004a7660: movs     r2, #0
004a7662: movs     r1, #0
004a7664: ldr      r3, [r3]
004a7666: addw     r0, r4, #0x6c4
004a766a: blx      r3
004a766c: movs     r3, #1
004a766e: movw     r1, #0xa602
004a7672: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a7676: strb.w   r3, [r4, #0x1f0]
004a767a: movw     r3, #0xd330
004a767e: movt     r3, #0x4b ; =004bd330 PAGE:004bd330
004a7682: movs     r2, #0
004a7684: movs     r0, #3
004a7686: bl       #0x42b974
004a768a: movs     r3, #0
004a768c: strb.w   r3, [r4, #0x1f1]
004a7690: bl       #0x42bbb8
004a7694: str.w    r0, [r4, #0xab8]
004a7698: str.w    r1, [r4, #0xabc]
004a769c: pop.w    {r3, r4, fp, pc}
004a76a0: push.w   {r4, r5, fp, lr}
004a76a4: add.w    fp, sp, #8
004a76a8: mov      r4, r0
004a76aa: ldr      r3, [r4, #0x34]
004a76ac: movs     r5, #0
004a76ae: cbz      r3, #0x4a76e6
004a76b0: mov      r0, r3
004a76b2: ldr      r3, [r3]
004a76b4: ldr      r3, [r3, #0x74]
004a76b6: blx      r3
004a76b8: cmp      r0, #3
004a76ba: bne      #0x4a76e6
004a76bc: ldr      r3, [r4, #0x38]
004a76be: cbz      r3, #0x4a76cc
004a76c0: mov      r0, r3
004a76c2: ldr      r3, [r3]
004a76c4: ldr      r3, [r3, #0x74]
004a76c6: blx      r3
004a76c8: cmp      r0, #3
004a76ca: beq      #0x4a76fe
004a76cc: ldrb.w   r3, [r4, #0xc4]
004a76d0: cbz      r3, #0x4a76e0
004a76d2: ldr.w    r3, [r4, #0x90]
004a76d6: cbz      r3, #0x4a76e0
004a76d8: movs     r5, #1
004a76da: mov      r0, r5
004a76dc: pop.w    {r4, r5, fp, pc}
004a76e0: movs     r0, #1
004a76e2: pop.w    {r4, r5, fp, pc}
004a76e6: movw     r3, #0xd398
004a76ea: movt     r3, #0x4b ; =004bd398 PAGE:004bd398
004a76ee: movw     r1, #0xa602
004a76f2: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a76f6: movs     r2, #0
004a76f8: movs     r0, #0
004a76fa: bl       #0x42b974
004a76fe: mov      r0, r5
004a7700: pop.w    {r4, r5, fp, pc}
004a7704: push.w   {r4, r5, r6, r7, r8, fp, lr}
004a7708: add.w    fp, sp, #0x14
004a770c: sub      sp, #0x5c
004a770e: movs     r3, #0
004a7710: mov      r5, r0
004a7712: ldr.w    r2, [r5, #0x1f8]
004a7716: strd     r3, r3, [sp, #0x20]
004a771a: ldr.w    r3, [r5, #0x1fc]
004a771e: movs     r0, #1
004a7720: strb.w   r0, [r5, #0x200]
004a7724: str      r3, [sp, #0x2c]
004a7726: tst      r2, r0
004a7728: beq      #0x4a773c
004a772a: ldr      r3, [r5, #0x30]
004a772c: cbz      r3, #0x4a773c
004a772e: ldrb.w   r3, [r3, #0x40]
004a7732: cbz      r3, #0x4a773c
004a7734: movs     r3, #0
004a7736: str.w    r3, [r5, #0x654]
004a773a: b        #0x4a778a
004a773c: movs     r1, #2
004a773e: tst      r2, r1
004a7740: beq      #0x4a774c
004a7742: ldr      r3, [r5, #0x38]
004a7744: cbz      r3, #0x4a774c
004a7746: ldrb.w   r3, [r3, #0x40]
004a774a: cbnz     r3, #0x4a7786
004a774c: tst.w    r2, #4
004a7750: beq      #0x4a7762
004a7752: ldr      r3, [r5, #0x34]
004a7754: cbz      r3, #0x4a7762
004a7756: ldrb.w   r3, [r3, #0x40]
004a775a: cbz      r3, #0x4a7762
004a775c: str.w    r0, [r5, #0x654]
004a7760: b        #0x4a778a
004a7762: ldr      r3, [r5, #0x30]
004a7764: cbz      r3, #0x4a7774
004a7766: ldrb.w   r3, [r3, #0x40]
004a776a: cbz      r3, #0x4a7774
004a776c: movs     r3, #0
004a776e: str.w    r3, [r5, #0x654]
004a7772: b        #0x4a778a
004a7774: ldr      r3, [r5, #0x38]
004a7776: cmp      r3, #0
004a7778: beq.w    #0x4a788e
004a777c: ldrb.w   r3, [r3, #0x40]
004a7780: cmp      r3, #0
004a7782: beq.w    #0x4a788e
004a7786: str.w    r1, [r5, #0x654]
004a98d0: movs     r3, #0
004a98d2: add.w    r0, r8, #0x78
004a98d6: str.w    r3, [r8, #0x160]
004a98da: strb.w   r6, [r8, #0x118]
004a98de: bl       #0x42c364
004a98e2: mov      r0, r4
004a98e4: pop.w    {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a98e8: movs     r0, r0
0041db10: lsrs     r4, r0, #8
0041db12: ldr.w    r4, [r8, #0x18]
0041db16: mov      r0, r6
0041db18: str      r3, [sp, #0x14]
0041db1a: mov      r1, r4
0041db1c: str      r4, [sp, #0x20]
0041db1e: bl       #0x41d94c
0041db22: ldr.w    lr, [r6, #8]
0041db26: cmp.w    lr, #0
0041db2a: bne      #0x41db68
0041db2c: ldr      r4, [r6, #0x5c]
0041db2e: ldrb.w   r4, [r4, #0x1f1]
0041db32: cmp      r4, #1
0041db34: bne      #0x41db66
0041db36: movw     r3, #0x4bb8
0041db3a: movt     r3, #0x43 ; =00434bb8 .text:00434bb8
0041db3e: movw     r1, #0xd3c8
0041db42: movt     r1, #0x42 ; =0042d3c8 .text:0042d3c8
0041db46: movs     r2, #0
0041db48: movs     r0, #0
0041db4a: bl       #0x42b974
0041db4e: ldr      r3, [r6]
0041db50: ldr      r1, [sp, #0x14]
0041db52: mov      r2, r7
0041db54: ldr      r3, [r3, #0x2c]
0041db56: mov      r0, r6
0041db58: blx      r3
0041db5a: movs     r0, #0
0041db5c: add      sp, #0x68
0041db5e: bl       #0x401f34
0041db62: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0041db66: ldr      r4, [sp, #0x20]
0041db68: ldr      r3, [r6, #0x5c]
0041db6a: mvn      sb, #0
0041db6e: cmp.w    lr, #1
0041db72: ldr      r7, [r3, #0x34]
0041db74: bne      #0x41dbe0
0041db76: cbz      r7, #0x41dbe0
0041db78: ldrd     r3, r2, [r7, #0x168]
0041db7c: cmp      r3, #1
0041db7e: bne      #0x41dbe0
0041db80: cbnz     r2, #0x41dbe0
0041db82: ldrb.w   r3, [r7, #0x174]
0041db86: cbz      r3, #0x41dbe0
0041db88: ldr.w    r3, [r7, #0x170]
0041db8c: cmp      r3, sb
0041db8e: beq      #0x41dbe0
00402440: movw     r3, #0x5c14
00402444: movt     r3, #0x44 ; =00445c14 .rdata:00445c14
00402448: str      r3, [r4]
0040244a: cbz      r0, #0x402458
0040244c: movw     r3, #0x19c
00402450: movt     r3, #0x44 ; =0044019c ntoskrnl.exe!ZwClose
00402454: ldr      r3, [r3]
00402456: blx      r3
00402458: movs     r3, #0
0040245a: strd     r3, r3, [r4, #0x18]
0040245e: movw     r3, #0x5ba4
00402462: movt     r3, #0x44 ; =00445ba4 .rdata:00445ba4
00402466: str      r3, [r4]
00402468: pop.w    {r3, r4, fp, pc}
0040246c: push.w   {r4, r5, fp, lr}
00402470: add.w    fp, sp, #8
00402474: ldr      r3, [r1, #8]
00402476: mov      r4, r0
00402478: ldr      r2, [r4, #8]
0040247a: movs     r5, #0
0040247c: strd     r3, r5, [r4, #0x10]
00402480: ldr      r3, [r2, #0x34]
00402482: cbz      r3, #0x4024ba
00402484: ldrb.w   r3, [r3, #0x119]
00402488: cbnz     r3, #0x4024f0
0040248a: ldrb.w   r3, [r2, #0x62f]
0040248e: cbnz     r3, #0x4024f0
00402490: ldr      r3, [r2, #0xc]
00402492: add.w    r0, r3, #0x30
00402496: ldr      r3, [r3, #0x30]
00402498: ldr      r3, [r3, #0x6c]
0040249a: blx      r3
0040249c: mov      r2, r0
0040249e: cbz      r2, #0x4024c0
004024a0: movw     r1, #0xd4d4
004024a4: movt     r1, #0x42 ; =0042d4d4 'CompletePreflash returned %d'
004024a8: movw     r0, #0x5bf4
004024ac: movt     r0, #0x44 ; =00445bf4 .rdata:00445bf4
004024b0: bl       #0x42c120
004024b4: movs     r3, #1
004024b6: strb.w   r3, [r4, #0x20]
004024ba: ldr      r0, [pc, #0x54] ; =c0000001 
004024bc: pop.w    {r4, r5, fp, pc}
004024c0: ldr      r0, [r4, #8]
004024c2: ldrb.w   r3, [r0, #0x1f0]
004024c6: cbz      r3, #0x4024d6
004024c8: strb.w   r5, [r4, #0x20]
004024cc: bl       #0x4a98f0
004024d0: movs     r0, #0
004024d2: pop.w    {r4, r5, fp, pc}
004024d6: movw     r1, #0xd4f8
004024da: movt     r1, #0x42 ; =0042d4f8 "OnPreflashComplete hasn't been called yet, it should always be called before ConfigureCapture"
004024de: movw     r0, #0x5c34
004024e2: movt     r0, #0x44 ; =00445c34 .rdata:00445c34
004024e6: bl       #0x42c120
004024ea: movs     r0, #0
004024ec: pop.w    {r4, r5, fp, pc}
004024f0: movw     r1, #0xd478
004024f4: movt     r1, #0x42 ; =0042d478 'ReadyForCapture event recevied before minimum number of buffers required to start capture'
004024f8: movw     r0, #0x5c04
004024fc: movt     r0, #0x44 ; =00445c04 .rdata:00445c04
00402500: bl       #0x42c120
00402504: movs     r3, #1
00402506: strb.w   r3, [r4, #0x20]
0040250a: movs     r0, #0
0040250c: pop.w    {r4, r5, fp, pc}
00402510: movs     r1, r0
