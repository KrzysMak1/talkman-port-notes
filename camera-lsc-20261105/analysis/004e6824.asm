004e6824: push.w       {r4, r5, fp, lr}
004e6828: add.w        fp, sp, #8
004e682c: vpush        {d8, d9, d10, d11, d12, d13, d14}
004e6830: vmov         s0, r1
004e6834: vldr         d1, [pc, #0x118]
004e6838: vldr         d2, [pc, #0x10c]
004e683c: vldr         d3, [pc, #0x100]
004e6840: vcvt.f64.u32 d0, s0
004e6844: vldr         d6, [pc, #0xf0]
004e6848: vldr         d4, [pc, #0xe4]
004e684c: vldr         d5, [pc, #0xd8]
004e6850: vsub.f64     d0, d0, d1
004e6854: mov          r5, r0
004e6856: movs         r3, #0
004e6858: vdiv.f64     d1, d0, d2
004e685c: vldr         d0, [pc, #0xc0]
004e6860: strb         r3, [r5]
004e6862: vmul.f64     d1, d1, d3
004e6866: vsub.f64     d10, d6, d1
004e686a: vsub.f64     d2, d10, d6
004e686e: vmov.f64     d1, d10
004e6872: vmul.f64     d2, d2, d4
004e6876: vdiv.f64     d2, d2, d5
004e687a: vsub.f64     d11, d6, d2
004e687e: bl           #0x55d410
004e6882: vldr         d8, [pc, #0x94]
004e6886: vldr         d13, [pc, #0x88]
004e688a: vldr         d9, [pc, #0x7c]
004e688e: movs         r4, #1
004e6890: vmul.f64     d12, d0, d8
004e6894: vsub.f64     d1, d8, d11
004e6898: vsub.f64     d0, d8, d12
004e689c: vdiv.f64     d14, d1, d0
004e68a0: vmov         s0, r4
004e68a4: vmov.f64     d1, d10
004e68a8: vcvt.f64.u32 d0, s0
004e68ac: vdiv.f64     d0, d0, d8
004e68b0: bl           #0x55d410
004e68b4: vmov.f64     d3, d11
004e68b8: vmul.f64     d1, d0, d8
004e68bc: vsub.f64     d2, d1, d12
004e68c0: vmla.f64     d3, d2, d14
004e68c4: vadd.f64     d4, d3, d13
004e68c8: vcmpe.f64    d4, #0
004e68cc: vmrs         apsr_nzcv, fpscr
004e68d0: blt          #0x4e68e2
004e68d2: vcmpe.f64    d4, d8
004e68d6: vmrs         apsr_nzcv, fpscr
004e68da: bls          #0x4e68e2
004e68dc: vmov.f64     d4, d8
004e68e0: b            #0x4e68f0
004e68e2: vcmpe.f64    d4, #0
004e68e6: vmrs         apsr_nzcv, fpscr
004e68ea: bge          #0x4e68f0
004e68ec: vmov.f64     d4, d9
004e68f0: vcvt.u32.f64 s0, d4
004e68f4: vmov         r3, s0
004e68f8: strb         r3, [r4, r5]
004e68fa: adds         r4, r4, #1
004e68fc: cmp          r4, #0xff
004e68fe: bls          #0x4e68a0
004e6900: vpop         {d8, d9, d10, d11, d12, d13, d14}
004e6904: pop.w        {r4, r5, fp, pc}
