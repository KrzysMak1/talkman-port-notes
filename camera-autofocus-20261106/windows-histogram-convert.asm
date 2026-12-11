00493a2c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00493a30: add.w        fp, sp, #0x1c
00493a34: sub          sp, #0x5c
00493a36: ldr          r2, [r0, #8]
00493a38: ldrd         r3, sl, [r1, #0x98]
00493a3c: ldr.w        r4, [r1, #0xa0]
00493a40: str          r2, [sp, #0x30]
00493a42: ldr          r2, [r0, #0xc]
00493a44: str          r3, [sp, #0x18]
00493a46: movs         r3, #0
00493a48: strd         r1, r2, [sp, #0x28]
00493a4c: ldr          r2, [r0, #0x10]
00493a4e: ldrd         r5, sb, [r1, #0xa8]
00493a52: ldr.w        r6, [r1, #0xb0]
00493a56: strd         r3, r3, [sp, #0x10]
00493a5a: strd         r3, r0, [sp, #0x20]
00493a5e: mov          r8, r3
00493a60: strd         r3, r3, [sp, #0x44]
00493a64: strd         r3, r3, [sp, #0x3c]
00493a68: ldr.w        r3, [r1, #0xa4]
00493a6c: movw         r0, #0xf420
00493a70: movt         r0, #0x57
00493a74: str          r2, [sp, #0x38]
00493a76: movs         r7, #0
00493a78: mov          r2, r4
00493a7a: mov          r1, sl
00493a7c: mov          r8, r7
00493a7e: str          r3, [sp, #0x1c]
00493a80: str          r6, [sp, #8]
00493a82: str.w        sb, [sp, #4]
00493a86: str          r5, [sp]
00493a88: bl           #0x442b80
00493a8c: movw         r0, #0xf4c8
00493a90: movt         r0, #0x57
00493a94: ldr          r3, [sp, #0x38]
00493a96: ldrd         r2, r1, [sp, #0x2c]
00493a9a: bl           #0x442b80
00493a9e: ldr          r3, [sp, #0x28]
00493aa0: ldr.w        lr, [r3, #0x94]
00493aa4: str.w        lr, [sp, #0x34]
00493aa8: cmp.w        lr, #0
00493aac: bne          #0x493ae2
00493aae: ldr          r3, [sp, #0x18]
00493ab0: cmp          r3, #0
00493ab2: ble          #0x493b38
00493ab4: movs         r5, #0
00493ab6: sub.w        r1, sb, r4
00493aba: sub.w        r0, sl, r4
00493abe: mov          sl, r5
00493ac0: mov          r2, r3
00493ac2: mov          sb, r7
00493ac4: ldr          r3, [r0, r4]
00493ac6: add          sl, r3
00493ac8: ldr          r3, [r4]
00493aca: add          sb, r3
00493acc: ldr          r3, [r1, r4]
00493ace: add.w        r4, r4, r6, lsl #2
00493ad2: add          r5, r3
00493ad4: subs         r2, r2, #1
00493ad6: bne          #0x493ac4
00493ad8: ldr          r4, [sp, #0x18]
00493ada: strd         r5, sl, [sp, #0x10]
00493ade: mov          r2, r5
00493ae0: b            #0x493b3e
00493ae2: cmp.w        lr, #1
00493ae6: bne.w        #0x493e56
00493aea: ldr          r4, [sp, #0x18]
00493aec: cmp          r4, #0
00493aee: ble          #0x493b3a
00493af0: ldr          r3, [sp, #0x1c]
00493af2: sub.w        lr, sb, r5
00493af6: sub.w        sl, sl, r5
00493afa: sub.w        sb, r3, r5
00493afe: ldr.w        r3, [r5, sl]
00493b02: ldr          r2, [sp, #0x14]
00493b04: ldr          r0, [r5]
00493b06: ldr.w        r1, [sb, r5]
00493b0a: add          r2, r3
00493b0c: ldr          r3, [sp, #0x20]
00493b0e: str          r2, [sp, #0x14]
00493b10: adds         r2, r1, r0
00493b12: add          r3, r2
00493b14: ldr          r2, [sp, #0x10]
00493b16: str          r3, [sp, #0x20]
00493b18: ldr.w        r3, [lr, r5]
00493b1c: add          r7, r1
00493b1e: add          r8, r0
00493b20: add          r2, r3
00493b22: str          r2, [sp, #0x10]
00493b24: add.w        r5, r5, r6, lsl #2
00493b28: subs         r4, r4, #1
00493b2a: bne          #0x493afe
00493b2c: ldr.w        lr, [sp, #0x34]
00493b30: ldr.w        sb, [sp, #0x20]
00493b34: ldr          r4, [sp, #0x18]
00493b36: b            #0x493b3e
00493b38: ldr          r4, [sp, #0x18]
00493b3a: movs         r2, #0
00493b3c: mov          sb, r2
00493b3e: ldr          r6, [sp, #0x28]
00493b40: cmp.w        lr, #0
00493b44: ldrd         r3, r5, [r6, #0x9c]
00493b48: ldr.w        sl, [r6, #0xa4]
00493b4c: str          r3, [sp, #0x34]
00493b4e: ldr.w        r3, [r6, #0xa8]
00493b52: strd         r5, r3, [sp, #0x54]
00493b56: ldr.w        r3, [r6, #0xac]
00493b5a: strd         r3, sl, [sp, #0x4c]
00493b5e: ldr.w        r3, [r6, #0xb0]
00493b62: str          r3, [sp, #0x1c]
00493b64: beq          #0x493bb4
00493b66: ldr          r3, [sp, #0x14]
00493b68: cmp          r3, r2
00493b6a: bhs          #0x493b7c
00493b6c: subs         r1, r2, r3
00493b6e: mov          r0, r4
00493b70: cbnz         r0, #0x493b74
00493b72: .byte        0xf9, 0xde
00493b74: bl           #0x401484
00493b78: str          r0, [sp, #0x3c]
00493b7a: b            #0x493b8c
00493b7c: bls          #0x493b8c
00493b7e: subs         r1, r3, r2
00493b80: mov          r0, r4
00493b82: cbnz         r0, #0x493b86
00493b84: .byte        0xf9, 0xde
00493b86: bl           #0x401484
00493b8a: str          r0, [sp, #0x48]
00493b8c: cmp          r7, r8
00493b8e: bhs          #0x493ba2
00493b90: sub.w        r1, r8, r7
00493b94: mov          r0, r4
00493b96: cbnz         r0, #0x493b9a
00493b98: .byte        0xf9, 0xde
00493b9a: bl           #0x401484
00493b9e: str          r0, [sp, #0x44]
00493ba0: b            #0x493bb4
00493ba2: bls          #0x493bb4
00493ba4: sub.w        r1, r7, r8
00493ba8: mov          r0, r4
00493baa: cbnz         r0, #0x493bae
00493bac: .byte        0xf9, 0xde
00493bae: bl           #0x401484
00493bb2: str          r0, [sp, #0x40]
00493bb4: ldr          r3, [sp, #0x14]
00493bb6: cmp          r3, #0
00493bb8: beq.w        #0x493e42
00493bbc: ldr.w        r8, [sp, #0x10]
00493bc0: cmp.w        sb, #0
00493bc4: beq.w        #0x493e34
00493bc8: cmp.w        r8, #0
00493bcc: beq.w        #0x493e34
00493bd0: ldr.w        lr, [sp, #0x18]
00493bd4: movs         r1, #0
00493bd6: mvns         r4, r1
00493bd8: movs         r7, #0
00493bda: vmov         s0, lr
00493bde: movs         r0, #0
00493be0: strd         r1, r1, [sp, #0x10]
00493be4: mov          sb, r1
00493be6: vcvt.f32.s32 s1, s0
00493bea: vldr         s0, [pc, #0x274]
00493bee: str          r1, [sp, #0x20]
00493bf0: mov          r8, r1
00493bf2: mov          r6, r4
00493bf4: vdiv.f32     s1, s0, s1
00493bf8: mov.w        r2, #0x100
00493bfc: cmp.w        lr, #0
00493c00: ble          #0x493cbc
00493c02: ldrd         r5, r8, [sp, #0x48]
00493c06: ldr.w        sl, [sp, #0x3c]
00493c0a: ldr.w        lr, [sp, #0x34]
00493c0e: ldr.w        sb, [sp, #0x18]
00493c12: mov          r4, r1
00493c14: vmov         s0, r7
00493c18: vcvt.f32.s32 s0, s0
00493c1c: vmul.f32     s0, s0, s1
00493c20: vcvt.u32.f32 s0, s0
00493c24: vmov         r3, s0
00493c28: cmp          r3, #0
00493c2a: it           lt
00493c2c: movlt        r3, #0
00493c2e: blt          #0x493c36
00493c30: cmp          r3, r2
00493c32: it           ge
00493c34: movge        r3, #0xff
00493c36: cmp          r6, r3
00493c38: beq          #0x493c48
00493c3a: ldr          r2, [sp, #0x30]
00493c3c: mov          r6, r3
00493c3e: str.w        r0, [r2, r3, lsl #2]
00493c42: ldr          r2, [sp, #0x38]
00493c44: str.w        r0, [r2, r3, lsl #2]
00493c48: ldr.w        r2, [lr]
00493c4c: ldr.w        r0, [r8]
00493c50: cmp          r2, r5
00493c52: it           hi
00493c54: subhi        r2, r2, r5
00493c56: bhi          #0x493c5e
00493c58: cmp          r5, #0
00493c5a: it           gt
00493c5c: movgt        r2, #0
00493c5e: cmp          r0, sl
00493c60: bls          #0x493c68
00493c62: sub.w        r0, r0, sl
00493c66: b            #0x493c70
00493c68: cmp.w        sl, #0
00493c6c: it           gt
00493c6e: movgt        r0, #0
00493c70: add          r1, r2
00493c72: str          r1, [sp, #0x14]
00493c74: ldr          r1, [sp, #0x30]
00493c76: add          r4, r0
00493c78: adds         r7, r7, #1
00493c7a: ldr.w        r3, [r1, r6, lsl #2]
00493c7e: add          r2, r3
00493c80: ldr          r3, [sp, #0x38]
00493c82: str.w        r2, [r1, r6, lsl #2]
00493c86: mov.w        r2, #0x100
00493c8a: ldr.w        r1, [r3, r6, lsl #2]
00493c8e: add          r0, r1
00493c90: str.w        r0, [r3, r6, lsl #2]
00493c94: ldr          r3, [sp, #0x1c]
00493c96: ldr          r1, [sp, #0x14]
00493c98: cmp          r7, sb
00493c9a: add.w        lr, lr, r3, lsl #2
00493c9e: add.w        r8, r8, r3, lsl #2
00493ca2: mov.w        r0, #0
00493ca6: blt          #0x493c14
00493ca8: str          r4, [sp, #0x10]
00493caa: ldr.w        sb, [sp, #0x20]
00493cae: ldr.w        r8, [sp, #0x10]
00493cb2: ldrd         sl, r5, [sp, #0x50]
00493cb6: ldr.w        lr, [sp, #0x18]
00493cba: mvns         r4, r0
00493cbc: ldr          r3, [sp, #0x28]
00493cbe: ldr.w        r3, [r3, #0x94]
00493cc2: cbnz         r3, #0x493d1e
00493cc4: movs         r1, #0
00493cc6: cmp.w        lr, #0
00493cca: ble          #0x493daa
00493ccc: ldr          r0, [sp, #0x2c]
00493cce: ldr          r6, [sp, #0x1c]
00493cd0: movs         r7, #0
00493cd2: vmov         s0, r1
00493cd6: vcvt.f32.s32 s0, s0
00493cda: vmul.f32     s0, s0, s1
00493cde: vcvt.u32.f32 s0, s0
00493ce2: vmov         r3, s0
00493ce6: cmp          r3, #0
00493ce8: it           lt
00493cea: movlt        r3, #0
00493cec: blt          #0x493cf4
00493cee: cmp          r3, r2
00493cf0: it           ge
00493cf2: movge        r3, #0xff
00493cf4: cmp          r4, r3
00493cf6: beq          #0x493cfe
00493cf8: mov          r4, r3
00493cfa: str.w        r7, [r0, r3, lsl #2]
00493cfe: ldr.w        r2, [r0, r4, lsl #2]
00493d02: ldr          r3, [r5]
00493d04: adds         r1, r1, #1
00493d06: add          r3, r2
00493d08: str.w        r3, [r0, r4, lsl #2]
00493d0c: ldr          r3, [r5]
00493d0e: add.w        r5, r5, r6, lsl #2
00493d12: cmp          r1, lr
00493d14: add          sb, r3
00493d16: mov.w        r2, #0x100
00493d1a: blt          #0x493cd2
00493d1c: b            #0x493daa
00493d1e: movs         r1, #0
00493d20: cmp.w        lr, #0
00493d24: ble          #0x493daa
00493d26: ldr          r3, [sp, #0x58]
00493d28: ldr          r5, [sp, #0x2c]
00493d2a: ldr.w        r8, [sp, #0x44]
00493d2e: ldr          r6, [sp, #0x1c]
00493d30: sub.w        r0, r3, sl
00493d34: movs         r7, #0
00493d36: vmov         s0, r1
00493d3a: vcvt.f32.s32 s0, s0
00493d3e: vmul.f32     s0, s0, s1
00493d42: vcvt.u32.f32 s0, s0
00493d46: vmov         r3, s0
00493d4a: cmp          r3, #0
00493d4c: it           lt
00493d4e: movlt        r3, #0
00493d50: blt          #0x493d58
00493d52: cmp          r3, r2
00493d54: it           ge
00493d56: movge        r3, #0xff
00493d58: cmp          r4, r3
00493d5a: beq          #0x493d62
00493d5c: mov          r4, r3
00493d5e: str.w        r7, [r5, r3, lsl #2]
00493d62: ldr.w        r2, [r0, sl]
00493d66: ldr.w        r3, [sl]
00493d6a: add          r2, r3
00493d6c: ldr          r3, [sp, #0x40]
00493d6e: cmp          r2, r3
00493d70: bls          #0x493d7e
00493d72: subs         r2, r2, r3
00493d74: cmp          r2, r8
00493d76: bls          #0x493d84
00493d78: sub.w        r2, r2, r8
00493d7c: b            #0x493d8c
00493d7e: cmp          r3, #0
00493d80: ble          #0x493d74
00493d82: movs         r2, #0
00493d84: cmp.w        r8, #0
00493d88: it           gt
00493d8a: movgt        r2, #0
00493d8c: ldr.w        r3, [r5, r4, lsl #2]
00493d90: adds         r1, r1, #1
00493d92: add          sb, r2
00493d94: add          r3, r2
00493d96: str.w        r3, [r5, r4, lsl #2]
00493d9a: add.w        sl, sl, r6, lsl #2
00493d9e: cmp          r1, lr
00493da0: mov.w        r2, #0x100
00493da4: blt          #0x493d36
00493da6: ldr.w        r8, [sp, #0x10]
00493daa: ldr          r3, [sp, #0x14]
00493dac: ldr          r6, [sp, #0x24]
00493dae: cbz          r3, #0x493dd4
00493db0: cmp.w        sb, #0
00493db4: beq          #0x493dd4
00493db6: cmp.w        r8, #0
00493dba: beq          #0x493dd4
00493dbc: ldr          r1, [r6, #8]
00493dbe: mov          r2, r3
00493dc0: bl           #0x493e64
00493dc4: ldr          r1, [r6, #0xc]
00493dc6: mov          r2, sb
00493dc8: bl           #0x493e64
00493dcc: ldr          r1, [r6, #0x10]
00493dce: mov          r2, r8
00493dd0: bl           #0x493e64
00493dd4: ldr          r3, [r6, #8]
00493dd6: ldr.w        r2, [r6, #0xd0]
00493dda: movs         r5, #4
00493ddc: ldr          r3, [r3]
00493dde: str          r3, [r2]
00493de0: ldr          r3, [r6, #0xc]
00493de2: ldr.w        r2, [r6, #0xd4]
00493de6: ldr          r3, [r3]
00493de8: str          r3, [r2]
00493dea: ldr          r3, [r6, #0x10]
00493dec: ldr.w        r2, [r6, #0xd8]
00493df0: ldr          r3, [r3]
00493df2: str          r3, [r2]
00493df4: ldr.w        r3, [r6, #0xd0]
00493df8: ldr          r2, [r6, #8]
00493dfa: adds         r4, r3, r5
00493dfc: ldr          r1, [r4, #-0x4]
00493e00: ldr          r0, [r2, r5]
00493e02: adds         r3, r0, r1
00493e04: str          r3, [r4]
00493e06: ldr.w        r2, [r6, #0xd4]
00493e0a: ldr          r1, [r6, #0xc]
00493e0c: adds         r4, r2, r5
00493e0e: ldr          r3, [r4, #-0x4]
00493e12: ldr          r0, [r1, r5]
00493e14: adds         r2, r0, r3
00493e16: str          r2, [r4]
00493e18: ldr.w        r1, [r6, #0xd8]
00493e1c: ldr          r3, [r6, #0x10]
00493e1e: adds         r4, r1, r5
00493e20: ldr          r2, [r4, #-0x4]
00493e24: ldr          r0, [r3, r5]
00493e26: adds         r5, r5, #4
00493e28: adds         r1, r0, r2
00493e2a: str          r1, [r4]
00493e2c: cmp.w        r5, #0x400
00493e30: blt          #0x493df4
00493e32: ldr          r3, [sp, #0x14]
00493e34: cbz          r3, #0x493e42
00493e36: cmp.w        sb, #0
00493e3a: beq          #0x493e42
00493e3c: cmp.w        r8, #0
00493e40: bne          #0x493e4c
00493e42: movs         r3, #0
00493e44: mov          r0, r3
00493e46: add          sp, #0x5c
00493e48: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00493e4c: movs         r3, #1
00493e4e: mov          r0, r3
00493e50: add          sp, #0x5c
00493e52: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00493e56: movs         r0, #0
00493e58: add          sp, #0x5c
00493e5a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
