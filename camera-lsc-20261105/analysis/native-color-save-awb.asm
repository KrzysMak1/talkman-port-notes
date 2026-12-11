00002600: push         {r4, r5, r6, r7, lr}
00002602: mov          r7, r1
00002604: sub          sp, #0x14
00002606: cbz          r0, #0x260c
00002608: cbz          r2, #0x260c
0000260a: cbnz         r1, #0x262e
0000260c: str          r2, [sp, #8]
0000260e: movw         r4, #0x38b
00002612: ldr          r1, [pc, #0x2f8] ; 0x2c44
00002614: ldr          r2, [pc, #0x2f8] ; 0x2d10
00002616: ldr          r3, [pc, #0x2fc] ; 0x3898
00002618: str          r0, [sp, #4]
0000261a: movs         r0, #6
0000261c: str          r4, [sp]
0000261e: str          r7, [sp, #0xc]
00002620: add          r1, pc
00002622: add          r2, pc
00002624: add          r3, pc
00002626: blx          #0x106c
0000262a: movs         r0, #0
0000262c: b            #0x2904
0000262e: movw         r3, #0x312c
00002632: ldr          r4, [r1, r3]
00002634: cbnz         r4, #0x2652
00002636: ldr          r1, [pc, #0x2e0] ; 0x2c1e
00002638: movw         r3, #0x391
0000263c: stm.w        sp, {r3, r4}
00002640: ldr          r2, [pc, #0x2d8] ; 0x2d7d
00002642: movs         r0, #6
00002644: ldr          r3, [pc, #0x2d8] ; 0x3872
00002646: add          r1, pc
00002648: add          r2, pc
0000264a: add          r3, pc
0000264c: blx          #0x106c
00002650: b            #0x262a
00002652: ldr          r5, [r2, #0x14]
00002654: cbnz         r5, #0x2672
00002656: ldr          r1, [pc, #0x2cc] ; 0x2bfe
00002658: movw         r3, #0x397
0000265c: stm.w        sp, {r3, r5}
00002660: ldr          r2, [pc, #0x2c4] ; 0x2e29
00002662: movs         r0, #6
00002664: ldr          r3, [pc, #0x2c4] ; 0x3852
00002666: add          r1, pc
00002668: add          r2, pc
0000266a: add          r3, pc
0000266c: blx          #0x106c
00002670: b            #0x2902
00002672: add.w        r6, r1, #0x10
00002676: mov          r0, r6
00002678: blx          #0x11e0
0000267c: ldr.w        r0, [r5, #0x150]
00002680: str.w        r0, [r4, #0xcb4]
00002684: ldr.w        r1, [r5, #0x150]
00002688: cmp          r1, #0
0000268a: beq.w        #0x28ea
0000268e: vldr         s13, [r5, #0x164]
00002692: vldr         s15, [pc, #0x274]
00002696: vcmpe.f32    s13, #0
0000269a: vmul.f32     s14, s13, s15
0000269e: vmov.f64     d16, #-5.000000e-01
000026a2: vmov.f64     d18, #5.000000e-01
000026a6: vmrs         apsr_nzcv, fpscr
000026aa: vcvt.f64.f32 d17, s14
000026ae: ldrh.w       r0, [r4, #0xd4c]
000026b2: ldrh.w       r3, [r4, #0xd50]
000026b6: ite          pl
000026b8: vmovpl.f64   d19, d18
000026bc: vmovmi.f64   d19, d16
000026c0: ldrh.w       ip, [r4, #0xd54]
000026c4: ldrh.w       lr, [r4, #0xd58]
000026c8: ldrh.w       r2, [r4, #0xd5c]
000026cc: vadd.f64     d0, d17, d19
000026d0: vcvt.s32.f64 s1, d0
000026d4: vmov         r7, s1
000026d8: bfi          r0, r7, #0, #0xc
000026dc: strh.w       r0, [r4, #0xd4c]
000026e0: vldr         s2, [r5, #0x168]
000026e4: vcmpe.f32    s2, #0
000026e8: vmul.f32     s3, s2, s15
000026ec: vmrs         apsr_nzcv, fpscr
000026f0: vcvt.f64.f32 d2, s3
000026f4: ite          pl
000026f6: vmovpl.f64   d3, d18
000026fa: vmovmi.f64   d3, d16
000026fe: vadd.f64     d4, d2, d3
00002702: vcvt.s32.f64 s5, d4
00002706: vmov         r1, s5
0000270a: bfi          r3, r1, #0, #0xc
0000270e: strh.w       r3, [r4, #0xd50]
00002712: vldr         s7, [r5, #0x160]
00002716: vcmpe.f32    s7, #0
0000271a: vmul.f32     s9, s7, s15
0000271e: vmrs         apsr_nzcv, fpscr
00002722: vcvt.f64.f32 d5, s9
00002726: ite          pl
00002728: vmovpl.f64   d6, d18
0000272c: vmovmi.f64   d6, d16
00002730: vadd.f64     d20, d5, d6
00002734: vcvt.s32.f64 s11, d20
00002738: vmov         r7, s11
0000273c: bfi          ip, r7, #0, #0xc
00002740: strh.w       ip, [r4, #0xd54]
00002744: vldr         s13, [r5, #0x170]
00002748: ldrh.w       r7, [r4, #0xd60]
0000274c: vcmpe.f32    s13, #0
00002750: vmul.f32     s14, s13, s15
00002754: vmrs         apsr_nzcv, fpscr
00002758: vcvt.f64.f32 d21, s14
0000275c: ite          pl
0000275e: vmovpl.f64   d22, d18
00002762: vmovmi.f64   d22, d16
00002766: vadd.f64     d23, d21, d22
0000276a: vcvt.s32.f64 s0, d23
0000276e: vmov         r0, s0
00002772: bfi          lr, r0, #0, #0xc
00002776: strh.w       lr, [r4, #0xd58]
0000277a: vldr         s1, [r5, #0x174]
0000277e: ldrh.w       lr, [r4, #0xd68]
00002782: vcmpe.f32    s1, #0
00002786: vmul.f32     s2, s1, s15
0000278a: vmrs         apsr_nzcv, fpscr
0000278e: vcvt.f64.f32 d24, s2
00002792: ite          pl
00002794: vmovpl.f64   d25, d18
00002798: vmovmi.f64   d25, d16
0000279c: vadd.f64     d26, d24, d25
000027a0: vcvt.s32.f64 s3, d26
000027a4: vmov         r1, s3
000027a8: bfi          r2, r1, #0, #0xc
000027ac: strh.w       r2, [r4, #0xd5c]
000027b0: vldr         s4, [r5, #0x16c]
000027b4: ldrh.w       r1, [r4, #0xd64]
000027b8: vcmpe.f32    s4, #0
000027bc: vmul.f32     s6, s4, s15
000027c0: ldrh.w       r2, [r4, #0xd6c]
000027c4: vmrs         apsr_nzcv, fpscr
000027c8: vcvt.f64.f32 d27, s6
000027cc: ite          pl
000027ce: vmovpl.f64   d28, d18
000027d2: vmovmi.f64   d28, d16
000027d6: vadd.f64     d29, d27, d28
000027da: vcvt.s32.f64 s8, d29
000027de: vmov         r3, s8
000027e2: bfi          r7, r3, #0, #0xc
000027e6: strh.w       r7, [r4, #0xd60]
000027ea: vldr         s5, [r5, #0x158]
000027ee: ldrh.w       r7, [r4, #0xd70]
000027f2: vcmpe.f32    s5, #0
000027f6: vmul.f32     s7, s5, s15
000027fa: vmrs         apsr_nzcv, fpscr
000027fe: vcvt.f64.f32 d30, s7
00002802: ite          pl
00002804: vmovpl.f64   d31, d18
00002808: vmovmi.f64   d31, d16
0000280c: vadd.f64     d17, d30, d31
00002810: vcvt.s32.f64 s9, d17
00002814: vmov         r0, s9
00002818: bfi          r1, r0, #0, #0xc
0000281c: strh.w       r1, [r4, #0xd64]
00002820: vldr         s10, [r5, #0x15c]
00002824: ldrh.w       r0, [r4, #0xd10]
00002828: vcmpe.f32    s10, #0
0000282c: vmul.f32     s12, s10, s15
00002830: ldrh.w       r1, [r4, #0xd74]
00002834: bfi          r7, r0, #0, #0xb
00002838: vmrs         apsr_nzcv, fpscr
0000283c: vcvt.f64.f32 d20, s12
00002840: ite          pl
00002842: vmovpl.f64   d19, d18
00002846: vmovmi.f64   d19, d16
0000284a: vadd.f64     d21, d20, d19
0000284e: vcvt.s32.f64 s11, d21
00002852: vmov         ip, s11
00002856: bfi          lr, ip, #0, #0xc
0000285a: strh.w       lr, [r4, #0xd68]
0000285e: vldr         s13, [r5, #0x154]
00002862: strh.w       r7, [r4, #0xd70]
00002866: vcmpe.f32    s13, #0
0000286a: vmul.f32     s15, s13, s15
0000286e: vmrs         apsr_nzcv, fpscr
00002872: vcvt.f64.f32 d7, s15
00002876: it           pl
00002878: vmovpl.f64   d16, d18
0000287c: vadd.f64     d16, d7, d16
00002880: vcvt.s32.f64 s0, d16
00002884: vmov         r3, s0
00002888: bfi          r2, r3, #0, #0xc
0000288c: ldrh.w       r3, [r4, #0xd12]
00002890: strh.w       r2, [r4, #0xd6c]
00002894: addw         r2, r4, #0xdb4
00002898: bfi          r1, r3, #0, #0xb
0000289c: addw         r3, r4, #0xd4c
000028a0: strh.w       r1, [r4, #0xd74]
000028a4: add.w        r1, r4, #0xd80
000028a8: ldrh.w       r7, [r4, #0xd78]
000028ac: ldrb.w       r0, [r4, #0xd7c]
000028b0: ldrh.w       ip, [r4, #0xd14]
000028b4: ldrb.w       lr, [r4, #0xd16]
000028b8: bfi          r7, ip, #0, #0xb
000028bc: bfi          r0, lr, #0, #2
000028c0: strh.w       r7, [r4, #0xd78]
000028c4: strb.w       r0, [r4, #0xd7c]
000028c8: ldr          r7, [r3], #4
000028cc: cmp          r3, r1
000028ce: str          r7, [r2], #4
000028d2: bne          #0x28c8
000028d4: ldr          r0, [r5, #0x14]
000028d6: str.w        r0, [r4, #0xcb0]
000028da: mov          r0, r6
000028dc: ldr          r5, [r5, #0x14]
000028de: str.w        r5, [r4, #0xde8]
000028e2: blx          #0x11ec
000028e6: movs         r0, #1
000028e8: b            #0x2904
000028ea: ldr          r3, [r5, #0x14]
000028ec: movs         r5, #1
000028ee: ldr.w        r2, [r4, #0xcb0]
000028f2: mov          r0, r6
000028f4: cmp          r2, r3
000028f6: itt          ne
000028f8: strne.w      r3, [r4, #0xcb0]
000028fc: strne        r5, [r7, #0x48]
000028fe: blx          #0x11ec
00002902: mov          r0, r5
00002904: add          sp, #0x14
00002906: pop          {r4, r5, r6, r7, pc}
00002908: movs         r0, r0
0000290a: orrs         r0, r0
0000290c: cmp          r4, #0x44
0000290e: movs         r0, r0
00002910: cmp          r5, #0x10
00002912: movs         r0, r0
00002914: subs         r0, #0x98
00002916: movs         r0, r0
00002918: cmp          r4, #0x1e
0000291a: movs         r0, r0
0000291c: cmp          r5, #0x7d
0000291e: movs         r0, r0
00002920: subs         r0, #0x72
00002922: movs         r0, r0
00002924: cmp          r3, #0xfe
00002926: movs         r0, r0
00002928: cmp          r6, #0x29
0000292a: movs         r0, r0
0000292c: subs         r0, #0x52
0000292e: movs         r0, r0
