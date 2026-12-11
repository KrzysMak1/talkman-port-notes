2a38: push         {r4, r5, r7, lr}
2a3a: sub          sp, #0x10
2a3c: cbz          r0, #0x2a76
2a3e: cbz          r1, #0x2a76
2a40: cbz          r2, #0x2a76
2a42: ldrh         r3, [r2]
2a44: cbz          r3, #0x2aa0
2a46: ldrh.w       ip, [r1]
2a4a: vmov         s4, r3
2a4e: ldrh         r4, [r1, #2]
2a50: vldr         s2, [pc, #0x124]
2a54: sub.w        r4, r4, ip
2a58: vmov         s0, r4
2a5c: vcvt.f32.s32 s0, s0
2a60: vcvt.f32.u32 s4, s4
2a64: vmul.f32     s0, s0, s2
2a68: vdiv.f32     s0, s0, s4
2a6c: vcvt.u32.f32 s0, s0
2a70: vmov         r3, s0
2a74: b            #0x2aa4
2a76: ldr.w        lr, [pc, #0xf4]
2a7a: movw         r4, #0x777
2a7e: ldr.w        ip, [pc, #0xf0]
2a82: ldr          r3, [pc, #0xf0]
2a84: add          lr, pc
2a86: add          ip, pc
2a88: strd         r4, r0, [sp]
2a8c: add          r3, pc
2a8e: strd         r1, r2, [sp, #8]
2a92: movs         r0, #6
2a94: mov          r1, lr
2a96: mov          r2, ip
2a98: blx          #0xf54
2a9c: movs         r0, #0
2a9e: b            #0x2b68
2aa0: mov.w        r3, #0x200
2aa4: vmov.f64     d16, #-5.000000e-01
2aa8: mov          ip, r0
2aaa: str          r3, [ip], #4
2aae: add.w        lr, r2, #2
2ab2: movs         r3, #0
2ab4: vmov.f64     d17, #5.000000e-01
2ab8: vldr         s0, [pc, #0xbc]
2abc: adds         r4, r1, r3
2abe: vmov.f64     d19, d17
2ac2: ldrh         r5, [r4, #2]
2ac4: ldrh         r4, [r4, #4]
2ac6: subs         r4, r4, r5
2ac8: add.w        r5, lr, r3
2acc: vmov         s2, r4
2ad0: vcvt.f32.s32 s2, s2
2ad4: ldrh.w       r4, [lr, r3]
2ad8: ldrh         r5, [r5, #-0x2]
2adc: subs         r4, r4, r5
2ade: vmov         s4, r4
2ae2: vcvt.f32.s32 s4, s4
2ae6: vmul.f32     s2, s2, s0
2aea: vdiv.f32     s2, s2, s4
2aee: vcmpe.f32    s2, #0
2af2: vmrs         apsr_nzcv, fpscr
2af6: vcvt.f64.f32 d18, s2
2afa: it           mi
2afc: vmovmi.f64   d19, d16
2b00: vadd.f64     d18, d18, d19
2b04: vcvt.s32.f64 s2, d18
2b08: vmov         r4, s2
2b0c: str.w        r4, [ip, r3, lsl #1]
2b10: adds         r3, #2
2b12: cmp          r3, #0xe
2b14: bne          #0x2abc
2b16: ldrh         r2, [r2, #0xe]
2b18: movw         r3, #0xffe
2b1c: cmp          r2, r3
2b1e: bhi          #0x2b62
2b20: ldrh         r1, [r1, #0x10]
2b22: movw         r3, #0xfff
2b26: subs         r1, r3, r1
2b28: vmov         s2, r1
2b2c: subs         r1, r3, r2
2b2e: vcvt.f32.s32 s2, s2
2b32: vmov         s4, r1
2b36: vcvt.f32.s32 s4, s4
2b3a: vmul.f32     s0, s2, s0
2b3e: vdiv.f32     s0, s0, s4
2b42: vcmpe.f32    s0, #0
2b46: vmrs         apsr_nzcv, fpscr
2b4a: vcvt.f64.f32 d18, s0
2b4e: it           mi
2b50: vmovmi.f64   d17, d16
2b54: vadd.f64     d16, d18, d17
2b58: vcvt.s32.f64 s0, d16
2b5c: vstr         s0, [r0, #0x20]
2b60: b            #0x2b66
2b62: movs         r1, #0
2b64: str          r1, [r0, #0x20]
2b66: movs         r0, #1
2b68: add          sp, #0x10
2b6a: pop          {r4, r5, r7, pc}
2b6c: adds         r4, r2, #0
2b6e: movs         r0, r0
2b70: adds         r4, r7, #3
2b72: movs         r0, r0
2b74: movs         r1, #0xf9
2b76: movs         r0, r0
2b78: movs         r0, r0
2b7a: add          r0, r0
