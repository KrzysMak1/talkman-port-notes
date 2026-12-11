00448418: ldr          r3, [r3, #0xc]
0044841a: blx          r3
0044841c: ldr.w        r2, [sl, #0xc]
00448420: movw         r3, #0x1488
00448424: movw         r1, #0x8d4c
00448428: movt         r1, #0x57
0044842c: ldr          r2, [r2, r3]
0044842e: ldr.w        r3, [sb]
00448432: mov          r0, sb
00448434: ldr          r3, [r3, #0xc]
00448436: blx          r3
00448438: ldr.w        r2, [sl, #0xc]
0044843c: movw         r3, #0x14bc
00448440: movw         r1, #0x8d64
00448444: movt         r1, #0x57
00448448: ldr          r2, [r2, r3]
0044844a: ldr.w        r3, [sb]
0044844e: mov          r0, sb
00448450: ldr          r3, [r3, #0xc]
00448452: blx          r3
00448454: ldr.w        r3, [sl, #0xc]
00448458: movw         r1, #0x8d78
0044845c: movt         r1, #0x57
00448460: mov          r0, sb
00448462: add.w        r3, r3, #0x14c0
00448466: ldr          r2, [r3]
00448468: ldr.w        r3, [sb]
0044846c: ldr          r3, [r3, #0xc]
0044846e: blx          r3
00448470: ldr.w        r2, [sl, #0xc]
00448474: movw         r3, #0x14c4
00448478: movw         r1, #0x8d88
0044847c: movt         r1, #0x57
00448480: ldr          r2, [r2, r3]
00448482: mov          r0, sb
00448484: ldr.w        r3, [sb]
00448488: ldr          r3, [r3, #0xc]
0044848a: blx          r3
0044848c: ldr.w        r3, [sl, #0xc]
00448490: movw         r4, #0x14c8
00448494: vldr         s0, [pc, #0x2ac]
00448498: add          r3, r4
0044849a: movw         r1, #0x8d98
0044849e: movt         r1, #0x57
004484a2: vldr         s1, [r3]
004484a6: ldr.w        r3, [sb]
004484aa: mov          r0, sb
004484ac: vadd.f32     s0, s0, s1
004484b0: ldr          r3, [r3, #0xc]
004484b2: vcvt.s32.f32 s0, s0
004484b6: vmov         r2, s0
004484ba: blx          r3
004484bc: ldr.w        r3, [sl, #0xc]
004484c0: movw         r1, #0x8da8
004484c4: movt         r1, #0x57
004484c8: mov          r0, sb
004484ca: add          r3, r4
004484cc: vldr         s0, [r3]
004484d0: ldr.w        r3, [sb]
004484d4: ldr          r3, [r3, #0x24]
004484d6: blx          r3
004484d8: ldr.w        r2, [sl, #0xc]
004484dc: movw         r3, #0x14d0
004484e0: movw         r1, #0x8dbc
004484e4: movt         r1, #0x57
004484e8: ldrsb        r2, [r2, r3]
004484ea: ldr.w        r3, [sb]
004484ee: mov          r0, sb
004484f0: ldr          r3, [r3, #4]
004484f2: blx          r3
004484f4: ldr.w        r2, [sl, #0xc]
004484f8: movw         r3, #0x14d1
004484fc: movw         r1, #0x8dd8
00448500: movt         r1, #0x57
00448504: ldrsb        r2, [r2, r3]
00448506: ldr.w        r3, [sb]
0044850a: mov          r0, sb
0044850c: ldr          r3, [r3, #4]
0044850e: blx          r3
00448510: ldr.w        r2, [sl, #0xc]
00448514: movw         r3, #0x14d4
00448518: movw         r1, #0x8df4
0044851c: movt         r1, #0x57
00448520: add          r3, r2
00448522: mov          r0, sb
00448524: vldr         s0, [r3]
00448528: ldr.w        r3, [sb]
0044852c: ldr          r3, [r3, #0x24]
0044852e: blx          r3
00448530: ldr.w        r2, [sl, #0xc]
00448534: movw         r3, #0x14d8
00448538: movw         r1, #0x8e10
0044853c: movt         r1, #0x57
00448540: add          r3, r2
00448542: mov          r0, sb
00448544: vldr         s0, [r3]
00448548: ldr.w        r3, [sb]
0044854c: ldr          r3, [r3, #0x24]
0044854e: blx          r3
00448550: ldr.w        r2, [sl, #0xc]
00448554: movw         r3, #0x14dc
00448558: movw         r1, #0x8e2c
0044855c: movt         r1, #0x57
00448560: add          r3, r2
00448562: mov          r0, sb
00448564: vldr         s0, [r3]
00448568: ldr.w        r3, [sb]
0044856c: ldr          r3, [r3, #0x24]
0044856e: blx          r3
00448570: ldr.w        r3, [sl, #0xc]
00448574: movw         r1, #0x8e48
00448578: movt         r1, #0x57
0044857c: mov          r0, sb
0044857e: add.w        r3, r3, #0x14e0
00448582: vldr         s0, [r3]
00448586: ldr.w        r3, [sb]
0044858a: ldr          r3, [r3, #0x24]
0044858c: blx          r3
0044858e: ldr.w        r2, [sl, #0xc]
00448592: movw         r3, #0x148c
00448596: movw         r1, #0x8e64
0044859a: movt         r1, #0x57
0044859e: ldr          r2, [r2, r3]
004485a0: ldr.w        r3, [sb]
004485a4: mov          r0, sb
004485a6: ldr          r3, [r3, #0xc]
004485a8: blx          r3
004485aa: ldr.w        r2, [sl, #0xc]
004485ae: movw         r3, #0x1490
004485b2: movw         r1, #0x8e70
004485b6: movt         r1, #0x57
004485ba: ldr          r2, [r2, r3]
004485bc: ldr.w        r3, [sb]
004485c0: mov          r0, sb
004485c2: ldr          r3, [r3, #0xc]
004485c4: blx          r3
004485c6: ldr.w        r2, [sl, #0xc]
004485ca: movw         r3, #0x1494
004485ce: movw         r1, #0x8e7c
004485d2: movt         r1, #0x57
004485d6: ldr          r2, [r2, r3]
004485d8: ldr.w        r3, [sb]
004485dc: mov          r0, sb
004485de: ldr          r3, [r3, #0xc]
004485e0: blx          r3
004485e2: ldr.w        r2, [sl, #0xc]
004485e6: movw         r3, #0x1498
004485ea: movw         r1, #0x8e8c
004485ee: movt         r1, #0x57
004485f2: ldr          r2, [r2, r3]
004485f4: ldr.w        r3, [sb]
004485f8: mov          r0, sb
004485fa: ldr          r3, [r3, #0xc]
004485fc: blx          r3
004485fe: ldr.w        r2, [sl, #0xc]
00448602: movw         r3, #0x149c
00448606: movw         r1, #0x8e9c
0044860a: movt         r1, #0x57
0044860e: ldr          r2, [r2, r3]
00448610: ldr.w        r3, [sb]
00448614: mov          r0, sb
00448616: ldr          r3, [r3, #0xc]
00448618: blx          r3
0044861a: ldr.w        r3, [sl, #0xc]
0044861e: movw         r1, #0x8ea8
00448622: movt         r1, #0x57
00448626: mov          r0, sb
00448628: add.w        r3, r3, #0x14a0
0044862c: ldr          r2, [r3]
0044862e: ldr.w        r3, [sb]
00448632: ldr          r3, [r3, #0xc]
00448634: blx          r3
00448636: ldr.w        r2, [sl, #0xc]
0044863a: movw         r3, #0x14a4
0044863e: movw         r1, #0x8eb8
00448642: movt         r1, #0x57
00448646: ldr          r2, [r2, r3]
00448648: ldr.w        r3, [sb]
0044864c: mov          r0, sb
0044864e: ldr          r3, [r3, #0xc]
00448650: blx          r3
00448652: ldr.w        r2, [sl, #0xc]
00448656: movw         r3, #0x14a8
0044865a: movw         r1, #0x8ec8
0044865e: movt         r1, #0x57
00448662: ldr          r2, [r2, r3]
00448664: ldr.w        r3, [sb]
00448668: mov          r0, sb
0044866a: ldr          r3, [r3, #0xc]
0044866c: blx          r3
0044866e: ldr.w        r2, [sl, #0xc]
00448672: movw         r3, #0x14ac
00448676: movw         r1, #0x8ed8
0044867a: movt         r1, #0x57
0044867e: ldr          r2, [r2, r3]
00448680: ldr.w        r3, [sb]
00448684: mov          r0, sb
00448686: ldr          r3, [r3, #0xc]
00448688: blx          r3
0044868a: ldr.w        r2, [sl, #0xc]
0044868e: movw         r3, #0x14b0
00448692: movw         r1, #0x8ee8
00448696: movt         r1, #0x57
0044869a: ldr          r2, [r2, r3]
0044869c: ldr.w        r3, [sb]
004486a0: mov          r0, sb
004486a2: ldr          r3, [r3, #0xc]
004486a4: blx          r3
004486a6: ldr.w        r2, [sl, #0xc]
004486aa: movw         r3, #0x14b4
004486ae: movw         r1, #0x8ef8
004486b2: movt         r1, #0x57
004486b6: ldr          r2, [r2, r3]
004486b8: ldr.w        r3, [sb]
004486bc: mov          r0, sb
004486be: ldr          r3, [r3, #0xc]
004486c0: blx          r3
004486c2: ldr.w        r2, [sl, #0xc]
004486c6: movw         r3, #0x14b8
004486ca: movw         r1, #0x8f08
004486ce: movt         r1, #0x57
004486d2: ldr          r2, [r2, r3]
004486d4: ldr.w        r3, [sb]
004486d8: mov          r0, sb
004486da: ldr          r3, [r3, #0xc]
004486dc: blx          r3
004486de: ldr.w        r3, [sl, #0x14]
004486e2: ldr          r3, [r3, #4]
004486e4: ldr          r6, [r3, #0x18]
004486e6: ldr          r3, [r6]
004486e8: mov          r0, r6
004486ea: ldr          r3, [r3, #0xc]
004486ec: blx          r3
004486ee: ldr          r3, [r6]
004486f0: mov          r4, r0
004486f2: mov          r0, r6
