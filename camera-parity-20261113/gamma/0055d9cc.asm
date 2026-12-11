0055d9cc: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0055d9d0: add.w        fp, sp, #0x1c
0055d9d4: vpush        {d8}
0055d9d8: sub          sp, #0x1c
0055d9da: vmov         r7, s0
0055d9de: mov.w        sl, #-0x80000000
0055d9e2: bic.w        r2, r7, sl
0055d9e6: cmp          r2, r7
0055d9e8: vmov.f32     s17, s1
0055d9ec: vmov.f32     s16, s0
0055d9f0: bne          #0x55d9f8
0055d9f2: mov.w        lr, #1
0055d9f6: b            #0x55d9fc
0055d9f8: mov.w        lr, #0
0055d9fc: vmov         r6, s17
0055da00: mov.w        r1, #0x3f800000
0055da04: bic.w        r0, r6, sl
0055da08: cmp          r0, r6
0055da0a: it           eq
0055da0c: moveq        r5, #1
0055da0e: it           ne
0055da10: movne        r5, #0
0055da12: cmp          r7, r1
0055da14: bne          #0x55da38
0055da16: vmov.f32     s2, #1.000000e+00
0055da1a: vadd.f32     s1, s17, s2
0055da1e: vmov.f32     s0, #2.000000e+00
0055da22: vcmp.f32     s1, s0
0055da26: vmrs         apsr_nzcv, fpscr
0055da2a: bne.w        #0x55dd00
0055da2e: dmb          ish
0055da32: movs         r3, #1
0055da34: str          r3, [sp, #0x10]
0055da36: b            #0x55dd00
0055da38: mov.w        r4, #0x7f800000
0055da3c: cbnz         r0, #0x55da7e
0055da3e: and.w        r3, r2, r4
0055da42: cmp          r3, r4
0055da44: bne          #0x55da74
0055da46: bfc          r2, #0x17, #9
0055da4a: cbz          r2, #0x55da74
0055da4c: movs         r3, #2
0055da4e: str          r3, [sp, #0xc]
0055da50: movs         r3, #0x21
0055da52: movs         r1, #1
0055da54: str          r1, [sp, #4]
0055da56: str          r1, [sp]
0055da58: str          r3, [sp, #8]
0055da5a: mov          r2, r7
0055da5c: ldr          r0, [pc, #0x2b0] ; 0x5a1d40 powf
0055da5e: vmov.f32     s0, s16
0055da62: vmov.f32     s1, s17
0055da66: movs         r3, #0
0055da68: movs         r1, #0x1d
0055da6a: bl           #0x55df08
0055da6e: vmov.f32     s2, s0
0055da72: b            #0x55dd00
0055da74: vmov.f32     s2, #1.000000e+00
0055da78: vadd.f32     s1, s16, s2
0055da7c: b            #0x55da1e
0055da7e: and.w        sb, r2, r4
0055da82: cmp          sb, r4
0055da84: bne          #0x55dab6
0055da86: mov          r3, r2
0055da88: bfc          r3, #0x17, #9
0055da8c: cbz          r3, #0x55dab6
0055da8e: cmn.w        r7, #0x400000
0055da92: bne          #0x55da4c
0055da94: and.w        r3, r0, r4
0055da98: cmp          r3, r4
0055da9a: bne          #0x55da4c
0055da9c: bfc          r0, #0x17, #9
0055daa0: cmp          r0, #0
0055daa2: beq          #0x55da4c
0055daa4: movs         r3, #2
0055daa6: str          r3, [sp, #0xc]
0055daa8: movs         r3, #0x21
0055daaa: movs         r1, #1
0055daac: str          r1, [sp, #4]
0055daae: str          r1, [sp]
0055dab0: str          r3, [sp, #8]
0055dab2: mov          r2, r6
0055dab4: b            #0x55da5c
0055dab6: and.w        r8, r0, r4
0055daba: cmp          r8, r4
0055dabc: bne          #0x55dada
0055dabe: mov          r3, r0
0055dac0: bfc          r3, #0x17, #9
0055dac4: cbz          r3, #0x55dada
0055dac6: cmn.w        r6, #0x400000
0055daca: bne          #0x55daa4
0055dacc: cmp          sb, r4
0055dace: bne          #0x55daa4
0055dad0: bfc          r2, #0x17, #9
0055dad4: cmp          r2, #0
0055dad6: beq          #0x55daa4
0055dad8: b            #0x55da4c
0055dada: cmp          r6, r1
0055dadc: bne          #0x55dae4
0055dade: vmov.f32     s2, s16
0055dae2: b            #0x55dd00
0055dae4: cmp.w        r8, #0x4f000000
0055dae8: bls          #0x55db72
0055daea: cmp          r0, r4
0055daec: it           eq
0055daee: moveq        r3, #1
0055daf0: it           ne
0055daf2: movne        r3, #0
0055daf4: cbz          r5, #0x55db4c
0055daf6: cbnz         r2, #0x55dafe
0055daf8: vldr         s2, [pc, #0x218]
0055dafc: b            #0x55dd00
0055dafe: cmp          r2, r1
0055db00: bhs          #0x55db1a
0055db02: cmp          r3, #0
0055db04: bne          #0x55daf8
0055db06: movs         r3, #2
0055db08: str          r3, [sp, #0xc]
0055db0a: movs         r3, #0x22
0055db0c: str          r3, [sp, #8]
0055db0e: movs         r3, #0x18
0055db10: str          r3, [sp, #4]
0055db12: movs         r3, #4
0055db14: str          r3, [sp]
0055db16: movs         r2, #0
0055db18: b            #0x55da5c
0055db1a: bne          #0x55db22
0055db1c: vmov.f32     s2, #1.000000e+00
0055db20: b            #0x55dd00
0055db22: cbz          r3, #0x55db38
0055db24: movs         r3, #0
0055db26: str          r3, [sp, #0x10]
0055db28: add          r0, sp, #0x10
0055db2a: movs         r2, #0
0055db2c: movs         r1, #0
0055db2e: bl           #0x55dd30
0055db32: vmov         s2, r4
0055db36: b            #0x55dd00
0055db38: movs         r3, #2
0055db3a: str          r3, [sp, #0xc]
0055db3c: movs         r3, #0x22
0055db3e: str          r3, [sp, #8]
0055db40: movs         r3, #0x14
0055db42: str          r3, [sp, #4]
0055db44: movs         r3, #3
0055db46: str          r3, [sp]
0055db48: mov          r2, r4
0055db4a: b            #0x55da5c
0055db4c: cbnz         r2, #0x55db5a
0055db4e: movs         r3, #2
0055db50: movs         r2, #0x22
0055db52: str          r2, [sp, #8]
0055db54: str          r3, [sp, #0xc]
0055db56: str          r3, [sp, #4]
0055db58: b            #0x55db46
0055db5a: cmp          r2, r1
0055db5c: bhs          #0x55db6a
0055db5e: cmp          r3, #0
0055db60: beq          #0x55db38
0055db62: movs         r3, #0
0055db64: str          r3, [sp, #0x14]
0055db66: add          r0, sp, #0x14
0055db68: b            #0x55db2a
0055db6a: bne          #0x55db02
0055db6c: vmov.f32     s2, #-1.000000e+00
0055db70: b            #0x55dd00
0055db72: ubfx         r3, r6, #0x17, #8
0055db76: subs         r3, #0x7e
0055db78: movs         r1, #1
0055db7a: cmp          r3, #1
0055db7c: blt          #0x55db92
0055db7e: cmp          r3, #0x18
0055db80: bgt          #0x55dba6
0055db82: rsb.w        r8, r3, #0x18
0055db86: movs         r3, #1
0055db88: lsl.w        r3, r3, r8
0055db8c: subs         r3, r3, #1
0055db8e: tst          r3, r6
0055db90: beq          #0x55db96
0055db92: movs         r3, #0
0055db94: b            #0x55dba8
0055db96: bic.w        r3, r6, r3
0055db9a: lsr.w        r3, r3, r8
0055db9e: tst          r3, r1
0055dba0: it           ne
0055dba2: movne        r3, #1
0055dba4: bne          #0x55dba8
0055dba6: movs         r3, #2
0055dba8: cmp          sb, r4
0055dbaa: bne          #0x55dbd0
0055dbac: cmp.w        lr, #0
0055dbb0: beq          #0x55dbb8
0055dbb2: cmp          r5, #0
0055dbb4: beq          #0x55daf8
0055dbb6: b            #0x55dade
0055dbb8: cmp          r3, #1
0055dbba: bne          #0x55dbc6
0055dbbc: cmp          r5, #0
0055dbbe: bne          #0x55dade
0055dbc0: vldr         s2, [pc, #0x168]
0055dbc4: b            #0x55dd00
0055dbc6: cmp          r5, #0
0055dbc8: beq          #0x55daf8
0055dbca: vneg.f32     s2, s16
0055dbce: b            #0x55dd00
0055dbd0: cbnz         r2, #0x55dc24
0055dbd2: cmp.w        lr, #0
0055dbd6: beq          #0x55dbee
0055dbd8: cmp          r5, #0
0055dbda: bne          #0x55dade
0055dbdc: movs         r3, #2
0055dbde: movs         r2, #0x22
0055dbe0: str          r2, [sp, #8]
0055dbe2: str          r3, [sp, #0xc]
0055dbe4: str          r3, [sp, #4]
0055dbe6: str          r3, [sp]
0055dbe8: bfi          r7, r4, #0, #0x1f
0055dbec: b            #0x55da5a
0055dbee: cbz          r5, #0x55dbf6
0055dbf0: cmp          r3, #1
0055dbf2: bne          #0x55dbca
0055dbf4: b            #0x55dade
0055dbf6: ldr          r0, [pc, #0x118] ; 0x5a1d40 powf
0055dbf8: cmp          r3, #1
0055dbfa: vmov.f32     s1, s17
0055dbfe: vmov.f32     s0, s16
0055dc02: bne          #0x55dc14
0055dc04: movs         r3, #2
0055dc06: movs         r2, #0x22
0055dc08: str          r2, [sp, #8]
0055dc0a: str          r3, [sp, #0xc]
0055dc0c: str          r3, [sp, #4]
0055dc0e: ldr          r2, [pc, #0x118] ; 0xff800000
0055dc10: str          r3, [sp]
0055dc12: b            #0x55da66
0055dc14: movs         r3, #2
0055dc16: movs         r2, #0x22
0055dc18: str          r2, [sp, #8]
0055dc1a: str          r3, [sp, #0xc]
0055dc1c: str          r3, [sp, #4]
0055dc1e: str          r3, [sp]
0055dc20: mov          r2, r4
0055dc22: b            #0x55da66
0055dc24: movs         r5, #0
0055dc26: cmp.w        lr, #0
0055dc2a: bne          #0x55dc38
0055dc2c: cbz          r3, #0x55dc4c
0055dc2e: vmov         s16, r2
0055dc32: cmp          r3, #1
0055dc34: bne          #0x55dc48
0055dc36: movs         r5, #1
0055dc38: cmp.w        r0, #0x2e800000
0055dc3c: bhs          #0x55dc5c
0055dc3e: vmov.f32     s0, #1.000000e+00
0055dc42: vadd.f32     s2, s17, s0
0055dc46: b            #0x55dd00
0055dc48: movs         r5, #0
0055dc4a: b            #0x55dc38
0055dc4c: movs         r3, #2
0055dc4e: str          r3, [sp, #0xc]
0055dc50: movs         r3, #0x21
0055dc52: ldr          r2, [pc, #0xd0] ; 0xffc00000
0055dc54: str          r3, [sp, #8]
0055dc56: str          r1, [sp, #4]
0055dc58: str          r1, [sp]
0055dc5a: b            #0x55da5c
0055dc5c: vcvt.f64.f32 d0, s16
0055dc60: bl           #0x55f1d8
0055dc64: vcvt.f64.f32 d1, s17
0055dc68: vmul.f64     d0, d1, d0
0055dc6c: bl           #0x55f444
0055dc70: vldr         d2, [pc, #0xa8]
0055dc74: vmov.f64     d1, d0
0055dc78: vcmpe.f64    d0, d2
0055dc7c: vmrs         apsr_nzcv, fpscr
0055dc80: ble          #0x55dcae
0055dc82: ldr          r0, [pc, #0x8c] ; 0x5a1d40 powf
0055dc84: vmov.f32     s1, s17
0055dc88: vmov.f32     s0, s16
0055dc8c: cbz          r5, #0x55dc9e
0055dc8e: movs         r3, #2
0055dc90: str          r3, [sp, #0xc]
0055dc92: movs         r3, #0x22
0055dc94: str          r3, [sp, #8]
0055dc96: movs         r3, #0x14
0055dc98: str          r3, [sp, #4]
0055dc9a: movs         r3, #3
0055dc9c: b            #0x55dc0e
0055dc9e: movs         r3, #2
0055dca0: str          r3, [sp, #0xc]
0055dca2: movs         r3, #0x22
0055dca4: str          r3, [sp, #8]
0055dca6: movs         r3, #0x14
0055dca8: str          r3, [sp, #4]
0055dcaa: movs         r3, #3
0055dcac: b            #0x55dc1e
0055dcae: vldr         d0, [pc, #0x64]
0055dcb2: vcmpe.f64    d1, d0
0055dcb6: vmrs         apsr_nzcv, fpscr
0055dcba: bhs          #0x55dcf0
0055dcbc: ldr          r0, [pc, #0x50] ; 0x5a1d40 powf
0055dcbe: vmov.f32     s1, s17
0055dcc2: vmov.f32     s0, s16
0055dcc6: cbz          r5, #0x55dcdc
0055dcc8: movs         r3, #2
0055dcca: str          r3, [sp, #0xc]
0055dccc: movs         r3, #0x22
0055dcce: str          r3, [sp, #8]
0055dcd0: movs         r3, #0x18
0055dcd2: str          r3, [sp, #4]
0055dcd4: movs         r3, #4
0055dcd6: str          r3, [sp]
0055dcd8: mov          r2, sl
0055dcda: b            #0x55da66
0055dcdc: movs         r3, #2
0055dcde: str          r3, [sp, #0xc]
0055dce0: movs         r3, #0x22
0055dce2: str          r3, [sp, #8]
0055dce4: movs         r3, #0x18
0055dce6: str          r3, [sp, #4]
0055dce8: movs         r3, #4
0055dcea: str          r3, [sp]
0055dcec: movs         r2, #0
0055dcee: b            #0x55da66
0055dcf0: cbz          r5, #0x55dcfc
0055dcf2: vneg.f64     d0, d1
0055dcf6: vcvt.f32.f64 s2, d0
0055dcfa: b            #0x55dd00
0055dcfc: vcvt.f32.f64 s2, d1
0055dd00: vmov.f32     s0, s2
0055dd04: add          sp, #0x1c
0055dd06: vpop         {d8}
0055dd0a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
