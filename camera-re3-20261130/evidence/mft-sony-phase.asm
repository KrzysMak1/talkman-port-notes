1003d750: blx      #0x10343d70
1003d754: lsls     r1, r0, #5
1003d756: uxth     r4, r3
1003d758: ldrh     r3, [r1]
1003d75a: str      r3, [sp, #0x10]
1003d75c: ldrh     r3, [r1, #2]
1003d75e: b        #0x1003d77a
1003d760: cmp      r3, #5
1003d762: bne      #0x1003d7da
1003d764: adds     r2, r1, #1
1003d766: movw     r3, #0xffff
1003d76a: mla      r3, r2, r6, r3
1003d76e: add.w    r2, lr, r1, lsl #1
1003d772: uxth     r4, r3
1003d774: ldrh     r3, [r2]
1003d776: str      r3, [sp, #0x10]
1003d778: ldrh     r3, [r2, #2]
1003d77a: mov      r1, r4
1003d77c: mov      r0, r5
1003d77e: str      r3, [sp, #0x14]
1003d780: bl       #0x1003d910
1003d784: adds     r3, r4, r6
1003d786: str      r0, [sp, #0x18]
1003d788: uxth     r1, r3
1003d78a: mov      r0, r5
1003d78c: bl       #0x1003d910
1003d790: mov      r2, r8
1003d792: add      r3, sp, #0xc
1003d794: add      r1, sp, #0x18
1003d796: str      r0, [sp, #0x1c]
1003d798: add      r0, sp, #0x10
1003d79a: bl       #0x1004dd84
1003d79e: ldr      r0, [sp, #0xc]
1003d7a0: b        #0x1003d7d6
1003d7a2: cmp      r3, #2
1003d7a4: bne      #0x1003d7ae
1003d7a6: movw     r3, #0xffff
1003d7aa: add      r3, r6
1003d7ac: b        #0x1003d7ca
1003d7ae: cmp      r3, #6
1003d7b0: bne      #0x1003d7be
1003d7b2: movw     r3, #0xffff
1003d7b6: add      r3, r4
1003d7b8: mul      r3, r3, r6
1003d7bc: b        #0x1003d7ca
1003d7be: cmp      r3, #8
1003d7c0: bne      #0x1003d7ce
1003d7c2: movw     r3, #0xffff
1003d7c6: mla      r3, r4, r6, r3
1003d7ca: uxth     r1, r3
1003d7cc: b        #0x1003d7d0
1003d7ce: movs     r1, #0
1003d7d0: mov      r0, r5
1003d7d2: bl       #0x1003d910
1003d7d6: cmp      r0, #0
1003d7d8: bgt      #0x1003d7e4
1003d7da: movs     r0, #0
1003d7dc: cbnz     r0, #0x1003d7e4
1003d7de: mov.w    r3, #0x400
1003d7e2: b        #0x1003d852
1003d7e4: ldr      r3, [r5, #4]
1003d7e6: ldr      r2, [r5, #0x40]
1003d7e8: vldr     d3, [pc, #0x80]
1003d7ec: vmov     s0, r3
1003d7f0: vcvt.f64.u32 d4, s0
1003d7f4: cbnz     r2, #0x1003d7fc
1003d7f6: vmov.f64 d2, d3
1003d7fa: b        #0x1003d804
1003d7fc: vmov     s0, r2
1003d800: vcvt.f64.u32 d2, s0
1003d804: ldr      r3, [r5]
1003d806: cmn.w    r3, #0x200
1003d80a: beq      #0x1003d850
1003d80c: vldr     d0, [pc, #0x54]
1003d810: vmov     s2, r0
1003d814: vmul.f64 d0, d4, d0
1003d818: vcvt.f64.s32 d1, s2
1003d81c: vmul.f64 d0, d0, d3
1003d820: vdiv.f64 d0, d0, d2
1003d824: vdiv.f64 d1, d0, d1
1003d828: vcmpe.f64 d1, #0
1003d82c: vmrs     apsr_nzcv, fpscr
1003d830: bls      #0x1003d850
1003d832: vldr     d0, [pc, #0x28]
1003d836: vcmpe.f64 d0, d1
1003d83a: vmrs     apsr_nzcv, fpscr
1003d83e: bhi      #0x1003d846
1003d840: mvn      r3, #1
1003d844: b        #0x1003d852
1003d846: vcvt.u32.f64 s0, d1
1003d84a: vmov     r3, s0
1003d84e: b        #0x1003d852
1003d850: movs     r3, #0
1003d852: ldr      r2, [sp, #8]
1003d854: str      r3, [r2]
1003d856: add      sp, #0x34
1003d858: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
1003d85c: movs     r0, r0
