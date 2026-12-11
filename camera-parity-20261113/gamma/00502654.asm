00502654: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00502658: add.w        fp, sp, #0x18
0050265c: vpush        {d8, d9}
00502660: bl           #0x4018dc
00502664: sub          sp, #0x6c
00502666: mov          r6, r0
00502668: ldr          r3, [r6]
0050266a: ldr.w        r8, [r0, #4]
0050266e: mov          r5, r1
00502670: ldr          r3, [r3, #0xc]
00502672: blx          r3
00502674: ldrb.w       r3, [r8, #0x2c]
00502678: movs         r4, #0
0050267a: mov          sb, r4
0050267c: cmp          r3, #0
0050267e: beq.w        #0x5028a6
00502682: movs         r3, #0
00502684: strb.w       r3, [sp, #9]
00502688: ldr          r3, [r6, #4]
0050268a: ldr          r0, [pc, #0x254] ; 0x81500009
0050268c: add.w        r1, sp, #9
00502690: ldr          r2, [r3, #0x28]
00502692: bl           #0x43c318
00502696: mov          r4, r0
00502698: cmp          r4, #0
0050269a: bne.w        #0x5028ce
0050269e: ldrb.w       r3, [sp, #9]
005026a2: cbz          r3, #0x5026f8
005026a4: ldr          r5, [r6, #4]
005026a6: movs         r3, #0
005026a8: ldr          r0, [pc, #0x278] ; 0x80100108
005026aa: strb.w       r3, [sp, #8]
005026ae: ldr          r2, [r5, #0x28]
005026b0: add          r1, sp, #8
005026b2: bl           #0x43c318
005026b6: mov          r4, r0
005026b8: cmp          r4, #0
005026ba: bne.w        #0x5028aa
005026be: ldrb.w       r3, [sp, #8]
005026c2: cbz          r3, #0x5026f2
005026c4: ldr          r3, [r6, #4]
005026c6: add          r0, sp, #0xc
005026c8: ldr          r1, [r3, #0x28]
005026ca: bl           #0x43c27c
005026ce: ldr          r3, [sp, #0xc]
005026d0: cbz          r3, #0x5026ee
005026d2: cbnz         r0, #0x5026ee
005026d4: mov          r0, r3
005026d6: ldr          r3, [r3]
005026d8: ldr          r1, [pc, #0x244] ; 0x80100109
005026da: add          r2, sp, #0x38
005026dc: ldr          r3, [r3, #0x20]
005026de: blx          r3
005026e0: mov          r4, r0
005026e2: cmp          r4, #0
005026e4: bne.w        #0x5028aa
005026e8: movs         r3, #1
005026ea: strb         r3, [r5, #4]
005026ec: b            #0x50288c
005026ee: movs         r4, #0xd
005026f0: b            #0x5028aa
005026f2: strb.w       sb, [r5, #4]
005026f6: b            #0x5028aa
005026f8: ldr          r3, [r5]
005026fa: vldr         s16, [pc, #0x220]
005026fe: vldr         d9, [pc, #0x214]
00502702: ldr.w        r3, [r3, #0x49c]
00502706: add          r1, sp, #0x10
00502708: mov          r0, r5
0050270a: movs         r7, #1
0050270c: blx          r3
0050270e: mov          r4, r0
00502710: cmp          r4, #0
00502712: bne.w        #0x5028ce
00502716: ldr          r3, [sp, #0x10]
00502718: cbz          r3, #0x502732
0050271a: cmp          r3, #8
0050271c: beq          #0x502732
0050271e: add          r2, sp, #0x38
00502720: mov          r1, r5
00502722: mov          r0, r6
00502724: bl           #0x501ebc
00502728: mov          r4, r0
0050272a: cmp          r4, #0
0050272c: beq.w        #0x50288c
00502730: b            #0x5028ce
00502732: ldr          r3, [r5]
00502734: add          r1, sp, #0x30
00502736: mov          r0, r5
00502738: ldr.w        r3, [r3, #0x494]
0050273c: blx          r3
0050273e: mov          r4, r0
00502740: cmp          r4, #0
00502742: bne.w        #0x5028ce
00502746: vldr         s8, [sp, #0x30]
0050274a: vcmp.f32     s8, #0
0050274e: vmrs         apsr_nzcv, fpscr
00502752: beq          #0x502770
00502754: add          r1, sp, #0x38
00502756: bl           #0x501e4c
0050275a: vldr         d0, [pc, #0x1b0]
0050275e: vcvt.f64.f32 d2, s8
00502762: vldr         d1, [pc, #0x1a0]
00502766: vmul.f64     d0, d2, d0
0050276a: vdiv.f64     d9, d0, d1
0050276e: b            #0x502844
00502770: movs         r3, #0
00502772: str          r3, [sp, #0xc]
00502774: ldr          r3, [r5]
00502776: add          r1, sp, #0xc
00502778: mov          r0, r5
0050277a: ldr.w        r3, [r3, #0x4e4]
0050277e: blx          r3
00502780: mov          r4, r0
00502782: cmp          r4, #0
00502784: bne.w        #0x5028ce
00502788: ldr          r3, [sp, #0xc]
0050278a: vldr         s1, [pc, #0x174]
0050278e: cmp          r3, #0xc8
00502790: it           gt
00502792: movgt        r3, #0xc8
00502794: movs         r4, #0
00502796: vmov         s0, r3
0050279a: cmp          r4, #0
0050279c: vcvt.f32.s32 s0, s0
005027a0: vdiv.f32     s16, s0, s1
005027a4: bne.w        #0x5028ce
005027a8: ldrb.w       r3, [r8, #0x2e]
005027ac: cmp          r3, #0
005027ae: beq          #0x502840
005027b0: ldr          r3, [r5]
005027b2: add          r2, sp, #8
005027b4: add          r1, sp, #0xc
005027b6: ldr          r3, [r3]
005027b8: mov          r0, r5
005027ba: blx          r3
005027bc: mov          r4, r0
005027be: cmp          r4, #0
005027c0: bne.w        #0x5028ce
005027c4: ldr          r3, [sp, #0xc]
005027c6: cmp          r3, #0x14
005027c8: blo          #0x5027dc
005027ca: ldrb.w       r3, [sp, #8]
005027ce: cbnz         r3, #0x5027dc
005027d0: ldr          r1, [pc, #0x128] ; 0x582658 AEC not converged.
005027d2: ldr          r0, [pc, #0x124] ; 0x5ec078
005027d4: movs         r7, #0
005027d6: bl           #0x426700
005027da: b            #0x502840
005027dc: ldr          r3, [r6, #4]
005027de: add          r0, sp, #0x18
005027e0: ldr          r1, [r3, #0x28]
005027e2: bl           #0x43c27c
005027e6: mov          r4, r0
005027e8: cmp          r4, #0
005027ea: bne          #0x5028ce
005027ec: ldr          r3, [sp, #0x18]
005027ee: add          r1, sp, #0x14
005027f0: mov          r0, r3
005027f2: ldr          r3, [r3]
005027f4: ldr          r3, [r3, #4]
005027f6: blx          r3
005027f8: mov          r4, r0
005027fa: cmp          r4, #0
005027fc: bne          #0x5028ce
005027fe: ldr          r1, [sp, #0x14]
00502800: movw         r3, #0x66d0
00502804: movw         r0, #0x4218
00502808: adds         r2, r1, r3
0050280a: movw         r3, #0x66cc
0050280e: ldrb         r3, [r1, r3]
00502810: cmp          r3, #0
00502812: beq          #0x502896
00502814: cmp          r3, #1
00502816: it           ne
00502818: movne        r4, #0xe
0050281a: bne          #0x5028ce
0050281c: str          r2, [sp]
0050281e: add          r2, sp, #0x38
00502820: adds         r3, r1, r0
00502822: mov          r1, r5
00502824: mov          r0, r6
00502826: bl           #0x5029cc
0050282a: mov          r4, r0
0050282c: cbnz         r4, #0x50283a
0050282e: add          r2, sp, #0x38
00502830: mov          r1, r5
00502832: mov          r0, r6
00502834: bl           #0x502b1c
00502838: movs         r4, #0
0050283a: cmp          r4, #0
0050283c: bne          #0x5028ce
0050283e: movs         r7, #1
00502840: vldr         s8, [sp, #0x30]
00502844: vldr         d2, [pc, #0xa8]
00502848: vcvt.f64.f32 d3, s16
0050284c: vldr         d5, [pc, #0x98]
00502850: vsub.f64     d2, d3, d2
00502854: vabs.f64     d2, d2
00502858: vcmpe.f64    d2, d5
0050285c: vmrs         apsr_nzcv, fpscr
00502860: bgt          #0x50287c
00502862: vldr         s4, [pc, #0x80]
00502866: vsub.f32     s4, s8, s4
0050286a: vabs.f32     s4, s4
0050286e: vcvt.f64.f32 d2, s4
00502872: vcmpe.f64    d2, d5
00502876: vmrs         apsr_nzcv, fpscr
0050287a: ble          #0x50288a
0050287c: add          r1, sp, #0x38
0050287e: vmov.f64     d1, d9
00502882: vmov.f32     s0, s16
00502886: bl           #0x502398
0050288a: cbz          r7, #0x5028aa
0050288c: add          r1, sp, #0x38
0050288e: mov          r0, r6
00502890: bl           #0x502be8
00502894: b            #0x5028aa
00502896: str          r2, [sp]
00502898: add          r2, sp, #0x38
0050289a: adds         r3, r1, r0
0050289c: mov          r1, r5
0050289e: mov          r0, r6
005028a0: bl           #0x502928
005028a4: b            #0x50282a
005028a6: strb.w       sb, [r8, #4]
005028aa: ldr.w        r1, [r8, #0x28]
005028ae: movs         r3, #0
005028b0: add          r0, sp, #0xc
005028b2: strb.w       sb, [r8, #0x2d]
005028b6: strb.w       sb, [r8, #0x2f]
005028ba: str          r3, [sp, #0xc]
005028bc: bl           #0x43c2b0
005028c0: ldr          r3, [sp, #0xc]
005028c2: ldr          r1, [pc, #0x1c] ; 0x81500009
005028c4: movs         r2, #0
005028c6: mov          r0, r3
005028c8: ldr          r3, [r3]
005028ca: ldr          r3, [r3, #0xc]
005028cc: blx          r3
005028ce: mov          r0, r4
005028d0: add          sp, #0x6c
005028d2: bl           #0x4018f4
005028d6: vpop         {d8, d9}
005028da: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
