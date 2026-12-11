000280d0: add.w        fp, r5, r0
000280d4: adds         r2, r5, r6
000280d6: ldrb         r0, [r7]
000280d8: cmp          r0, #1
000280da: bne.w        #0x2828e
000280de: add.w        r0, r4, #0xc
000280e2: str          r0, [sp, #0x28]
000280e4: movw         r0, #0x4398
000280e8: vldr         s0, [fp]
000280ec: add          r0, r5
000280ee: str          r0, [sp, #0x30]
000280f0: movw         r1, #0x8fc
000280f4: mov          r6, r2
000280f6: vldr         s2, [r0]
000280fa: mov          r0, sb
000280fc: add.w        r7, r4, #0x20
00028100: str          r7, [sp, #0x24]
00028102: str.w        fp, [sp, #0x34]
00028106: vcvt.f32.u32 s20, s0
0002810a: vcvt.f32.u32 s22, s2
0002810e: str          r6, [sp, #0x2c]
00028110: blx          #0x6d68
00028114: ldr          r0, [pc, #0x2a4]
00028116: add          r2, sp, #0x58
00028118: ldr          r1, [r6]
0002811a: add          r0, pc
0002811c: stm.w        r2, {r1, r8, sl}
00028120: ldr          r0, [r0]
00028122: strd         r0, sl, [sp, #0x64]
00028126: add          r0, sp, #0x58
00028128: str.w        sb, [sp, #0x6c]
0002812c: blx          #0x7a1c
00028130: vldr         s0, [pc, #0x244]
00028134: vmov.f32     s24, #4.000000e+00
00028138: vmov.f32     s26, #2.500000e-01
0002813c: ldr.w        r8, [pc, #0x280]
00028140: vmul.f32     s0, s20, s0
00028144: ldr          r6, [pc, #0x27c]
00028146: vmov.f32     s28, #1.600000e+01
0002814a: add.w        fp, sb, #0x478
0002814e: add          r8, pc
00028150: add          r6, pc
00028152: mov          sb, r7
00028154: vmul.f32     s20, s0, s22
00028158: vmov.f32     s22, #5.000000e-01
0002815c: vldr         s0, [fp, #-0xc]
00028160: movs         r0, #3
00028162: vldr         s30, [fp]
00028166: mov          r1, r6
00028168: vmul.f32     s21, s20, s0
0002816c: ldr          r2, [pc, #0x270]
0002816e: vcvt.f64.f32 d16, s0
00028172: mov          r3, sl
00028174: add          r2, pc
00028176: vcvt.f64.f32 d17, s30
0002817a: vcvt.u32.f32 s0, s21
0002817e: vstr         d17, [sp, #8]
00028182: vstr         d16, [sp, #0x10]
00028186: vstr         s0, [sp]
0002818a: blx          #0x6d98
0002818e: vldr         s2, [r8]
00028192: vcvt.u32.f32 s4, s21
00028196: ldr          r0, [sp, #0x38]
00028198: vmul.f32     s6, s20, s2
0002819c: ldrb         r0, [r0]
0002819e: cmp          r0, #0
000281a0: vadd.f32     s0, s6, s22
000281a4: vcvt.u32.f32 s0, s0
000281a8: beq          #0x281b8
000281aa: vcvt.u32.f32 s0, s6
000281ae: vmov.f32     s30, s24
000281b2: vmov         r0, s0
000281b6: b            #0x28218
000281b8: vmov         r1, s4
000281bc: vmov         r0, s0
000281c0: vcmpe.f32    s30, s24
000281c4: vmrs         apsr_nzcv, fpscr
000281c8: ble          #0x281e2
000281ca: vcvt.f32.u32 s2, s4
000281ce: vmul.f32     s2, s30, s2
000281d2: vmov.f32     s30, s24
000281d6: vmul.f32     s2, s2, s26
000281da: vcvt.u32.f32 s2, s2
000281de: vmov         r1, s2
000281e2: cmp          r1, r0
000281e4: bls          #0x2820a
000281e6: vmov         s2, r1
000281ea: vcvt.f32.u32 s2, s2
000281ee: vcvt.f32.u32 s0, s0
000281f2: vmul.f32     s2, s30, s2
000281f6: vdiv.f32     s30, s2, s0
000281fa: vcmpe.f32    s30, s28
000281fe: vmrs         apsr_nzcv, fpscr
00028202: it           gt
00028204: vmovgt.f32   s30, s28
00028208: b            #0x2820c
0002820a: mov          r0, r1
0002820c: vmov         s0, r0
00028210: vcvt.f32.u32 s0, s0
00028214: vdiv.f32     s2, s0, s20
00028218: vcvt.f64.f32 d16, s2
0002821c: ldr          r2, [pc, #0x1c4]
0002821e: str.w        r0, [sb]
00028222: add.w        r7, sl, #1
00028226: add          r2, pc
00028228: mov          r1, r6
0002822a: mov          r3, sl
0002822c: vcvt.f64.f32 d17, s30
00028230: vstr         s30, [sb, #-0x14]
00028234: str          r7, [r4, #0x3c]
00028236: vstr         d17, [sp, #8]
0002823a: vstr         d16, [sp, #0x10]
0002823e: str          r0, [sp]
00028240: movs         r0, #3
00028242: blx          #0x6d98
00028246: add.w        fp, fp, #4
0002824a: add.w        r8, r8, #4
0002824e: add.w        sb, sb, #4
00028252: mov          sl, r7
00028254: cmp          r7, #3
00028256: bne.w        #0x2815c
0002825a: ldr          r0, [sp, #0x24]
0002825c: add          r1, sp, #0x40
0002825e: str          r0, [sp, #0x40]
00028260: ldr          r0, [sp, #0x28]
00028262: str          r0, [sp, #0x44]
00028264: movw         r0, #0x8df8
00028268: ldr          r6, [sp, #0x2c]
0002826a: ldr          r0, [r5, r0]
0002826c: str          r0, [sp, #0x48]
0002826e: ldr          r0, [r6]
00028270: str          r0, [sp, #0x58]
00028272: movs         r0, #0x22
00028274: str          r0, [sp, #0x5c]
00028276: movs         r0, #0
00028278: str          r0, [sp, #0x60]
0002827a: strd         r1, r0, [sp, #0x64]
0002827e: str          r0, [sp, #0x6c]
00028280: add          r0, sp, #0x58
00028282: blx          #0x7a1c
00028286: ldrd         r8, fp, [sp, #0x30]
0002828a: mov          r2, r6
0002828c: b            #0x28296
0002828e: movw         r0, #0x4398
00028292: add.w        r8, r5, r0
00028296: add          r0, sp, #0x58
00028298: movs         r7, #0
0002829a: movs         r6, #1
0002829c: mov          r1, r0
0002829e: vst1.64      {d8, d9}, [r0]!
000282a2: str          r7, [r0]
000282a4: strb.w       r6, [sp, #0x58]
000282a8: ldr          r0, [r2]
000282aa: str          r0, [sp, #0x80]
000282ac: movs         r0, #0x18
000282ae: strd         r0, r7, [sp, #0x84]
000282b2: add          r0, sp, #0x80
000282b4: strd         r1, r7, [sp, #0x8c]
000282b8: str          r7, [sp, #0x94]
000282ba: blx          #0x7a1c
000282be: ldr          r1, [pc, #0x108]
000282c0: movs         r0, #3
000282c2: ldr          r2, [pc, #0x108]
000282c4: add          r1, pc
000282c6: add          r2, pc
000282c8: blx          #0x6d98
000282cc: movw         r0, #0x8dd8
000282d0: vldr         s2, [pc, #0xa4]
000282d4: strb         r6, [r5, r0]
000282d6: movw         r0, #0x12e4
000282da: str          r7, [r4, #0x40]
000282dc: str          r7, [r4, #4]
000282de: vldr         s0, [fp]
000282e2: vcvt.f32.u32 s0, s0
000282e6: vmul.f32     s0, s0, s2
000282ea: vstr         s0, [r4, #4]
000282ee: vldr         s2, [r8]
000282f2: vcvt.f32.u32 s2, s2
000282f6: add          r0, r5
000282f8: vmul.f32     s0, s0, s2
000282fc: vldr         s4, [r0]
00028300: vcvt.f32.u32 s4, s4
00028304: vdiv.f32     s0, s4, s0
00028308: vstr         s0, [r4, #4]
0002830c: ldr          r0, [pc, #0xcc]
0002830e: ldr.w        r1, [sp, #0x97c]
00028312: add          r0, pc
00028314: ldr          r0, [r0]
00028316: ldr          r0, [r0]
00028318: subs         r0, r0, r1
0002831a: itttt        eq
0002831c: moveq        r0, r6
0002831e: addeq.w      sp, sp, #0x980
00028322: vpopeq       {d8, d9, d10, d11, d12, d13, d14, d15}
00028326: addeq        sp, #4
00028328: it           eq
0002832a: popeq.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0002832e: blx          #0x6e34
00028332: nop          
00028334: nop          
00028336: nop          
00028338: movs         r0, r0
0002833a: ands         r0, r0
0002833c: ldrb         r1, [r4, #0xb]
0002833e: subs         r7, #0xa4
00028340: movs         r0, r0
00028342: b            #0x28346
00028344: .byte        0x51, 0xb8
00028346: subs         r7, #0xee
00028348: movs         r0, r0
0002834a: ands         r0, r0
0002834c: adds         r3, #0x33
0002834e: itete        al
00028350: movs         r0, r0
00028352: b            #0x28356
00028354: ldrh         r7, [r1, #0x2a]
00028356: itett        lt
00028358: movs         r0, r0
0002835a: b            #0x2835e
0002835c: stm          r6!, {r0, r1, r2, r5, r7}
0002835e: subs         r7, #0xef
00028360: movs         r0, r0
00028362: .byte        0x00, 0xc0
00028364: lsrs         r1, r1, #0x11
00028366: ittt         al
00028368: ldrb         r4, [r1, #0x14]
0002836a: movs         r1, r0
0002836c: ldrb         r0, [r5, #0x1c]
0002836e: movs         r0, r0
00028370: subs         r5, #0x77
00028372: movs         r1, r0
00028374: subs         r5, #0x82
00028376: movs         r1, r0
00028378: movs         r0, r0
0002837a: subs         r3, #0x80
0002837c: ldrb         r0, [r1, #0x19]
0002837e: movs         r0, r0
00028380: subs         r4, #0xb7
00028382: movs         r1, r0
00028384: ldr          r0, [pc, #0x254]
00028386: movs         r1, r0
00028388: strh         r0, [r0, #0xa]
0002838a: movs         r0, r0
0002838c: ldr          r0, [pc, #0x210]
0002838e: movs         r1, r0
00028390: adr          r5, #0x21c
00028392: movs         r0, r0
00028394: adr          r5, #0x1bc
00028396: movs         r0, r0
00028398: ldrb         r4, [r7, #0x15]
0002839a: movs         r0, r0
0002839c: ldr          r0, [pc, #0x8c]
0002839e: movs         r1, r0
000283a0: ldrb         r4, [r4, #0xb]
000283a2: movs         r1, r0
000283a4: bkpt         #0x77
000283a6: stm          r0!, {r0, r1, r2}
000283a8: ldrb         r2, [r3, #9]
000283aa: movs         r1, r0
000283ac: ldrb         r0, [r6, #0x10]
000283ae: movs         r0, r0
000283b0: bx           r1
000283b2: movs         r1, r0
000283b4: ldrb         r0, [r7, #0xf]
000283b6: movs         r0, r0
000283b8: bxns         r0
000283ba: movs         r1, r0
000283bc: ldrb         r2, [r5, #6]
000283be: movs         r1, r0
000283c0: ldr          r6, [r3, r5]
000283c2: movs         r1, r0
000283c4: ldrb         r4, [r5, #0xd]
000283c6: movs         r0, r0
000283c8: ldrb         r0, [r7, #7]
000283ca: movs         r0, r0
000283cc: cmp          r5, r8
000283ce: movs         r1, r0
000283d0: ldrb         r2, [r0, #0x1c]
000283d2: movs         r0, r0
000283d4: subs         r5, #0x1d
000283d6: movs         r1, r0
000283d8: subs         r5, #0x5c
000283da: movs         r1, r0
000283dc: strb         r2, [r2, #0x1d]
000283de: movs         r1, r0
000283e0: mov          lr, r6
000283e2: movs         r1, r0
000283e4: mov          r0, sl
000283e6: movs         r1, r0
000283e8: push         {r4, lr}
000283ea: sub          sp, #0x60
000283ec: ldr          r0, [pc, #0x38]
000283ee: mov          r4, sp
000283f0: ldr          r2, [pc, #0x3c]
000283f2: add          r0, pc
000283f4: add          r2, pc
000283f6: ldr          r0, [r0]
000283f8: ldr          r1, [r0]
000283fa: ldr          r0, [pc, #0x30]
000283fc: str          r1, [sp, #0x5c]
000283fe: mov          r1, r4
00028400: add          r0, pc
00028402: blx          #0x6e10
00028406: mov          r0, r4
00028408: blx          #0x6e1c
0002840c: ldr          r1, [pc, #0x24]
0002840e: cmp          r0, #0
00028410: it           ne
00028412: movne        r0, #1
00028414: ldr          r2, [sp, #0x5c]
00028416: add          r1, pc
00028418: ldr          r1, [r1]
0002841a: ldr          r1, [r1]
0002841c: subs         r1, r1, r2
0002841e: itt          eq
00028420: addeq        sp, #0x60
00028422: popeq        {r4, pc}
00028424: blx          #0x6e34
00028428: strb         r2, [r6, #0x19]
0002842a: movs         r1, r0
0002842c: adds         r7, #0x4c
0002842e: movs         r1, r0
00028430: str          r3, [sp, #0x394]
00028432: movs         r0, r0
00028434: strb         r6, [r1, #0x19]
00028436: movs         r1, r0
00028438: movs         r0, r0
0002843a: movs         r0, r0
0002843c: movs         r0, r0
0002843e: movs         r0, r0
