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
1003277e: vmul.f32 s6, s9, s18
10032782: vmul.f32 s7, s11, s19
10032786: vcvt.f64.s32 d4, s8
1003278a: vsub.f64 d1, d8, d1
1003278e: vcvt.f64.s32 d5, s10
10032792: vcvt.f32.u32 s0, s14
10032796: vcvt.f32.u32 s1, s15
1003279a: vsub.f64 d2, d6, d2
1003279e: vmul.f64 d1, d1, d4
100327a2: vdiv.f32 s0, s6, s0
100327a6: vdiv.f32 s1, s7, s1
100327aa: vmul.f64 d2, d2, d5
100327ae: vcvt.u32.f64 s2, d1
100327b2: vcvt.u32.f64 s3, d2
100327b6: vcvt.u32.f32 s0, s0
100327ba: vcvt.u32.f32 s1, s1
100327be: vmov     r0, s3
100327c2: vmov     r3, s0
100327c6: vmov     r2, s1
100327ca: vmov     r1, s2
100327ce: strh.w   r0, [r7, #0x86]
100327d2: strh.w   r3, [r7, #0x88]
100327d6: strh.w   r2, [r7, #0x8a]
100327da: strh.w   r1, [r7, #0x84]
100327de: cbnz     r6, #0x100327ee
100327e0: movs     r3, #0
100327e2: strb.w   r3, [r7, #0x8c]
100327e6: vpop     {d8, d9}
100327ea: pop.w    {r4, r5, r6, r7, fp, pc}
100327ee: movs     r3, #1
100327f0: strb.w   r3, [r7, #0x8c]
100327f4: vpop     {d8, d9}
100327f8: pop.w    {r4, r5, r6, r7, fp, pc}
100327fc: movs     r0, r0
100327fe: movs     r0, r0
10032800: movs     r0, r0
10032802: subs     r7, #0xe0
10032804: push.w   {r3, r4, r5, r6, fp, lr}
10032808: add.w    fp, sp, #0x10
1003280c: mov      r4, r0
1003280e: movs     r3, #8
10032810: strh     r3, [r4, #0x30]
10032812: movs     r3, #6
10032814: strh     r3, [r4, #0x32]
10032816: mvn      r3, #0
1003281a: str      r3, [r4, #0x38]
1003281c: ldrh.w   r0, [r1, #0x80]
10032820: ldrh.w   r3, [r1, #0xb6]
10032824: cbz      r0, #0x1003286a
10032826: movs     r2, #0
10032828: cbz      r0, #0x1003286a
1003282a: adds     r5, r3, r1
1003282c: ldrh     r3, [r5, #2]
1003282e: cmp      r3, #1
10032830: beq      #0x1003283c
10032832: adds     r2, r2, #1
10032834: adds     r5, #8
10032836: cmp      r2, r0
10032838: blt      #0x1003282c
1003283a: b        #0x1003286a
1003283c: ldrh     r3, [r5, #4]
1003283e: str      r3, [r4, #0x38]
10032840: cmp      r3, #0
10032842: ble      #0x1003286a
10032844: movs     r6, #0
10032846: ldrh     r3, [r5]
10032848: add.w    r2, r3, r6, lsl #1
1003284c: adds     r1, r2, r5
1003284e: ldrb     r1, [r1, #1]
10032850: ldrb     r0, [r2, r5]
10032852: ldr      r3, [r4, #0x34]
10032854: orr.w    r2, r1, r0, lsl #8
10032858: str.w    r2, [r3, r6, lsl #2]
1003285c: ldrh     r1, [r4, #0x32]
1003285e: ldrh     r2, [r4, #0x30]
10032860: adds     r6, r6, #1
10032862: mul      r3, r1, r2
10032866: cmp      r6, r3
10032868: blt      #0x10032846
1003286a: ldrh     r2, [r4, #0x32]
1003286c: ldrh     r3, [r4, #0x30]
1003286e: movs     r1, #0
10032870: mul      r3, r2, r3
10032874: cmp      r3, #0
10032876: ble      #0x10032894
10032878: movs     r0, #0
1003287a: movs     r5, #0
1003287c: ldr      r3, [r4, #0x3c]
1003287e: str.w    r5, [r3, r0, lsl #2]
10032882: adds     r3, r1, #1
10032884: ldrh     r2, [r4, #0x32]
10032886: uxth     r1, r3
10032888: ldrh     r3, [r4, #0x30]
1003288a: mov      r0, r1
1003288c: mul      r3, r2, r3
10032890: cmp      r1, r3
10032892: blt      #0x1003287c
10032894: ldrh     r3, [r4, #0x30]
10032896: movs     r0, #0
10032898: cbz      r3, #0x100328b8
1003289a: movs     r1, #0
1003289c: add.w    r3, r1, r1, lsl #2
100328a0: lsls     r3, r3, #7
100328a2: add.w    r2, r3, #0x1b0
100328a6: ldr      r3, [r4, #0x40]
100328a8: strh.w   r2, [r3, r0, lsl #1]
100328ac: adds     r3, r1, #1
100328ae: uxth     r0, r3
100328b0: ldrh     r3, [r4, #0x30]
100328b2: mov      r1, r0
100328b4: cmp      r0, r3
100328b6: blo      #0x1003289c
100328b8: ldrh     r3, [r4, #0x32]
100328ba: movs     r0, #0
100328bc: cbz      r3, #0x100328e2
100328be: movs     r1, #0
100328c0: add.w    r3, r1, r1, lsl #2
100328c4: lsls     r3, r3, #7
100328c6: add.w    r2, r3, #0x198
100328ca: ldr      r3, [r4, #0x44]
100328cc: strh.w   r2, [r3, r0, lsl #1]
100328d0: adds     r3, r1, #1
100328d2: uxth     r0, r3
100328d4: ldrh     r3, [r4, #0x32]
100328d6: mov      r1, r0
100328d8: cmp      r0, r3
100328da: blo      #0x100328c0
100328dc: movs     r0, #0
100328de: pop.w    {r3, r4, r5, r6, fp, pc}
100328e2: movs     r0, #0
100328e4: pop.w    {r3, r4, r5, r6, fp, pc}
