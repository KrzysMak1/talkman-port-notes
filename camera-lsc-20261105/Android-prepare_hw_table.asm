00003e04: push         {r4, r5, r6, r7, lr}
00003e06: sub          sp, #0xc
00003e08: cmp          r0, #0
00003e0a: beq.w        #0x3f8a
00003e0e: cmp          r1, #0
00003e10: beq.w        #0x3f8a
00003e14: ldr.w        r2, [r1, #0x708]
00003e18: vmov.f64     d16, #-5.000000e-01
00003e1c: mov.w        ip, #0
00003e20: movs         r4, #0
00003e22: ubfx         r3, r2, #0x18, #6
00003e26: ubfx         r2, r2, #0x12, #6
00003e2a: adds         r3, #2
00003e2c: adds         r2, #2
00003e2e: vmov.f64     d17, #5.000000e-01
00003e32: mul          lr, r2, r3
00003e36: mov          r3, r0
00003e38: movs         r2, #0
00003e3a: vldr         s0, [pc, #0x180]
00003e3e: vldr         s2, [r3]
00003e42: add.w        r4, r1, r4, lsl #2
00003e46: vldr         s4, [r3, #0x374]
00003e4a: adds         r2, #1
00003e4c: vmul.f32     s2, s2, s0
00003e50: adds         r3, #4
00003e52: vmul.f32     s4, s4, s0
00003e56: vmov.f64     d19, d17
00003e5a: vmov.f64     d21, d17
00003e5e: vcmpe.f32    s2, #0
00003e62: vmrs         apsr_nzcv, fpscr
00003e66: vcmpe.f32    s4, #0
00003e6a: vcvt.f64.f32 d18, s2
00003e6e: vcvt.f64.f32 d20, s4
00003e72: it           mi
00003e74: vmovmi.f64   d19, d16
00003e78: vmrs         apsr_nzcv, fpscr
00003e7c: vadd.f64     d18, d18, d19
00003e80: it           mi
00003e82: vmovmi.f64   d21, d16
00003e86: vcvt.s32.f64 s2, d18
00003e8a: vmov         r5, s2
00003e8e: vadd.f64     d19, d20, d21
00003e92: vcvt.s32.f64 s4, d19
00003e96: uxth         r5, r5
00003e98: cmp.w        ip, r5, lsr #13
00003e9c: mov          r6, r5
00003e9e: it           ne
00003ea0: movwne       r6, #0x1fff
00003ea4: cmp.w        r5, #0x400
00003ea8: vmov         r5, s4
00003eac: bfc          r6, #0xd, #0x13
00003eb0: it           lo
00003eb2: movlo.w      r6, #0x400
00003eb6: uxth         r5, r5
00003eb8: mov          r7, r5
00003eba: cmp.w        ip, r5, lsr #13
00003ebe: it           ne
00003ec0: movwne       r7, #0x1fff
00003ec4: cmp.w        r5, #0x400
00003ec8: lsl.w        r7, r7, #0xd
00003ecc: it           lo
00003ece: movlo.w      r7, #0x800000
00003ed2: orr.w        r5, r7, r6
00003ed6: str          r5, [r4, #8]
00003ed8: uxth         r4, r2
00003eda: cmp          r4, lr
00003edc: blo          #0x3e3e
00003ede: add.w        r0, r0, #0x6e8
00003ee2: movs         r3, #0
00003ee4: movs         r4, #0
00003ee6: movs         r2, #0
00003ee8: vldr         s2, [r0]
00003eec: adds         r2, #1
00003eee: vldr         s4, [r0, #0x374]
00003ef2: adds         r0, #4
00003ef4: vmul.f32     s2, s2, s0
00003ef8: vmul.f32     s4, s4, s0
00003efc: vmov.f64     d19, d17
00003f00: vmov.f64     d21, d17
00003f04: vcmpe.f32    s2, #0
00003f08: vmrs         apsr_nzcv, fpscr
00003f0c: vcmpe.f32    s4, #0
00003f10: vcvt.f64.f32 d18, s2
00003f14: vcvt.f64.f32 d20, s4
00003f18: it           mi
00003f1a: vmovmi.f64   d19, d16
00003f1e: vmrs         apsr_nzcv, fpscr
00003f22: vadd.f64     d18, d18, d19
00003f26: it           mi
00003f28: vmovmi.f64   d21, d16
00003f2c: vcvt.s32.f64 s2, d18
00003f30: vmov         r7, s2
00003f34: vadd.f64     d19, d20, d21
00003f38: vcvt.s32.f64 s4, d19
00003f3c: uxth         r6, r7
00003f3e: cmp.w        r3, r6, lsr #13
00003f42: mov          r7, r6
00003f44: it           ne
00003f46: movwne       r7, #0x1fff
00003f4a: cmp.w        r6, #0x400
00003f4e: vmov         r6, s4
00003f52: bfc          r7, #0xd, #0x13
00003f56: it           lo
00003f58: movlo.w      r7, #0x400
00003f5c: uxth         r5, r6
00003f5e: mov          r6, r5
00003f60: cmp.w        r3, r5, lsr #13
00003f64: it           ne
00003f66: movwne       r6, #0x1fff
00003f6a: cmp.w        r5, #0x400
00003f6e: lsl.w        r6, r6, #0xd
00003f72: it           lo
00003f74: movlo.w      r6, #0x800000
00003f78: orrs         r7, r6
00003f7a: add.w        r6, r1, r4, lsl #2
00003f7e: uxth         r4, r2
00003f80: cmp          r4, lr
00003f82: str.w        r7, [r6, #0x38c]
00003f86: blo          #0x3ee8
00003f88: b            #0x3faa
00003f8a: ldr.w        ip, [pc, #0x24]
00003f8e: movw         r4, #0x43e
00003f92: ldr          r2, [pc, #0x20]
00003f94: ldr          r3, [pc, #0x20]
00003f96: add          ip, pc
00003f98: add          r2, pc
00003f9a: strd         r4, r0, [sp]
00003f9e: add          r3, pc
00003fa0: str          r1, [sp, #8]
00003fa2: movs         r0, #6
00003fa4: mov          r1, ip
00003fa6: blx          #0x1614
00003faa: add          sp, #0xc
00003fac: pop          {r4, r5, r6, r7, pc}
00003fae: nop          
00003fb0: subs         r6, #0x42
00003fb2: movs         r0, r0
00003fb4: subs         r7, #0x32
00003fb6: movs         r0, r0
00003fb8: ldr          r4, [pc, #0x18c]
00003fba: movs         r0, r0
00003fbc: movs         r0, r0
00003fbe: add          r8, r0
