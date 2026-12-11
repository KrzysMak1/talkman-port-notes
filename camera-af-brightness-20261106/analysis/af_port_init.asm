000223a0: push.w       {r4, r5, r6, r7, r8, sb, sl, lr}
000223a4: sub          sp, #0x20
000223a6: ldr          r7, [pc, #0x254] ; 0x1a786
000223a8: mov          sb, r0
000223aa: ldr          r6, [pc, #0x254] ; 0x1a77e
000223ac: mov          sl, r1
000223ae: add          r7, pc
000223b0: ldr          r7, [r7]
000223b2: ldr          r4, [pc, #0x250] ; 0x1a786
000223b4: ldr          r3, [r7]
000223b6: add          r4, pc
000223b8: ldr          r4, [r4]
000223ba: add          r6, pc
000223bc: ldr          r6, [r6]
000223be: mov          r5, r4
000223c0: str          r3, [sp, #0x1c]
000223c2: ldr          r2, [r6]
000223c4: ldr          r0, [r4]
000223c6: ubfx         r1, r0, #4, #2
000223ca: cmp          r2, r1
000223cc: itet         ls
000223ce: ldrls        r1, [r4]
000223d0: ldrhi        r1, [r6]
000223d2: ubfxls       r1, r1, #4, #2
000223d6: cmp          r1, #1
000223d8: ite          ls
000223da: movls        r1, #0
000223dc: movhi        r1, #1
000223de: cbz          r1, #0x223fa
000223e0: ldr          r3, [pc, #0x224] ; 0x180ca
000223e2: movw         r2, #0x146a
000223e6: ldr          r1, [pc, #0x224] ; 0xc8cf
000223e8: movs         r0, #6
000223ea: add          r3, pc
000223ec: stm.w        sp, {r2, r3}
000223f0: ldr          r2, [pc, #0x21c] ; 0x140fc
000223f2: add          r1, pc
000223f4: add          r2, pc
000223f6: blx          #0x4f08
000223fa: cmp.w        sb, #0
000223fe: beq          #0x22410
00022400: ldr          r1, [pc, #0x210] ; 0x11a3e
00022402: ldr.w        r0, [sb, #0x10]
00022406: add          r1, pc
00022408: blx          #0x5028
0002240c: mov          r4, r0
0002240e: cbz          r0, #0x22450
00022410: ldr          r0, [r6]
00022412: ldr          r3, [r5]
00022414: ubfx         r1, r3, #4, #2
00022418: cmp          r0, r1
0002241a: itet         ls
0002241c: ldrls        r4, [r5]
0002241e: ldrhi        r4, [r6]
00022420: ubfxls       r4, r4, #4, #2
00022424: cmp          r4, #1
00022426: ite          ls
00022428: movls        r4, #0
0002242a: movhi        r4, #1
0002242c: cmp          r4, #0
0002242e: beq.w        #0x225e4
00022432: ldr          r3, [pc, #0x1e4] ; 0x18078
00022434: movw         r2, #0x146d
00022438: ldr          r1, [pc, #0x1e0] ; 0xc87b
0002243a: movs         r0, #6
0002243c: add          r3, pc
0002243e: movs         r4, #0
00022440: stm.w        sp, {r2, r3}
00022444: ldr          r2, [pc, #0x1d8] ; 0x140c1
00022446: add          r1, pc
00022448: add          r2, pc
0002244a: blx          #0x4f08
0002244e: b            #0x225e4
00022450: ldr          r2, [r6]
00022452: ldr          r3, [r5]
00022454: ubfx         r0, r3, #4, #2
00022458: cmp          r2, r0
0002245a: itet         ls
0002245c: ldrls        r0, [r5]
0002245e: ldrhi        r0, [r6]
00022460: ubfxls       r0, r0, #4, #2
00022464: cmp          r0, #1
00022466: ite          ls
00022468: movls        r0, #0
0002246a: movhi        r0, #1
0002246c: cbz          r0, #0x22488
0002246e: ldr          r3, [pc, #0x1b4] ; 0x1803c
00022470: movw         r2, #0x1471
00022474: ldr          r1, [pc, #0x1b0] ; 0xc841
00022476: movs         r0, #6
00022478: add          r3, pc
0002247a: stm.w        sp, {r2, r3}
0002247e: ldr          r2, [pc, #0x1ac] ; 0x140ac
00022480: add          r1, pc
00022482: add          r2, pc
00022484: blx          #0x4f08
00022488: ldr          r1, [pc, #0x16c] ; 0x13260
0002248a: movs         r0, #1
0002248c: blx          #0x5070
00022490: mov          r8, r0
00022492: cbnz         r0, #0x224b0
00022494: ldr          r3, [pc, #0x198] ; 0x18016
00022496: movw         r2, #0x1474
0002249a: ldr          r1, [pc, #0x198] ; 0xc81b
0002249c: movs         r0, #6
0002249e: add          r3, pc
000224a0: stm.w        sp, {r2, r3}
000224a4: ldr          r2, [pc, #0x190] ; 0x140be
000224a6: add          r1, pc
000224a8: add          r2, pc
000224aa: blx          #0x4f08
000224ae: b            #0x225e4
000224b0: add.w        r0, r0, #0x8400
000224b4: movs         r1, #0
000224b6: adds         r0, #0x60
000224b8: blx          #0x4f74
000224bc: ldr          r1, [r6]
000224be: ldr          r2, [r5]
000224c0: ubfx         r3, r2, #4, #2
000224c4: cmp          r1, r3
000224c6: itet         ls
000224c8: ldrls        r3, [r5]
000224ca: ldrhi        r3, [r6]
000224cc: ubfxls       r3, r3, #4, #2
000224d0: cmp          r3, #1
000224d2: ite          ls
000224d4: movls        r3, #0
000224d6: movhi        r3, #1
000224d8: cbz          r3, #0x224f4
000224da: ldr          r3, [pc, #0x160] ; 0x17fd0
000224dc: movw         r2, #0x147a
000224e0: ldr          r1, [pc, #0x15c] ; 0xc7d5
000224e2: movs         r0, #6
000224e4: add          r3, pc
000224e6: stm.w        sp, {r2, r3}
000224ea: ldr          r2, [pc, #0x158] ; 0x140ad
000224ec: add          r1, pc
000224ee: add          r2, pc
000224f0: blx          #0x4f08
000224f4: add.w        r0, r8, #0x9100
000224f8: movw         r6, #0x8464
000224fc: adds         r0, #4
000224fe: blx          #0x5784
00022502: str.w        r0, [r8, r6]
00022506: cbnz         r0, #0x2252a
00022508: ldr          r3, [pc, #0x13c] ; 0x17fa2
0002250a: movw         r2, #0x147e
0002250e: ldr          r1, [pc, #0x13c] ; 0xc7a7
00022510: movs         r0, #6
00022512: add          r3, pc
00022514: stm.w        sp, {r2, r3}
00022518: ldr          r2, [pc, #0x134] ; 0x14094
0002251a: add          r1, pc
0002251c: add          r2, pc
0002251e: blx          #0x4f08
00022522: mov          r0, r8
00022524: blx          #0x4f14
00022528: b            #0x225e4
0002252a: movw         r4, #0x91e8
0002252e: movs         r0, #0x18
00022530: blx          #0x4f68
00022534: ldr.w        r5, [sl]
00022538: add.w        r3, r8, #0x13200
0002253c: str.w        r0, [r8, r4]
00022540: movw         r0, #0x8458
00022544: str.w        r5, [r8]
00022548: movw         ip, #0x9184
0002254c: str.w        r8, [sb, #0x3c]
00022550: movs         r5, #0
00022552: str.w        r5, [r8, r0]
00022556: movw         r1, #0x911c
0002255a: movw         sl, #0x9188
0002255e: movs         r2, #9
00022560: str.w        r5, [r8, r1]
00022564: movs         r6, #2
00022566: str.w        r2, [r8, ip]
0002256a: add.w        r0, r8, #0x9100
0002256e: str.w        r5, [r8, sl]
00022572: mov          r1, r5
00022574: str          r5, [r3, #0x14]
00022576: movs         r2, #0xc
00022578: str.w        r6, [sb, #0x34]
0002257c: movs         r4, #1
0002257e: str          r4, [sp, #0xc]
00022580: movs         r6, #4
00022582: str          r6, [sp, #0x10]
00022584: adds         r0, #0x90
00022586: blx          #0x5040
0002258a: add.w        r0, r8, #0x11c00
0002258e: movw         r2, #0x97a8
00022592: movw         r1, #0x97a4
00022596: str          r5, [r0, #4]
00022598: add.w        r0, r8, #0x9100
0002259c: strb.w       r6, [r8, r1]
000225a0: adds         r0, #0x20
000225a2: str.w        r5, [r8, r2]
000225a6: mov          r1, r5
000225a8: ldr          r6, [pc, #0xa8] ; 0xffff9829
000225aa: blx          #0x5754
000225ae: ldr          r5, [pc, #0xa8] ; 0xfffffb11
000225b0: ldr          r3, [pc, #0xa8] ; 0xffff92eb
000225b2: ldr          r0, [pc, #0xac] ; 0xffff97ad
000225b4: ldr          r1, [pc, #0xac] ; 0xffff9097
000225b6: ldr          r2, [pc, #0xb0] ; 0xffff97cb
000225b8: add          r0, pc
000225ba: add          r1, pc
000225bc: add          r5, pc
000225be: add          r3, pc
000225c0: add          r6, pc
000225c2: add          r2, pc
000225c4: str.w        r0, [sb, #0x50]
000225c8: mov          r0, sb
000225ca: str.w        r1, [sb, #0x54]
000225ce: add          r1, sp, #0xc
000225d0: str.w        r5, [sb, #0x40]
000225d4: str.w        r3, [sb, #0x48]
000225d8: str.w        r6, [sb, #0x4c]
000225dc: str.w        r2, [sb, #0x58]
000225e0: bl           #0x1bd68
000225e4: mov          r0, r4
000225e6: ldr          r4, [sp, #0x1c]
000225e8: ldr          r7, [r7]
000225ea: cmp          r4, r7
000225ec: beq          #0x225f2
000225ee: blx          #0x4ee4
000225f2: add          sp, #0x20
000225f4: pop.w        {r4, r5, r6, r7, r8, sb, sl, pc}
000225f8: adds         r2, #0x60
000225fa: movs         r1, r0
000225fc: adr          r7, #0x218
000225fe: movs         r1, r0
00022600: adr          r7, #0x1f8
00022602: movs         r1, r0
00022604: adr          r7, #0x218
00022606: movs         r1, r0
00022608: strh         r2, [r1, #6]
0002260a: movs         r1, r0
0002260c: ldm          r0, {r0, r1, r2, r3, r6, r7}
0002260e: movs         r0, r0
00022610: lsrs         r4, r7
00022612: movs         r1, r0
00022614: subs         r6, r7, r0
00022616: movs         r1, r0
00022618: strh         r0, [r7, #2]
0002261a: movs         r1, r0
0002261c: ldm          r0, {r0, r1, r3, r4, r5, r6}
0002261e: movs         r0, r0
00022620: lsrs         r1, r0
00022622: movs         r1, r0
00022624: strh         r4, [r7]
00022626: movs         r1, r0
00022628: ldm          r0, {r0, r6}
0002262a: movs         r0, r0
0002262c: lsls         r4, r5
0002262e: movs         r1, r0
00022630: strh         r6, [r2]
00022632: movs         r1, r0
00022634: ldm          r0, {r0, r1, r3, r4}
00022636: movs         r0, r0
00022638: lsls         r6, r7
0002263a: movs         r1, r0
0002263c: ldrb         r0, [r2, #0x1f]
0002263e: movs         r1, r0
00022640: stm          r7!, {r0, r2, r4, r6, r7}
00022642: movs         r0, r0
00022644: lsls         r5, r5
00022646: movs         r1, r0
00022648: ldrb         r2, [r4, #0x1e]
0002264a: movs         r1, r0
0002264c: stm          r7!, {r0, r1, r2, r5, r7}
0002264e: movs         r0, r0
00022650: lsls         r4, r2
00022652: movs         r1, r0
00022654: ldr          r0, [sp, #0xa4]
