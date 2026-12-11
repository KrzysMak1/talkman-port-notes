005329b0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
005329b4: add.w        fp, sp, #0x1c
005329b8: vpush        {d8, d9, d10, d11, d12}
005329bc: sub          sp, #0x74
005329be: mov          r8, r0
005329c0: ldr.w        r0, [pc, #0x408]
005329c4: mov          r5, r2
005329c6: str          r1, [sp, #0x1c]
005329c8: movw         r2, #0x474
005329cc: movs         r1, #0
005329ce: vmov.f32     s17, s1
005329d2: vmov.f32     s16, s0
005329d6: mov          r7, r3
005329d8: bl           #0x401040
005329dc: add          r4, sp, #0x20
005329de: str          r4, [sp, #8]
005329e0: ldr          r6, [sp, #0xd4]
005329e2: ldr.w        sb, [sp, #0xd0]
005329e6: add          r4, sp, #0x28
005329e8: ldr          r1, [sp, #0xc4]
005329ea: ldr          r0, [sp, #0xc0]
005329ec: str          r4, [sp, #4]
005329ee: add          r4, sp, #0x24
005329f0: add          r3, sp, #0x18
005329f2: add          r2, sp, #0x2c
005329f4: str          r4, [sp]
005329f6: str          r6, [sp, #0x10]
005329f8: str.w        sb, [sp, #0xc]
005329fc: bl           #0x532dec
00532a00: vcvt.s32.f32 s0, s16
00532a04: ldrd         r3, r1, [sp, #0x28]
00532a08: vmov         r4, s0
00532a0c: vcvt.s32.f32 s0, s17
00532a10: mul          r2, r4, r1
00532a14: vmov         r0, s0
00532a18: mul          r3, r2, r3
00532a1c: mul          r2, r0, r1
00532a20: str          r3, [sp, #0x2c]
00532a22: ldr          r3, [sp, #0x20]
00532a24: mul          r3, r2, r3
00532a28: str          r3, [sp, #0x30]
00532a2a: ldr          r3, [sp, #0x18]
00532a2c: mul          r4, r4, r3
00532a30: ldr          r3, [sp, #0x24]
00532a32: str          r4, [sp, #0x5c]
00532a34: mul          r3, r0, r3
00532a38: mov          r0, r8
00532a3a: str          r3, [sp, #0x28]
00532a3c: asrs         r3, r5, #1
00532a3e: subs         r3, r3, #1
00532a40: vmov         s0, r3
00532a44: asrs         r3, r7, #1
00532a46: subs         r3, r3, #1
00532a48: vcvt.f32.s32 s1, s0
00532a4c: vldr         s0, [pc, #0x398]
00532a50: vmul.f32     s25, s1, s0
00532a54: vmov         s0, r3
00532a58: vcvt.f32.s32 s1, s0
00532a5c: vldr         s0, [pc, #0x384]
00532a60: vdiv.f32     s24, s1, s0
00532a64: bl           #0x5328b4
00532a68: ldr          r3, [r6]
00532a6a: mov.w        sl, #0
00532a6e: str          r3, [sp, #0x58]
00532a70: adds         r3, r3, #1
00532a72: str          r3, [sp, #0x18]
00532a74: cmp          r3, #0
00532a76: ble.w        #0x532d94
00532a7a: ldr          r3, [sp, #0xcc]
00532a7c: ldr.w        r6, [sb]
00532a80: ldr          r2, [sp, #0xc8]
00532a82: ldr          r0, [sp, #0x28]
00532a84: add.w        r3, r3, r3, lsr #31
00532a88: adds         r5, r6, #1
00532a8a: rsb          r7, r0, r3, asr #1
00532a8e: movs         r1, #0
00532a90: vldr         s17, [pc, #0x34c]
00532a94: vldr         d9, [pc, #0x340]
00532a98: vldr         d10, [pc, #0x334]
00532a9c: add.w        lr, r2, r2, lsr #31
00532aa0: ldrd         r0, r3, [sp, #0x18]
00532aa4: ldr          r2, [sp, #0x30]
00532aa6: str          r7, [sp, #0x64]
00532aa8: str          r6, [sp, #0x54]
00532aaa: str          r5, [sp, #0x4c]
00532aac: str          r1, [sp, #0x20]
00532aae: str.w        lr, [sp, #0x6c]
00532ab2: mov.w        r8, #0
00532ab6: cmp          r5, #0
00532ab8: ble.w        #0x532d80
00532abc: adds         r3, r7, r1
00532abe: ldr          r1, [sp, #0x1c]
00532ac0: vmov         s0, r3
00532ac4: rsb          r3, r4, lr, asr #1
00532ac8: mov          r7, r1
00532aca: vcvt.f32.s32 s0, s0
00532ace: str          r3, [sp, #0x24]
00532ad0: vadd.f32     s0, s0, s24
00532ad4: vdiv.f32     s23, s0, s24
00532ad8: vmov         s0, r3
00532adc: vcvt.f32.s32 s0, s0
00532ae0: vadd.f32     s0, s0, s25
00532ae4: vdiv.f32     s16, s0, s25
00532ae8: vmov.f32     s0, s16
00532aec: bl           #0x40217c
00532af0: vmov.f32     s1, s0
00532af4: vmov.f32     s0, s23
00532af8: vcvt.s32.f32 s1, s1
00532afc: vmov         r4, s1
00532b00: str          r4, [sp, #0x40]
00532b02: vmov         s1, r4
00532b06: vcvt.f32.s32 s1, s1
00532b0a: vsub.f32     s16, s16, s1
00532b0e: bl           #0x40217c
00532b12: cmp.w        sl, #0
00532b16: vcvt.s32.f32 s4, s0
00532b1a: vmov         sb, s4
00532b1e: vmov         s4, sb
00532b22: vcvt.f32.s32 s4, s4
00532b26: vsub.f32     s22, s23, s4
00532b2a: beq.w        #0x532cb8
00532b2e: cmp.w        r8, #0
00532b32: beq.w        #0x532cb8
00532b36: ldr          r3, [sp, #0x58]
00532b38: cmp          sl, r3
00532b3a: beq.w        #0x532cb8
00532b3e: cmp          r8, r6
00532b40: beq.w        #0x532cb8
00532b44: add          r3, sp, #0x68
00532b46: add          r2, sp, #0x48
00532b48: add          r1, sp, #0x60
00532b4a: add          r0, sp, #0x34
00532b4c: vmov.f32     s0, s16
00532b50: bl           #0x53282c
00532b54: add          r3, sp, #0x44
00532b56: add          r2, sp, #0x3c
00532b58: add          r1, sp, #0x50
00532b5a: add          r0, sp, #0x38
00532b5c: vmov.f32     s0, s22
00532b60: bl           #0x53282c
00532b64: add.w        r3, sb, sb, lsl #3
00532b68: lsl.w        r1, sb, #2
00532b6c: ldr.w        lr, [pc, #0x25c]
00532b70: add.w        r3, sb, r3, lsl #1
00532b74: subs         r2, r1, #4
00532b76: adds         r5, r3, r4
00532b78: add.w        r3, r2, r2, lsl #3
00532b7c: add.w        r3, r2, r3, lsl #1
00532b80: add.w        r0, lr, r5, lsl #2
00532b84: vldr         s10, [sp, #0x60]
00532b88: vldr         s0, [r0]
00532b8c: add.w        r6, r3, r4, lsl #2
00532b90: add.w        r4, r6, lr
00532b94: adds         r2, r1, #4
00532b96: vldr         s2, [r4]
00532b9a: vldr         s1, [r4, #-4]
00532b9e: ldr.w        lr, [sp, #0x40]
00532ba2: ldr          r4, [pc, #0x228]
00532ba4: add.w        r3, r2, r2, lsl #3
00532ba8: vldr         s9, [sp, #0x34]
00532bac: vmul.f32     s4, s0, s10
00532bb0: vldr         s0, [r0, #-4]
00532bb4: add.w        r3, r2, r3, lsl #1
00532bb8: add.w        r0, r3, lr, lsl #2
00532bbc: add.w        r2, r4, r5, lsl #2
00532bc0: adds         r3, r0, r4
00532bc2: vldr         s8, [sp, #0x48]
00532bc6: vmla.f32     s4, s0, s9
00532bca: vldr         s0, [r2, #4]
00532bce: vmul.f32     s3, s2, s10
00532bd2: vldr         s2, [r3]
00532bd6: adds         r1, r6, r4
00532bd8: vmla.f32     s4, s8, s0
00532bdc: vldr         s0, [r1, #4]
00532be0: vldr         s6, [sp, #0x68]
00532be4: vmla.f32     s3, s1, s9
00532be8: vldr         s1, [r3, #-4]
00532bec: vmul.f32     s7, s2, s10
00532bf0: vldr         s2, [r2, #8]
00532bf4: add.w        r2, sb, #2
00532bf8: add          r0, r4
00532bfa: vmla.f32     s3, s8, s0
00532bfe: vldr         s0, [sp, #0x50]
00532c02: add.w        r3, r2, r2, lsl #3
00532c06: vmla.f32     s7, s1, s9
00532c0a: vldr         s1, [r0, #4]
00532c0e: vmla.f32     s4, s6, s2
00532c12: vldr         s2, [r1, #8]
00532c16: add.w        r3, r2, r3, lsl #1
00532c1a: add.w        r2, r3, lr
00532c1e: vmul.f32     s5, s4, s0
00532c22: vldr         s0, [sp, #0x38]
00532c26: add.w        r3, r4, r2, lsl #2
00532c2a: vmla.f32     s3, s6, s2
00532c2e: vmla.f32     s7, s8, s1
00532c32: vldr         s1, [r0, #8]
00532c36: vldr         s2, [r3]
00532c3a: vmla.f32     s5, s3, s0
00532c3e: vldr         s0, [sp, #0x3c]
00532c42: vldr         s3, [r3, #-4]
00532c46: vmla.f32     s7, s6, s1
00532c4a: vmul.f32     s4, s10, s2
00532c4e: add.w        r3, r4, r2, lsl #2
00532c52: vmla.f32     s5, s7, s0
00532c56: vmla.f32     s4, s9, s3
00532c5a: vldr         s2, [sp, #0x44]
00532c5e: vldr         s0, [r3, #4]
00532c62: vldr         s1, [r3, #8]
00532c66: vmla.f32     s4, s0, s8
00532c6a: vmla.f32     s4, s1, s6
00532c6e: vmul.f32     s0, s4, s2
00532c72: vadd.f32     s2, s5, s0
00532c76: vcmpe.f32    s2, s17
00532c7a: vstr         s2, [r7]
00532c7e: vmrs         apsr_nzcv, fpscr
00532c82: ble          #0x532c8a
00532c84: vcvt.f64.f32 d0, s2
00532c88: b            #0x532c8e
00532c8a: vmov.f64     d0, d9
00532c8e: vcmpe.f64    d0, d10
00532c92: vmrs         apsr_nzcv, fpscr
00532c96: bhs          #0x532cae
00532c98: vcmpe.f32    s2, s17
00532c9c: vmrs         apsr_nzcv, fpscr
00532ca0: ble          #0x532ca8
00532ca2: vcvt.f64.f32 d0, s2
00532ca6: b            #0x532cb2
00532ca8: vmov.f64     d0, d9
00532cac: b            #0x532cb2
00532cae: vmov.f64     d0, d10
00532cb2: ldr          r5, [sp, #0x4c]
00532cb4: ldr          r6, [sp, #0x54]
00532cb6: b            #0x532d54
00532cb8: add.w        r1, sb, #1
00532cbc: add.w        r2, sb, sb, lsl #3
00532cc0: add.w        r3, r1, r1, lsl #3
00532cc4: add.w        r2, sb, r2, lsl #1
00532cc8: ldr.w        sb, [pc, #0x100]
00532ccc: add.w        r3, r1, r3, lsl #1
00532cd0: adds         r0, r3, r4
00532cd2: adds         r1, r2, r4
00532cd4: add.w        r3, sb, r0, lsl #2
00532cd8: add.w        r2, sb, r1, lsl #2
00532cdc: vldr         s0, [r3, #4]
00532ce0: vldr         s2, [r2, #4]
00532ce4: add.w        r3, sb, r1, lsl #2
00532ce8: add.w        r2, sb, r0, lsl #2
00532cec: vldr         s3, [r3]
00532cf0: vldr         s1, [r2]
00532cf4: vmul.f32     s5, s0, s16
00532cf8: vmul.f32     s4, s2, s16
00532cfc: vsub.f32     s0, s17, s16
00532d00: vsub.f32     s2, s17, s22
00532d04: vmla.f32     s5, s1, s0
00532d08: vmla.f32     s4, s3, s0
00532d0c: vmul.f32     s1, s5, s22
00532d10: vmul.f32     s0, s4, s2
00532d14: vadd.f32     s0, s0, s1
00532d18: vcmpe.f32    s0, s17
00532d1c: vstr         s0, [r7]
00532d20: vmrs         apsr_nzcv, fpscr
00532d24: ble          #0x532d2c
00532d26: vcvt.f64.f32 d1, s0
00532d2a: b            #0x532d30
00532d2c: vmov.f64     d1, d9
00532d30: vcmpe.f64    d1, d10
00532d34: vmrs         apsr_nzcv, fpscr
00532d38: bhs          #0x532d50
00532d3a: vcmpe.f32    s0, s17
00532d3e: vmrs         apsr_nzcv, fpscr
00532d42: ble          #0x532d4a
00532d44: vcvt.f64.f32 d0, s0
00532d48: b            #0x532d54
00532d4a: vmov.f64     d0, d9
00532d4e: b            #0x532d54
00532d50: vmov.f64     d0, d10
00532d54: ldr          r3, [sp, #0x24]
00532d56: ldr          r2, [sp, #0x2c]
00532d58: vcvt.f32.f64 s0, d0
00532d5c: add.w        r8, r8, #1
00532d60: add          r3, r2
00532d62: vstr         s0, [r7]
00532d66: adds         r7, r7, #4
00532d68: cmp          r8, r5
00532d6a: str          r3, [sp, #0x24]
00532d6c: blt.w        #0x532ad8
00532d70: ldrd         r3, r1, [sp, #0x1c]
00532d74: ldr          r2, [sp, #0x30]
00532d76: ldr          r4, [sp, #0x5c]
00532d78: ldr          r0, [sp, #0x18]
00532d7a: ldr          r7, [sp, #0x64]
00532d7c: ldr.w        lr, [sp, #0x6c]
00532d80: add.w        sl, sl, #1
00532d84: add          r1, r2
00532d86: add.w        r3, r3, r5, lsl #2
00532d8a: strd         r3, r1, [sp, #0x1c]
00532d8e: cmp          sl, r0
00532d90: blt.w        #0x532ab2
00532d94: ldr          r3, [sp, #0x28]
00532d96: mov.w        r2, #0x3e8
00532d9a: ldr          r1, [pc, #0x2c]
00532d9c: mul          r3, r3, r2
00532da0: ldr          r0, [pc, #0x20]
00532da2: str          r3, [sp, #0xc4]
00532da4: mul          r3, r4, r2
00532da8: ldr          r4, [sp, #0x2c]
00532daa: str          r3, [sp, #0xc0]
00532dac: ldr          r3, [sp, #0x30]
00532dae: mul          r3, r3, r2
00532db2: mul          r2, r4, r2
00532db6: add          sp, #0x74
00532db8: vpop         {d8, d9, d10, d11, d12}
00532dbc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00532dc0: b.w          #0x426700
