00530fdc: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00530fe0: add.w        fp, sp, #0x1c
00530fe4: vpush        {d8}
00530fe8: sub          sp, #0xc
00530fea: vldr         d0, [pc, #0x140]
00530fee: ldr          r7, [r0, #4]
00530ff0: mov          r5, r3
00530ff2: movw         r4, #0x4fd6
00530ff6: vstr         d0, [r3, #0x38]
00530ffa: movs         r3, #0
00530ffc: str          r3, [r5, #0x30]
00530ffe: ldrb         r4, [r7, r4]
00531000: mov          sl, r2
00531002: mov          r6, r1
00531004: cmp          r4, #0
00531006: mov          r8, r0
00531008: mov.w        sb, #0
0053100c: beq          #0x5310e2
0053100e: ldr          r4, [r2]
00531010: mov          r1, sp
00531012: mov          r0, r2
00531014: ldr.w        r4, [r4, #0x29c]
00531018: str          r3, [sp]
0053101a: blx          r4
0053101c: movs         r3, #0
0053101e: str          r3, [sp, #4]
00531020: ldr.w        r3, [sl]
00531024: add          r1, sp, #4
00531026: mov          r0, sl
00531028: ldr.w        r3, [r3, #0x50c]
0053102c: blx          r3
0053102e: ldr          r3, [sp]
00531030: vldr         d8, [pc, #0xf0]
00531034: cmp          r3, #1
00531036: bne          #0x531044
00531038: ldr          r3, [sp, #4]
0053103a: cmp          r3, #1
0053103c: bne          #0x531044
0053103e: vstr         d8, [r5, #0x38]
00531042: b            #0x531050
00531044: mov          r1, r6
00531046: mov          r0, r8
00531048: bl           #0x531134
0053104c: vstr         d0, [r5, #0x38]
00531050: ldr          r3, [r6]
00531052: cmp          r3, #2
00531054: bne          #0x531076
00531056: vldr         d0, [r5, #0x38]
0053105a: vcmp.f64     d0, #0
0053105e: vmrs         apsr_nzcv, fpscr
00531062: beq          #0x531088
00531064: vcmp.f64     d0, d8
00531068: vmrs         apsr_nzcv, fpscr
0053106c: it           eq
0053106e: moveq        r3, #0xd
00531070: beq          #0x53109c
00531072: movs         r3, #0xc
00531074: b            #0x53109c
00531076: cmp          r3, #3
00531078: bne          #0x53109e
0053107a: vldr         d0, [r5, #0x38]
0053107e: vcmp.f64     d0, #0
00531082: vmrs         apsr_nzcv, fpscr
00531086: bne          #0x53108c
00531088: movs         r3, #0xb
0053108a: b            #0x53109c
0053108c: vcmp.f64     d0, d8
00531090: vmrs         apsr_nzcv, fpscr
00531094: it           eq
00531096: moveq        r3, #0xf
00531098: it           ne
0053109a: movne        r3, #0xe
0053109c: str          r3, [r5, #0x30]
0053109e: vldr         d0, [r5, #0x38]
005310a2: vcmpe.f64    d0, d8
005310a6: vmrs         apsr_nzcv, fpscr
005310aa: bhs          #0x5310da
005310ac: ldr          r3, [pc, #0x70]
005310ae: vldr         d0, [pc, #0x68]
005310b2: ldr          r1, [pc, #0x60]
005310b4: add          r3, r7
005310b6: ldr          r0, [pc, #0x58]
005310b8: vldr         d1, [r3]
005310bc: vmul.f64     d0, d1, d0
005310c0: vcvt.s32.f64 s0, d0
005310c4: vmov         r2, s0
005310c8: bl           #0x426700
005310cc: mov          r2, r5
005310ce: mov          r1, sl
005310d0: mov          r0, r8
005310d2: bl           #0x530f80
005310d6: mov          sb, r0
005310d8: b            #0x5310e2
005310da: ldr          r1, [pc, #0x30]
005310dc: ldr          r0, [pc, #0x28]
005310de: bl           #0x426700
005310e2: ldr          r2, [r5, #0x30]
005310e4: ldr          r3, [pc, #0x1c]
005310e6: mov          r0, sb
005310e8: str          r2, [r7, r3]
005310ea: ldr          r3, [pc, #0x14]
005310ec: vldr         d0, [r5, #0x38]
005310f0: add          r3, r7
005310f2: vstr         d0, [r3]
005310f6: add          sp, #0xc
005310f8: vpop         {d8}
005310fc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
