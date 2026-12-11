00005344: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00005348: sub          sp, #0x1c
0000534a: mov          r6, r0
0000534c: cbz          r6, #0x5374
0000534e: cbz          r1, #0x5374
00005350: movw         r0, #0x312c
00005354: ldr          r5, [r6, r0]
00005356: cbz          r5, #0x5396
00005358: add.w        r4, r6, #0x10
0000535c: mov          r0, r4
0000535e: blx          #0x1794
00005362: ldr          r0, [r6, #0xc]
00005364: adds         r1, r0, #1
00005366: str          r1, [r6, #0xc]
00005368: cbz          r0, #0x53b4
0000536a: mov          r0, r4
0000536c: blx          #0x17a0
00005370: movs         r7, #1
00005372: b            #0x5626
00005374: ldr          r7, [pc, #0x2e8]
00005376: movw         r0, #0xdcd
0000537a: ldr          r2, [pc, #0x2e8]
0000537c: ldr          r3, [pc, #0x2e8]
0000537e: add          r7, pc
00005380: add          r2, pc
00005382: strd         r0, r6, [sp]
00005386: add          r3, pc
00005388: str          r1, [sp, #8]
0000538a: movs         r0, #6
0000538c: mov          r1, r7
0000538e: blx          #0x1614
00005392: movs         r7, #0
00005394: b            #0x5626
00005396: ldr          r1, [pc, #0x2ec]
00005398: movs         r7, #0
0000539a: ldr          r2, [pc, #0x2ec]
0000539c: movw         r0, #0xdd3
000053a0: ldr          r3, [pc, #0x2e8]
000053a2: add          r1, pc
000053a4: add          r2, pc
000053a6: strd         r0, r7, [sp]
000053aa: add          r3, pc
000053ac: movs         r0, #6
000053ae: blx          #0x1614
000053b2: b            #0x5626
000053b4: movs         r0, #1
000053b6: movw         lr, #0xffff
000053ba: str          r0, [r6, #0x48]
000053bc: movw         r0, #0x29f8
000053c0: ldr          r0, [r5, r0]
000053c2: movw         r3, #0x29f4
000053c6: str          r0, [sp, #0x18]
000053c8: movw         r0, #0x29fc
000053cc: ldr.w        r1, [r5, #0x730]
000053d0: ldr          r0, [r5, r0]
000053d2: movt         lr, #0xf8f8
000053d6: str          r0, [sp, #0x14]
000053d8: movw         r0, #0x29f0
000053dc: and.w        r1, r1, lr
000053e0: str          r4, [sp, #0x10]
000053e2: ldr.w        sb, [r5, r0]
000053e6: ldr.w        r0, [r5, #0x72c]
000053ea: ldr.w        sl, [r5, r3]
000053ee: ldr.w        r7, [r5, #0x714]
000053f2: ldr.w        r4, [r5, #0x718]
000053f6: and          r0, r0, #0xc0000000
000053fa: ldr.w        ip, [r5, #0x71c]
000053fe: ldr.w        r2, [r5, #0x720]
00005402: ldr.w        fp, [r5, #0x724]
00005406: ldr.w        r3, [r5, #0x728]
0000540a: ldr.w        r8, [r5, #0x710]
0000540e: str.w        r1, [r5, #0x730]
00005412: movw         r1, #0xfe00
00005416: movt         r1, #0xc002
0000541a: str.w        r7, [r5, #0x714]
0000541e: and.w        r1, r1, r8
00005422: str.w        r4, [r5, #0x718]
00005426: orr          r1, r1, #0xc400000
0000542a: str.w        ip, [r5, #0x71c]
0000542e: str.w        r2, [r5, #0x720]
00005432: add.w        r7, r5, #0x710
00005436: str.w        fp, [r5, #0x724]
0000543a: str.w        r3, [r5, #0x728]
0000543e: str.w        r0, [r5, #0x72c]
00005442: add.w        r0, sl, #1
00005446: str.w        r1, [r5, #0x710]
0000544a: sub.w        r0, r0, sb
0000544e: ldr          r1, [sp, #0x14]
00005450: ldr          r2, [sp, #0x18]
00005452: uxth         r0, r0
00005454: adds         r1, #1
00005456: subs         r1, r1, r2
00005458: mov          r2, r7
0000545a: uxth         r1, r1
0000545c: bl           #0x2578
00005460: cmp          r0, #0
00005462: beq.w        #0x55da
00005466: movw         r2, #0xc4b4
0000546a: add.w        fp, r5, #8
0000546e: add.w        r0, r5, #0x748
00005472: ldr          r2, [r5, r2]
00005474: cmp          r2, #0
00005476: beq          #0x551e
00005478: movw         r2, #0xc4c8
0000547c: ldr          r2, [r5, r2]
0000547e: cmp          r2, #1
00005480: bne          #0x551e
00005482: ldrd         ip, r1, [r7, #4]
00005486: add.w        sb, r7, #0xc
0000548a: movw         r3, #0xc4d4
0000548e: str          r1, [sp, #0x18]
00005490: ldm.w        sb, {r4, r8, sb}
00005494: ldrd         r2, sl, [r7, #0x18]
00005498: ldr          r1, [r7]
0000549a: str          r1, [sp, #0x14]
0000549c: ldr          r1, [r5, r3]
0000549e: ldr.w        lr, [r7, #0x20]
000054a2: str          r2, [r7, #0x18]
000054a4: strd         r8, sb, [r7, #0x10]
000054a8: ubfx         r2, sl, #0xc, #9
000054ac: add.w        r8, r2, r1
000054b0: movw         r2, #0x3fe
000054b4: and.w        r2, r2, ip, lsl #1
000054b8: and          r1, sl, #0x3f
000054bc: adds         r2, #2
000054be: str          r4, [r7, #0xc]
000054c0: bfc          r4, #9, #0x17
000054c4: mla          r8, r2, r1, r8
000054c8: adds         r4, #1
000054ca: ubfx         r1, lr, #0x10, #3
000054ce: mla          r1, r4, r1, r8
000054d2: udiv         r3, r1, r2
000054d6: and          r8, r3, #0x3f
000054da: mls          r1, r2, r8, r1
000054de: lsls         r2, r4, #1
000054e0: udiv         r4, r1, r2
000054e4: and          r3, r4, #7
000054e8: bfi          lr, r4, #0x10, #3
000054ec: mls          r1, r2, r3, r1
000054f0: ldr          r2, [sp, #0x18]
000054f2: strd         ip, r2, [r7, #4]
000054f6: ldr          r2, [sp, #0x14]
000054f8: str          r2, [r7]
000054fa: movw         r2, #0xf000
000054fe: movt         r2, #0x1f
00005502: and.w        r1, r2, r1, lsl #12
00005506: movw         r2, #0xfc0
0000550a: str.w        lr, [r7, #0x20]
0000550e: movt         r2, #0xffe0
00005512: and.w        r2, r2, sl
00005516: orr.w        r2, r2, r8
0000551a: orrs         r1, r2
0000551c: str          r1, [r7, #0x1c]
0000551e: add.w        sl, r7, #0x18
00005522: ldrd         r2, lr, [r7, #8]
00005526: ldrd         r8, r1, [r7, #0x10]
0000552a: ldrd         sb, ip, [r7]
0000552e: ldm.w        sl, {r3, r4, sl}
00005532: str          r4, [r7, #0x1c]
00005534: str          r3, [r7, #0x18]
00005536: str          r1, [r7, #0x14]
00005538: ubfx         r1, r2, #0x14, #0xa
0000553c: ubfx         r3, r4, #0x15, #9
00005540: str.w        r8, [r7, #0x10]
00005544: strd         r2, lr, [r7, #8]
00005548: lsr.w        r2, sl, #0xd
0000554c: muls         r1, r3, r1
0000554e: strd         sb, ip, [r7]
00005552: bfi          r1, r2, #0xd, #0x13
00005556: str          r1, [r7, #0x20]
00005558: mov          r1, fp
0000555a: bl           #0x3e04
0000555e: ldr          r0, [r7, #8]
00005560: lsrs         r0, r0, #0x1e
00005562: vmov         s0, r0
00005566: vcvt.f64.u32 d16, s0
0000556a: vmov         r0, r1, d16
0000556e: blx          #0x18d8
00005572: vmov         d16, r0, r1
00005576: addw         r0, r5, #0x734
0000557a: vcvt.s32.f64 s0, d16
0000557e: vstr         s0, [r0]
00005582: ldr          r1, [r7, #0xc]
00005584: ldr.w        r8, [r7, #4]
00005588: ldrd         r2, r3, [r7, #0x1c]
0000558c: ubfx         ip, r3, #0x10, #3
00005590: ubfx         r3, r3, #0x18, #3
00005594: ubfx         r4, r1, #9, #9
00005598: bfc          r1, #9, #0x17
0000559c: ubfx         r7, r2, #0x15, #9
000055a0: mov          r0, r8
000055a2: mla          lr, r4, r3, r7
000055a6: ubfx         r7, r2, #0xc, #9
000055aa: ubfx         r3, r2, #6, #6
000055ae: mla          r7, r1, ip, r7
000055b2: and          r2, r2, #0x3f
000055b6: bfc          r0, #9, #0x17
000055ba: adds         r1, #1
000055bc: mla          r0, r0, r2, r7
000055c0: ubfx         r2, r8, #9, #9
000055c4: mla          r2, r2, r3, lr
000055c8: adds         r3, r4, #1
000055ca: str.w        r0, [r5, #0x738]
000055ce: str.w        r2, [r5, #0x73c]
000055d2: str.w        r1, [r5, #0x740]
000055d6: str.w        r3, [r5, #0x744]
000055da: movw         r0, #0x3128
000055de: ldr          r0, [r6, r0]
000055e0: cbnz         r0, #0x5618
000055e2: ldr          r0, [r6, #0x68]
000055e4: cmp          r0, #1
000055e6: bne          #0x5618
000055e8: mov          r0, r6
000055ea: mov          r1, r5
000055ec: bl           #0x51d0
000055f0: mov          r7, r0
000055f2: cbz          r7, #0x562e
000055f4: ldr          r1, [r6, #0x20]
000055f6: cbz          r1, #0x5642
000055f8: movw         r0, #0xcb64
000055fc: ldr          r2, [r5, r0]
000055fe: cbnz         r2, #0x5618
00005600: add          r0, r5
00005602: movs         r2, #1
00005604: add.w        r1, r1, #0xf50
00005608: str          r2, [r0]
0000560a: movw         r0, #0xcb68
0000560e: add          r0, r5
00005610: movw         r2, #0xdd4
00005614: blx          #0x17f4
00005618: movs         r7, #1
0000561a: movw         r0, #0xee10
0000561e: str          r7, [r5, r0]
00005620: ldr          r0, [sp, #0x10]
00005622: blx          #0x17a0
00005626: mov          r0, r7
00005628: add          sp, #0x1c
0000562a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0000562e: ldr          r1, [pc, #0x48]
00005630: movs         r0, #0
00005632: ldr          r2, [pc, #0x48]
00005634: movw         r6, #0xde9
00005638: ldr          r3, [pc, #0x44]
0000563a: add          r1, pc
0000563c: add          r2, pc
0000563e: add          r3, pc
00005640: b            #0x5654
00005642: ldr          r1, [pc, #0x28]
00005644: movs         r0, #0
00005646: ldr          r2, [pc, #0x28]
00005648: movw         r6, #0xdef
0000564c: ldr          r3, [pc, #0x24]
0000564e: add          r1, pc
00005650: add          r2, pc
00005652: add          r3, pc
00005654: strd         r6, r0, [sp]
00005658: movs         r0, #6
0000565a: blx          #0x1614
0000565e: b            #0x5620
00005660: cmp          r2, #0x5a
00005662: movs         r0, r0
00005664: cmp          r3, #0x4a
00005666: movs         r0, r0
00005668: adds         r4, #0x21
0000566a: movs         r0, r0
0000566c: movs         r7, #0x8a
0000566e: movs         r0, r0
00005670: adds         r1, #0x6f
00005672: movs         r0, r0
00005674: adds         r1, #0x55
00005676: movs         r0, r0
00005678: movs         r7, #0x9e
0000567a: movs         r0, r0
0000567c: cmp          r7, #0xaa
0000567e: movs         r0, r0
00005680: adds         r1, #0x69
00005682: movs         r0, r0
00005684: cmp          r2, #0x36
00005686: movs         r0, r0
00005688: cmp          r7, #0x40
0000568a: movs         r0, r0
0000568c: adds         r3, #0xfd
0000568e: movs         r0, r0
