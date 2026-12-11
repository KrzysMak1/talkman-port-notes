00532f40: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00532f44: add.w        fp, sp, #0x18
00532f48: vpush        {d8, d9, d10, d11, d12, d13}
00532f4c: sub          sp, #0x10
00532f4e: ldr          r4, [r0, #4]
00532f50: movw         r3, #0x4fd0
00532f54: mov          r5, r1
00532f56: ldr          r1, [r4, r3]
00532f58: mov          r8, r0
00532f5a: add          r0, sp, #4
00532f5c: mov          r6, r2
00532f5e: bl           #0x43c27c
00532f62: mov          r7, r0
00532f64: cbz          r7, #0x532f72
00532f66: ldr          r1, [pc, #0x1fc]
00532f68: ldr          r0, [pc, #0x1f4]
00532f6a: mov          r2, r7
00532f6c: bl           #0x426700
00532f70: b            #0x5330f6
00532f72: ldr          r3, [sp, #4]
00532f74: add          r1, sp, #8
00532f76: mov          r0, r3
00532f78: ldr          r3, [r3]
00532f7a: ldr          r3, [r3]
00532f7c: blx          r3
00532f7e: mov          r7, r0
00532f80: cbz          r7, #0x532f88
00532f82: ldr          r1, [pc, #0x1d8]
00532f84: ldr          r0, [pc, #0x1d0]
00532f86: b            #0x532f6a
00532f88: movs         r3, #0
00532f8a: str          r3, [sp]
00532f8c: ldr          r3, [r5]
00532f8e: vldr         d9, [pc, #0x1c0]
00532f92: ldr.w        sb, [sp, #8]
00532f96: ldr.w        r3, [r3, #0x1c8]
00532f9a: mov          r1, sp
00532f9c: mov          r0, r5
00532f9e: blx          r3
00532fa0: mov          r7, r0
00532fa2: cmp          r7, #0
00532fa4: bne.w        #0x5330f6
00532fa8: ldr          r2, [sp]
00532faa: ldr.w        r3, [r8, #4]
00532fae: ldr.w        r1, [sb, #0xf30]
00532fb2: vldr         d2, [pc, #0x194]
00532fb6: vmov         s0, r2
00532fba: ldr.w        r0, [sb, #0xf2c]
00532fbe: ldr.w        r4, [sb, #0xf24]
00532fc2: ldr.w        r5, [sb, #0xf28]
00532fc6: vcvt.f64.u32 d1, s0
00532fca: add.w        r3, r3, #0x14600
00532fce: vmov         s0, r1
00532fd2: str          r2, [r3]
00532fd4: ldr.w        r2, [r8, #4]
00532fd8: ldr          r3, [pc, #0x168]
00532fda: vdiv.f64     d8, d2, d1
00532fde: add          r3, r2
00532fe0: vcvt.f64.u32 d1, s0
00532fe4: ldr          r2, [pc, #0x158]
00532fe6: vstr         d8, [r3]
00532fea: ldr.w        r3, [r8, #4]
00532fee: vmov         s0, r0
00532ff2: vdiv.f64     d11, d2, d1
00532ff6: add          r3, r2
00532ff8: vcvt.f64.u32 d0, s0
00532ffc: ldr          r2, [pc, #0x13c]
00532ffe: vmov         s2, r4
00533002: vstr         d11, [r3]
00533006: ldr.w        r3, [r8, #4]
0053300a: vdiv.f64     d13, d2, d0
0053300e: add          r3, r2
00533010: vcvt.f64.u32 d0, s2
00533014: ldr          r2, [pc, #0x120]
00533016: vmov         s2, r5
0053301a: vstr         d13, [r3]
0053301e: ldr.w        r3, [r8, #4]
00533022: vdiv.f64     d10, d2, d0
00533026: add          r3, r2
00533028: vcvt.f64.u32 d0, s2
0053302c: ldr          r2, [pc, #0x104]
0053302e: ldr          r1, [pc, #0x100]
00533030: vstr         d10, [r3]
00533034: ldr.w        r3, [r8, #4]
00533038: ldr          r0, [pc, #0xf0]
0053303a: vdiv.f64     d12, d2, d0
0053303e: add          r3, r2
00533040: vstr         d12, [r3]
00533044: ldr          r2, [sp]
00533046: bl           #0x426700
0053304a: vcmpe.f64    d8, d11
0053304e: vmrs         apsr_nzcv, fpscr
00533052: bhi          #0x53305c
00533054: ldr          r1, [pc, #0xd0]
00533056: ldr          r0, [pc, #0xcc]
00533058: movs         r3, #1
0053305a: b            #0x5330ec
0053305c: vcmpe.f64    d8, d11
00533060: vmrs         apsr_nzcv, fpscr
00533064: ble          #0x53308e
00533066: vcmpe.f64    d8, d13
0053306a: vmrs         apsr_nzcv, fpscr
0053306e: bhi          #0x53308e
00533070: vcmp.f64     d13, d11
00533074: vmrs         apsr_nzcv, fpscr
00533078: beq          #0x533086
0053307a: vsub.f64     d1, d8, d11
0053307e: vsub.f64     d0, d13, d11
00533082: vdiv.f64     d9, d1, d0
00533086: ldr          r1, [pc, #0x98]
00533088: ldr          r0, [pc, #0x90]
0053308a: movs         r3, #2
0053308c: b            #0x5330ec
0053308e: vcmpe.f64    d8, d13
00533092: vmrs         apsr_nzcv, fpscr
00533096: ble          #0x5330aa
00533098: vcmpe.f64    d8, d10
0053309c: vmrs         apsr_nzcv, fpscr
005330a0: bhs          #0x5330aa
005330a2: ldr          r1, [pc, #0x74]
005330a4: ldr          r0, [pc, #0x6c]
005330a6: movs         r3, #3
005330a8: b            #0x5330ec
005330aa: vcmpe.f64    d8, d10
005330ae: vmrs         apsr_nzcv, fpscr
005330b2: blt          #0x5330dc
005330b4: vcmpe.f64    d8, d12
005330b8: vmrs         apsr_nzcv, fpscr
005330bc: bhs          #0x5330dc
005330be: vcmp.f64     d12, d10
005330c2: vmrs         apsr_nzcv, fpscr
005330c6: beq          #0x5330d4
005330c8: vsub.f64     d1, d8, d10
005330cc: vsub.f64     d0, d12, d10
005330d0: vdiv.f64     d9, d1, d0
005330d4: ldr          r1, [pc, #0x38]
005330d6: ldr          r0, [pc, #0x34]
005330d8: movs         r3, #4
005330da: b            #0x5330ec
005330dc: vcmpe.f64    d8, d12
005330e0: vmrs         apsr_nzcv, fpscr
005330e4: blt          #0x5330f6
005330e6: ldr          r1, [pc, #0x20]
005330e8: ldr          r0, [pc, #0x18]
005330ea: movs         r3, #5
005330ec: str          r3, [r6]
005330ee: vstr         d9, [r6, #8]
005330f2: bl           #0x426700
005330f6: mov          r0, r7
005330f8: add          sp, #0x10
005330fa: vpop         {d8, d9, d10, d11, d12, d13}
005330fe: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
