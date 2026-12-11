0000f65c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0000f660: sub          sp, #4
0000f662: vpush        {d8, d9, d10, d11, d12, d13, d14, d15}
0000f666: sub          sp, #0x60
0000f668: mov          r4, r0
0000f66a: ldr.w        r0, [pc, #0x66c] ; 0x2f3f2
0000f66e: mov          fp, r2
0000f670: mov          r7, r1
0000f672: add          r0, pc
0000f674: ldr          r0, [r0]
0000f676: ldr          r0, [r0]
0000f678: str          r0, [sp, #0x5c]
0000f67a: mov          r0, r4
0000f67c: blx          #0x6260
0000f680: movw         r0, #0x3b64
0000f684: movw         r3, #0x3b60
0000f688: ldr.w        sl, [r4, r0]
0000f68c: movw         r0, #0xf4bc
0000f690: add          r0, r4
0000f692: movw         r6, #0xf4c4
0000f696: ldr          r5, [r4, r3]
0000f698: adds         r3, r4, r6
0000f69a: movw         r2, #0xf4c0
0000f69e: vldr         s18, [r0]
0000f6a2: vldr         s16, [r3]
0000f6a6: movw         r3, #0xf4b8
0000f6aa: adds         r0, r4, r3
0000f6ac: add          r2, r4
0000f6ae: movw         r1, #0x3d0c
0000f6b2: add.w        r8, r4, r1
0000f6b6: vldr         s22, [r0]
0000f6ba: movs         r0, #0
0000f6bc: ldr.w        ip, [r4, r1]
0000f6c0: vldr         s20, [r2]
0000f6c4: strd         r0, r0, [sp, #0x54]
0000f6c8: ldrh         r0, [r7]
0000f6ca: ldrh         r3, [r7, #4]
0000f6cc: adds         r1, r3, r0
0000f6ce: cmp          r1, sl
0000f6d0: bge          #0xf724
0000f6d2: mov          sb, r7
0000f6d4: ldrh         r6, [sb, #6]!
0000f6d8: orrs.w       r1, r6, r3
0000f6dc: beq          #0xf72e
0000f6de: ldrh         lr, [sb, #-0x4]
0000f6e2: add.w        r1, r6, lr
0000f6e6: cmp          r1, r5
0000f6e8: bge          #0xf72e
0000f6ea: vmov         s0, r6
0000f6ee: str.w        ip, [sp, #0x40]
0000f6f2: vmov.f64     d17, #5.000000e-01
0000f6f6: vcvt.f64.u32 d16, s0
0000f6fa: vmov         s0, r3
0000f6fe: vmul.f64     d16, d16, d17
0000f702: vcvt.f64.u32 d18, s0
0000f706: vmov         s0, lr
0000f70a: vmul.f64     d17, d18, d17
0000f70e: vcvt.f64.u32 d19, s0
0000f712: vmov         s0, r0
0000f716: vadd.f64     d16, d19, d16
0000f71a: vcvt.f64.u32 d18, s0
0000f71e: vadd.f64     d17, d18, d17
0000f722: b            #0xf76a
0000f724: str.w        ip, [sp, #0x40]
0000f728: add.w        sb, r7, #6
0000f72c: b            #0xf732
0000f72e: str.w        ip, [sp, #0x40]
0000f732: ldr.w        r1, [pc, #0x5a8] ; 0x21ec7
0000f736: movs         r0, #4
0000f738: ldr.w        r2, [pc, #0x5a4] ; 0x21ef3
0000f73c: add          r1, pc
0000f73e: add          r2, pc
0000f740: blx          #0x5e58
0000f744: vmov         s0, r5
0000f748: vmov.f64     d17, #5.000000e-01
0000f74c: vcvt.f64.s32 d16, s0
0000f750: vmov         s0, sl
0000f754: vmul.f64     d16, d16, d17
0000f758: vcvt.f64.s32 d18, s0
0000f75c: ldrh         r6, [r7, #6]
0000f75e: ldrh         r3, [r7, #4]
0000f760: ldrh.w       lr, [r7, #2]
0000f764: ldrh         r0, [r7]
0000f766: vmul.f64     d17, d18, d17
0000f76a: vcvt.f32.f64 s28, d17
0000f76e: movw         r1, #0xf4b0
0000f772: adds         r2, r4, r1
0000f774: movw         r1, #0xf4b4
0000f778: add          r1, r4
0000f77a: str          r2, [sp, #0x48]
0000f77c: str          r1, [sp, #0x4c]
0000f77e: str          r5, [sp, #0x3c]
0000f780: vcvt.f32.f64 s30, d16
0000f784: vldr         s0, [r2]
0000f788: vldr         s2, [r1]
0000f78c: vadd.f32     s26, s28, s0
0000f790: ldr.w        r1, [pc, #0x550] ; 0x21ea9
0000f794: vadd.f32     s24, s30, s2
0000f798: ldr.w        r2, [pc, #0x54c] ; 0x21e8f
0000f79c: vcvt.f64.f32 d16, s30
0000f7a0: add          r1, pc
0000f7a2: add          r2, pc
0000f7a4: str          r6, [sp, #0x10]
0000f7a6: strd         lr, r3, [sp, #8]
0000f7aa: mov          r3, sl
0000f7ac: strd         r5, r0, [sp]
0000f7b0: movs         r0, #4
0000f7b2: vcvt.f64.f32 d17, s28
0000f7b6: vcvt.f64.f32 d18, s26
0000f7ba: vcvt.f64.f32 d19, s24
0000f7be: vstr         d17, [sp, #0x18]
0000f7c2: vstr         d16, [sp, #0x20]
0000f7c6: vstr         d18, [sp, #0x28]
0000f7ca: vstr         d19, [sp, #0x30]
0000f7ce: blx          #0x5e58
0000f7d2: movw         r0, #0x3d14
0000f7d6: ldr          r0, [r4, r0]
0000f7d8: cmp          r0, #1
0000f7da: bne.w        #0xf942
0000f7de: ldr.w        r1, [pc, #0x51c] ; 0x21ebc
0000f7e2: movs         r0, #4
0000f7e4: ldr.w        r2, [pc, #0x518] ; 0x21e47
0000f7e8: add          r1, pc
0000f7ea: add          r2, pc
0000f7ec: blx          #0x5e58
0000f7f0: movs         r0, #1
0000f7f2: vsub.f32     s4, s26, s20
0000f7f6: str.w        r0, [r8]
0000f7fa: vmov.f64     d17, #5.000000e-01
0000f7fe: ldrh         r1, [r7, #4]
0000f800: add          r7, sp, #0x54
0000f802: orr          r3, r7, #2
0000f806: mov          r2, r7
0000f808: vmov         s0, r1
0000f80c: vsub.f32     s6, s24, s16
0000f810: vcvt.f32.u32 s0, s0
0000f814: ldrh.w       r1, [sb]
0000f818: vdiv.f32     s4, s4, s22
0000f81c: vdiv.f32     s0, s0, s22
0000f820: vmov         s2, r1
0000f824: vcvt.f64.f32 d16, s0
0000f828: vcvt.f32.u32 s2, s2
0000f82c: vmul.f64     d19, d16, d17
0000f830: vdiv.f32     s2, s2, s18
0000f834: vdiv.f32     s0, s6, s18
0000f838: vcvt.f64.f32 d20, s4
0000f83c: vsub.f64     d19, d20, d19
0000f840: vcvt.f64.f32 d18, s2
0000f844: vmul.f64     d21, d18, d17
0000f848: vadd.f64     d19, d19, d17
0000f84c: vcvt.f64.f32 d22, s0
0000f850: vsub.f64     d20, d22, d21
0000f854: vcvt.s32.f64 s0, d19
0000f858: vmov         r1, s0
0000f85c: vadd.f64     d20, d20, d17
0000f860: vadd.f64     d16, d16, d17
0000f864: vadd.f64     d17, d18, d17
0000f868: vcvt.s32.f64 s2, d20
0000f86c: vcvt.s32.f64 s4, d16
0000f870: vcvt.s32.f64 s6, d17
0000f874: strb.w       r1, [sp, #0x54]
0000f878: vmov         r1, s2
0000f87c: strb.w       r1, [sp, #0x55]
0000f880: vmov         r1, s4
0000f884: cmp          r1, #1
0000f886: it           le
0000f888: movle        r1, r0
0000f88a: strb.w       r1, [sp, #0x56]
0000f88e: vmov         r1, s6
0000f892: cmp          r1, #1
0000f894: it           gt
0000f896: movgt        r0, r1
0000f898: strb.w       r0, [sp, #0x57]
0000f89c: movw         r0, #0xf49b
0000f8a0: ldrsb        r1, [r4, r0]
0000f8a2: movw         r0, #0xf499
0000f8a6: ldrsb        r0, [r4, r0]
0000f8a8: bl           #0xfd40
0000f8ac: movw         r0, #0xf49c
0000f8b0: orr          r2, r7, #1
0000f8b4: ldrsb        r1, [r4, r0]
0000f8b6: movw         r0, #0xf49a
0000f8ba: ldrsb        r0, [r4, r0]
0000f8bc: orr          r3, r7, #3
0000f8c0: bl           #0xfd40
0000f8c4: add          r2, sp, #0x58
0000f8c6: mov          r0, r4
0000f8c8: mov          r1, r7
0000f8ca: bl           #0xfdf8
0000f8ce: ldrh.w       r6, [sp, #0x5a]
0000f8d2: movw         r1, #0x3d04
0000f8d6: movw         r2, #0x3d08
0000f8da: add.w        sb, r4, r2
0000f8de: sxtb         r3, r6
0000f8e0: lsrs         r7, r6, #8
0000f8e2: lsls         r5, r3, #1
0000f8e4: cmp          r5, #0x11
0000f8e6: str          r5, [r4, r1]
0000f8e8: sbfx         r0, r6, #8, #8
0000f8ec: lsl.w        r0, r0, #1
0000f8f0: str          r0, [r4, r2]
0000f8f2: blt          #0xf914
0000f8f4: ldr.w        r2, [pc, #0x410] ; 0x21d2d
0000f8f8: adds         r0, r4, r1
0000f8fa: ldr.w        r1, [pc, #0x408] ; 0x21dab
0000f8fe: cmp          r5, #0x20
0000f900: it           ge
0000f902: movge        r3, #0x10
0000f904: add          r2, pc
0000f906: add          r1, pc
0000f908: str          r3, [r0]
0000f90a: movs         r0, #4
0000f90c: blx          #0x5e58
0000f910: ldr.w        r0, [sb]
0000f914: str.w        r8, [sp, #0x50]
0000f918: cmp          r0, #0xd
0000f91a: blt.w        #0xfac0
0000f91e: ldr.w        r1, [pc, #0x3ec] ; 0x21db4
0000f922: add.w        r5, r0, r0, lsr #31
0000f926: ldr.w        r2, [pc, #0x3e8] ; 0x21d01
0000f92a: movs         r3, #0xc
0000f92c: add          r1, pc
0000f92e: cmp          r0, #0x18
0000f930: add          r2, pc
0000f932: it           lt
0000f934: asrlt        r3, r5, #1
0000f936: movs         r0, #4
0000f938: str.w        r3, [sb]
0000f93c: blx          #0x5e58
0000f940: b            #0xfac0
0000f942: vcvt.s32.f32 s0, s28
0000f946: mov          r0, r4
0000f948: vcvt.s32.f32 s2, s30
0000f94c: vmov         r1, s0
0000f950: vmov         r2, s2
0000f954: blx          #0x626c
0000f958: cmp          r0, #0
0000f95a: beq          #0xfa02
0000f95c: ldr          r1, [pc, #0x38c] ; 0x21dae
0000f95e: movs         r0, #4
0000f960: ldr          r2, [pc, #0x38c] ; 0x21ccd
0000f962: add          r1, pc
0000f964: add          r2, pc
0000f966: blx          #0x5e58
0000f96a: movs         r0, #0
0000f96c: movw         r5, #0xf49c
0000f970: str.w        r0, [r8]
0000f974: movs         r0, #6
0000f976: strb.w       r0, [sp, #0x56]
0000f97a: movw         r6, #0xf49b
0000f97e: ldrsb        r1, [r4, r5]
0000f980: add          r7, sp, #0x54
0000f982: ldrsb        r2, [r4, r6]
0000f984: str.w        r8, [sp, #0x50]
0000f988: vmov         s0, r1
0000f98c: movs         r1, #5
0000f98e: vmov         s2, r2
0000f992: add          r2, sp, #0x58
0000f994: vcvt.f32.s32 s0, s0
0000f998: vcvt.f32.s32 s2, s2
0000f99c: vdiv.f32     s0, s2, s0
0000f9a0: vmov.f32     s2, #1.500000e+00
0000f9a4: vcmpe.f32    s0, s2
0000f9a8: vmrs         apsr_nzcv, fpscr
0000f9ac: it           gt
0000f9ae: movgt        r0, #4
0000f9b0: strb.w       r0, [sp, #0x57]
0000f9b4: rsb.w        r0, r0, #0xc
0000f9b8: strb.w       r1, [sp, #0x54]
0000f9bc: mov          r1, r7
0000f9be: lsrs         r0, r0, #1
0000f9c0: strb.w       r0, [sp, #0x55]
0000f9c4: mov          r0, r4
0000f9c6: bl           #0xfdf8
0000f9ca: movw         r0, #0xf499
0000f9ce: ldrsb        r1, [r4, r6]
0000f9d0: ldrsb        r0, [r4, r0]
0000f9d2: orr          r3, r7, #2
0000f9d6: mov          r2, r7
0000f9d8: bl           #0xf374
0000f9dc: movw         r0, #0xf49a
0000f9e0: ldrsb        r1, [r4, r5]
0000f9e2: ldrsb        r0, [r4, r0]
0000f9e4: orr          r2, r7, #1
0000f9e8: orr          r3, r7, #3
0000f9ec: bl           #0xf374
0000f9f0: ldrh.w       r6, [sp, #0x5a]
0000f9f4: movw         r1, #0x3d04
0000f9f8: sxtb         r0, r6
0000f9fa: str          r0, [r4, r1]
0000f9fc: sbfx         r0, r6, #8, #8
0000fa00: b            #0xfab8
0000fa02: ldr          r1, [pc, #0x2f0] ; 0x21d18
0000fa04: movs         r0, #4
0000fa06: ldr          r2, [pc, #0x2f0] ; 0x21c27
0000fa08: add          r1, pc
0000fa0a: add          r2, pc
0000fa0c: blx          #0x5e58
0000fa10: vsub.f32     s0, s26, s20
0000fa14: movs         r0, #2
0000fa16: vsub.f32     s2, s24, s16
0000fa1a: add          r7, sp, #0x54
0000fa1c: vmov.f64     d17, #-1.000000e+00
0000fa20: orr          r3, r7, #2
0000fa24: mov          r2, r7
0000fa26: vmov.f64     d19, #5.000000e-01
0000fa2a: vdiv.f32     s0, s0, s22
0000fa2e: vdiv.f32     s2, s2, s18
0000fa32: vcvt.f64.f32 d16, s0
0000fa36: vadd.f64     d16, d16, d17
0000fa3a: vcvt.f64.f32 d18, s2
0000fa3e: vadd.f64     d17, d18, d17
0000fa42: vadd.f64     d16, d16, d19
0000fa46: vadd.f64     d17, d17, d19
0000fa4a: vcvt.s32.f64 s0, d16
0000fa4e: vcvt.s32.f64 s2, d17
0000fa52: str.w        r0, [r8]
0000fa56: strb.w       r0, [sp, #0x56]
0000fa5a: strb.w       r0, [sp, #0x57]
0000fa5e: str.w        r8, [sp, #0x50]
0000fa62: vmov         r0, s0
0000fa66: strb.w       r0, [sp, #0x54]
0000fa6a: vmov         r0, s2
0000fa6e: strb.w       r0, [sp, #0x55]
0000fa72: movw         r0, #0xf49b
0000fa76: ldrsb        r1, [r4, r0]
0000fa78: movw         r0, #0xf499
0000fa7c: ldrsb        r0, [r4, r0]
0000fa7e: bl           #0xfd40
0000fa82: movw         r0, #0xf49c
0000fa86: orr          r2, r7, #1
0000fa8a: ldrsb        r1, [r4, r0]
0000fa8c: movw         r0, #0xf49a
0000fa90: ldrsb        r0, [r4, r0]
0000fa92: orr          r3, r7, #3
0000fa96: bl           #0xfd40
0000fa9a: add          r2, sp, #0x58
0000fa9c: mov          r0, r4
0000fa9e: mov          r1, r7
0000faa0: bl           #0xfdf8
0000faa4: ldrh.w       r6, [sp, #0x5a]
0000faa8: movw         r1, #0x3d04
0000faac: sxtb         r0, r6
0000faae: lsls         r0, r0, #1
0000fab0: str          r0, [r4, r1]
0000fab2: sbfx         r0, r6, #8, #8
0000fab6: lsls         r0, r0, #1
0000fab8: movw         r1, #0x3d08
0000fabc: lsrs         r7, r6, #8
0000fabe: str          r0, [r4, r1]
0000fac0: sxtb         r0, r6
0000fac2: vmov.f64     d17, #5.000000e-01
0000fac6: ldr          r2, [pc, #0x250] ; 0x21b69
0000fac8: add          r2, pc
0000faca: vmov         s0, r0
0000face: sxtb         r0, r7
0000fad0: vmov         s2, r0
0000fad4: vcvt.f32.s32 s0, s0
0000fad8: vcvt.f32.s32 s2, s2
0000fadc: vmul.f32     s0, s22, s0
0000fae0: vmul.f32     s2, s18, s2
0000fae4: vcvt.f64.f32 d16, s0
0000fae8: vcvt.f64.f32 d18, s2
0000faec: vadd.f64     d16, d16, d17
0000faf0: vadd.f64     d18, d18, d17
0000faf4: vcvt.s32.f64 s0, d16
0000faf8: vcvt.s32.f64 s2, d18
0000fafc: vmov         r0, s0
0000fb00: vmov         r3, s2
0000fb04: strh.w       r0, [fp, #4]
0000fb08: strh.w       r3, [fp, #6]
0000fb0c: ldr.w        sb, [sp, #0x58]
0000fb10: uxth         r0, r0
0000fb12: uxth         r3, r3
0000fb14: sxtb.w       r1, sb
0000fb18: vmov         s0, r1
0000fb1c: str          r1, [sp, #0x44]
0000fb1e: vcvt.f32.s32 s0, s0
0000fb22: ldr          r1, [sp, #0x48]
0000fb24: vldr         s2, [r1]
0000fb28: sbfx         r1, sb, #8, #8
0000fb2c: vmul.f32     s0, s22, s0
0000fb30: vadd.f32     s0, s20, s0
0000fb34: vsub.f32     s0, s0, s2
0000fb38: vcvt.f64.f32 d16, s0
0000fb3c: vadd.f64     d16, d16, d17
0000fb40: vmov         s0, r1
0000fb44: vcvt.f32.s32 s0, s0
0000fb48: vcvt.s32.f64 s2, d16
0000fb4c: ldr          r1, [sp, #0x4c]
0000fb4e: vmov         r6, s2
0000fb52: vmul.f32     s0, s18, s0
0000fb56: vadd.f32     s0, s16, s0
0000fb5a: strh.w       r6, [fp]
0000fb5e: vldr         s2, [r1]
0000fb62: ldr          r1, [pc, #0x1b0] ; 0x21bc6
0000fb64: vsub.f32     s0, s0, s2
0000fb68: add          r1, pc
0000fb6a: vcvt.f64.f32 d16, s0
0000fb6e: vadd.f64     d16, d16, d17
0000fb72: vcvt.s32.f64 s0, d16
0000fb76: vmov         r5, s0
0000fb7a: strh.w       r5, [fp, #2]
0000fb7e: uxth         r5, r5
0000fb80: strd         r5, r0, [sp]
0000fb84: movs         r0, #4
0000fb86: str          r3, [sp, #8]
0000fb88: uxth         r3, r6
0000fb8a: blx          #0x5e58
0000fb8e: ldrh.w       r0, [fp]
0000fb92: ldrh.w       r1, [fp, #4]
0000fb96: add          r0, r1
0000fb98: cmp          r0, sl
0000fb9a: bge          #0xfbac
0000fb9c: ldrh.w       r0, [fp, #2]
0000fba0: ldrh.w       r1, [fp, #6]
0000fba4: add          r0, r1
0000fba6: ldr          r1, [sp, #0x3c]
0000fba8: cmp          r0, r1
0000fbaa: blt          #0xfbbe
0000fbac: ldr          r1, [pc, #0x16c] ; 0x1f108
0000fbae: movs         r0, #6
0000fbb0: ldr          r2, [pc, #0x16c] ; 0x21b97
0000fbb2: ldr          r3, [pc, #0x170] ; 0x21a79
0000fbb4: add          r1, pc
0000fbb6: add          r2, pc
0000fbb8: add          r3, pc
0000fbba: blx          #0x5d98
0000fbbe: movw         r0, #0x3d04
0000fbc2: movw         r1, #0xf4c8
0000fbc6: ldr          r0, [r4, r0]
0000fbc8: sbfx         fp, sb, #0x10, #8
0000fbcc: asr.w        r8, sb, #0x18
0000fbd0: sdiv         r0, r0, fp
0000fbd4: strb         r0, [r4, r1]
0000fbd6: movw         r0, #0x3d08
0000fbda: movw         r1, #0xf4c9
0000fbde: ldr          r0, [r4, r0]
0000fbe0: sdiv         r0, r0, r8
0000fbe4: strb         r0, [r4, r1]
0000fbe6: ldr          r0, [sp, #0x50]
0000fbe8: ldr          r1, [sp, #0x40]
0000fbea: ldr          r0, [r0]
0000fbec: cmp          r1, r0
0000fbee: bne          #0xfc02
0000fbf0: movw         r1, #0xf4a1
0000fbf4: ldr          r0, [sp, #0x58]
0000fbf6: ldr          r1, [r4, r1]
0000fbf8: movs         r2, #0
0000fbfa: cmp          r1, r0
0000fbfc: it           ne
0000fbfe: movne        r2, #1
0000fc00: cbz          r2, #0xfc38
0000fc02: movw         sl, #0xf498
0000fc06: ldr          r1, [pc, #0x120] ; 0x21b62
0000fc08: ldr          r2, [pc, #0x120] ; 0x21a1f
0000fc0a: movs         r0, #4
0000fc0c: ldrb.w       r3, [r4, sl]
0000fc10: add          r1, pc
0000fc12: add          r2, pc
0000fc14: blx          #0x5e58
0000fc18: ldr          r1, [pc, #0x114] ; 0x219cc
0000fc1a: movs         r0, #0
0000fc1c: movs         r7, #1
0000fc1e: movw         r2, #0x1392
0000fc22: add          r1, pc
0000fc24: strd         r7, r0, [sp]
0000fc28: strd         r0, r0, [sp, #8]
0000fc2c: mov          r0, r4
0000fc2e: movs         r3, #1
0000fc30: blx          #0x6080
0000fc34: strb.w       r7, [r4, sl]
0000fc38: movw         r0, #0xf4a1
0000fc3c: movw         r1, #0xf4a5
0000fc40: str.w        sb, [r4, r0]
0000fc44: ldr          r0, [sp, #0x54]
0000fc46: str          r0, [r4, r1]
0000fc48: movw         r1, #0xf4a9
0000fc4c: str          r0, [r4, r1]
0000fc4e: movw         r1, #0xf49d
0000fc52: str          r0, [r4, r1]
0000fc54: movw         r1, #0xf499
0000fc58: ldrsb        r3, [r4, r1]
0000fc5a: movw         r1, #0xf49a
0000fc5e: ldrsb        r7, [r4, r1]
0000fc60: movw         r1, #0xf49b
0000fc64: ldrsb        r5, [r4, r1]
0000fc66: movw         r1, #0xf49c
0000fc6a: ldrsb        r6, [r4, r1]
0000fc6c: strd         fp, r8, [sp, #0x24]
0000fc70: sbfx         r1, sb, #8, #8
0000fc74: ldr          r2, [sp, #0x44]
0000fc76: str          r1, [sp, #0x20]
0000fc78: str          r2, [sp, #0x1c]
0000fc7a: asrs         r2, r0, #0x18
0000fc7c: str          r2, [sp, #0x38]
0000fc7e: str          r2, [sp, #0x18]
0000fc80: sbfx         r2, r0, #0x10, #8
0000fc84: str          r2, [sp, #0x34]
0000fc86: str          r2, [sp, #0x14]
0000fc88: sbfx         r2, r0, #8, #8
0000fc8c: ldr          r1, [pc, #0xa4] ; 0x21b0a
0000fc8e: sxtb         r0, r0
0000fc90: str          r2, [sp, #0x30]
0000fc92: str          r2, [sp, #0x10]
0000fc94: add          r1, pc
0000fc96: ldr          r2, [pc, #0xa0] ; 0x21997
0000fc98: str          r0, [sp, #0x2c]
0000fc9a: add          r2, pc
0000fc9c: strd         r6, r0, [sp, #8]
0000fca0: movs         r0, #4
0000fca2: strd         r7, r5, [sp]
0000fca6: blx          #0x5e58
0000fcaa: movw         r0, #0x33c8
0000fcae: movs         r1, #0
0000fcb0: strb         r1, [r4, r0]
0000fcb2: mov          r0, r4
0000fcb4: bl           #0xf3e4
0000fcb8: ldr          r0, [pc, #0x80] ; 0x2eda8
0000fcba: ldr          r1, [sp, #0x5c]
0000fcbc: add          r0, pc
0000fcbe: ldr          r0, [r0]
0000fcc0: ldr          r0, [r0]
0000fcc2: subs         r0, r0, r1
0000fcc4: itttt        eq
0000fcc6: addeq        sp, #0x60
0000fcc8: vpopeq       {d8, d9, d10, d11, d12, d13, d14, d15}
0000fccc: addeq        sp, #4
0000fcce: popeq.w      {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0000fcd2: blx          #0x5e34
0000fcd6: nop          
