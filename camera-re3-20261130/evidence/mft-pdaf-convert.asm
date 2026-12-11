10032580: adds     r0, #0x10
10032582: ldrh     r3, [r6, #0x26]
10032584: add.w    r8, sp, #0x70
10032588: add.w    sb, sp, #0x678
1003258c: strh.w   r3, [sp, #0x12]
10032590: ldrh     r3, [r6, #0x30]
10032592: add.w    sl, sp, #0x70
10032596: add      r4, sp, #0x378
10032598: strh.w   r3, [sp, #0x1c]
1003259c: ldrh     r3, [r6, #0x32]
1003259e: add      r7, sp, #0x378
100325a0: mov.w    r5, #0x200
100325a4: strh.w   r3, [sp, #0x1e]
100325a8: ldr      r3, [r6, #0x34]
100325aa: str      r3, [sp, #0x20]
100325ac: ldr      r3, [r6, #0x3c]
100325ae: str      r3, [sp, #0x24]
100325b0: ldr      r3, [r6, #0x40]
100325b2: str      r3, [sp, #0x28]
100325b4: ldr      r3, [r6, #0x44]
100325b6: str      r3, [sp, #0x2c]
100325b8: ldr      r3, [r6, #0x48]
100325ba: str      r3, [sp, #0x30]
100325bc: ldr.w    r3, [sp, #0xcac]
100325c0: str      r3, [sp, #0x34]
100325c2: ldrh.w   r3, [r6, #0x50]
100325c6: strh.w   r3, [sp, #0x38]
100325ca: ldrh.w   r3, [r6, #0x52]
100325ce: strh.w   r3, [sp, #0x3a]
100325d2: ldr      r3, [r6, #0x54]
100325d4: str      r3, [sp, #0x3c]
100325d6: ldr      r3, [r6, #0x58]
100325d8: str      r3, [sp, #0x40]
100325da: ldr      r3, [r6, #0x5c]
100325dc: str      r3, [sp, #0x44]
100325de: ldr      r3, [r6, #0x60]
100325e0: movs     r6, #0
100325e2: str      r3, [sp, #0x48]
100325e4: add.w    r1, r0, r8
100325e8: ldrb     r3, [r1, #8]
100325ea: str.w    r3, [r0, sb]
100325ee: add.w    r3, r0, sl
100325f2: ldrb     r2, [r3, #0xa]
100325f4: ldrb     r3, [r1, #9]
100325f6: lsls     r3, r3, #2
100325f8: orr.w    r2, r3, r2, lsr #6
100325fc: mov      r3, r2
100325fe: bfc      r3, #0, #9
10032602: cmp      r3, r5
10032604: bne      #0x10032614
10032606: orr.w    r3, r2, lr
1003260a: str      r3, [r0, r4]
1003260c: cmn      r3, r5
1003260e: bne      #0x10032616
10032610: str      r6, [r0, r4]
10032612: b        #0x10032616
10032614: str      r2, [r0, r7]
10032616: adds     r0, r0, #4
10032618: cmp.w    r0, #0x300
1003261c: blo      #0x100325e4
1003261e: ldr      r6, [sp]
10032620: movs     r7, #0
10032622: ldr      r3, [r6, #0x78]
10032624: cmp      r3, #0
10032626: beq      #0x100326f6
10032628: mov      r8, r7
1003262a: ldr      r3, [r6, #0x7c]
1003262c: cmp      r3, #0
1003262e: beq      #0x100326de
10032630: add.w    sl, r8, #1
10032634: mov.w    lr, #0
10032638: ldrh.w   r4, [r6, #0x88]
1003263c: ldrh.w   r2, [r6, #0x84]
10032640: add.w    r3, r8, lr, lsl #4
10032644: uxth     r5, r3
10032646: ldrh.w   r0, [r6, #0x8a]
1003264a: ldrh.w   r1, [r6, #0x86]
1003264e: mla      r3, r4, r8, r2
10032652: add.w    sb, lr, #1
10032656: mla      r2, sl, r4, r2
1003265a: strh.w   r3, [sp, #0x14]
1003265e: mla      r3, r0, lr, r1
10032662: movs     r4, #0
10032664: strh.w   r2, [sp, #0x18]
10032668: strh.w   r3, [sp, #0x16]
1003266c: mla      r3, sb, r0, r1
10032670: add      r0, sp, #8
10032672: strh.w   r3, [sp, #0x1a]
10032676: add      r3, sp, #0x378
10032678: ldr.w    r2, [r3, r5, lsl #2]
1003267c: add.w    r3, sp, #0x678
10032680: ldr.w    r5, [r3, r5, lsl #2]
10032684: strd     r2, r5, [sp, #8]
10032688: bl       #0x1003d1ec
1003268c: mvns     r3, r4
1003268e: cmp      r0, r3
10032690: beq      #0x100326c2
10032692: add      r1, sp, #0x50
10032694: add      r0, sp, #8
10032696: bl       #0x1003d32c
1003269a: add      r1, sp, #0x58
1003269c: add      r0, sp, #8
1003269e: bl       #0x1003d58c
100326a2: ldr      r1, [sp, #0x58]
100326a4: cmp.w    r1, #0x400
100326a8: blo      #0x100326ae
100326aa: movs     r3, #0
100326ac: b        #0x100326b2
100326ae: mvn      r3, #0
100326b2: ldr      r2, [sp, #8]
100326b4: strb.w   r3, [sp, #0x54]
100326b8: ldrd     r4, r3, [sp, #0x50]
100326bc: strd     r3, r1, [sp, #0x64]
100326c0: str      r2, [sp, #0x6c]
100326c2: ldr      r3, [r6, #0x14]
100326c4: asrs     r2, r4, #0xd
100326c6: uxth.w   lr, sb
100326ca: str.w    r2, [r3, r7, lsl #2]
100326ce: ldr      r3, [r6, #0x20]
100326d0: str.w    r5, [r3, r7, lsl #2]
100326d4: adds     r3, r7, #1
100326d6: uxth     r7, r3
100326d8: ldr      r3, [r6, #0x7c]
100326da: cmp      lr, r3
100326dc: blo      #0x10032638
100326de: ldrd     r2, r3, [r6, #0x78]
100326e2: mul      r3, r2, r3
100326e6: str      r3, [r6, #0x10]
100326e8: str      r3, [r6, #0x1c]
100326ea: add.w    r3, r8, #1
100326ee: uxth.w   r8, r3
100326f2: cmp      r8, r2
100326f4: blo      #0x1003262a
100326f6: movs     r0, #1
100326f8: addw     sp, sp, #0x978
100326fc: bl       #0x10001d1c
10032700: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp}
10032704: ldr      pc, [sp], #0x14
10032708: mcr2     p15, #0, pc, c0, c15, #7
1003270c: push.w   {r4, r5, r6, r7, fp, lr}
10032710: add.w    fp, sp, #0x10
10032714: vpush    {d8, d9}
10032718: movw     r3, #0xf008
1003271c: movt     r3, #0x1007 ; =1007f008 .rdata:1007f008
10032720: mov      r7, r0
10032722: adds     r0, #0x64
10032724: ldr      r3, [r3]
10032726: mov      r6, r2
10032728: blx      r3
1003272a: ldrd     r4, r5, [r7, #0x28]
1003272e: vldr     s18, [r7, #0x70]
10032732: vldr     s19, [r7, #0x74]
10032736: ldrd     r3, r1, [r7, #0x78]
1003273a: vmov     s0, r4
1003273e: vmov     s1, r5
10032742: vldr     s4, [r7, #0x68]
10032746: vldr     s5, [r7, #0x6c]
1003274a: vcvt.f32.s32 s9, s0
1003274e: vcvt.f32.s32 s11, s1
10032752: vldr     d0, [pc, #0xa8]
10032756: vcvt.f64.f32 d1, s18
1003275a: vcvt.f64.f32 d3, s19
1003275e: vmov     s8, r4
10032762: vmul.f64 d1, d1, d0
10032766: vmov     s10, r5
1003276a: vmov     s14, r3
1003276e: vmov     s15, r1
10032772: vcvt.f64.f32 d8, s4
10032776: vcvt.f64.f32 d6, s5
1003277a: vmul.f64 d2, d3, d0
