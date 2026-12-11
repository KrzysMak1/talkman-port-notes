004b5bc4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b5bc8: add.w        fp, sp, #0x1c
004b5bcc: sub          sp, #0x84
004b5bce: mov          r5, r0
004b5bd0: ldr          r4, [r5]
004b5bd2: strd         r3, r2, [sp, #0x58]
004b5bd6: movs         r2, #0x1f
004b5bd8: ldr          r4, [r4, #0x10]
004b5bda: strd         r1, r2, [sp, #0x50]
004b5bde: mov          r2, r1
004b5be0: mov          r0, r4
004b5be2: ldr          r4, [r4]
004b5be4: add          r1, sp, #0x54
004b5be6: ldr          r4, [r4, #0x10]
004b5be8: blx          r4
004b5bea: ldr          r4, [r5]
004b5bec: movs         r3, #0
004b5bee: str          r3, [sp, #0x54]
004b5bf0: ldr          r4, [r4, #0x10]
004b5bf2: ldr.w        r8, [sp, #0xc0]
004b5bf6: add          r1, sp, #0x54
004b5bf8: mov          r0, r4
004b5bfa: ldr          r4, [r4]
004b5bfc: mov          r2, r8
004b5bfe: ldr          r4, [r4, #0x10]
004b5c00: blx          r4
004b5c02: ldr          r3, [r5]
004b5c04: movs         r2, #1
004b5c06: str          r2, [sp, #0x54]
004b5c08: ldr          r3, [r3, #0x10]
004b5c0a: ldr          r2, [sp, #0xd8]
004b5c0c: add          r1, sp, #0x54
004b5c0e: mov          r0, r3
004b5c10: ldr          r3, [r3]
004b5c12: ldr          r3, [r3, #0x10]
004b5c14: blx          r3
004b5c16: ldr          r3, [r5]
004b5c18: movs         r2, #0x1c
004b5c1a: str          r2, [sp, #0x54]
004b5c1c: ldr          r3, [r3, #0x10]
004b5c1e: ldr          r2, [sp, #0xf0]
004b5c20: add          r1, sp, #0x54
004b5c22: mov          r0, r3
004b5c24: ldr          r3, [r3]
004b5c26: ldr          r3, [r3, #0x10]
004b5c28: blx          r3
004b5c2a: ldr          r7, [sp, #0xbc]
004b5c2c: ldrb         r3, [r7]
004b5c2e: cbz          r3, #0x4b5c56
004b5c30: vldr         s1, [r7, #0xc]
004b5c34: vldr         s0, [pc, #0x35c]
004b5c38: ldr          r3, [r5]
004b5c3a: movs         r2, #0xd
004b5c3c: str          r2, [sp, #0x54]
004b5c3e: ldr          r3, [r3, #0x10]
004b5c40: vmul.f32     s0, s1, s0
004b5c44: mov          r0, r3
004b5c46: ldr          r3, [r3]
004b5c48: add          r1, sp, #0x54
004b5c4a: vcvt.s32.f32 s0, s0
004b5c4e: ldr          r3, [r3, #0x10]
004b5c50: vmov         r2, s0
004b5c54: blx          r3
004b5c56: ldrb         r3, [r7, #0x10]
004b5c58: cbz          r3, #0x4b5c96
004b5c5a: ldr          r3, [r5]
004b5c5c: vldr         s0, [r7, #0x14]
004b5c60: movs         r2, #0xe
004b5c62: ldr          r3, [r3, #0x10]
004b5c64: str          r2, [sp, #0x54]
004b5c66: vcvt.s32.f32 s0, s0
004b5c6a: mov          r0, r3
004b5c6c: ldr          r3, [r3]
004b5c6e: vmov         r2, s0
004b5c72: add          r1, sp, #0x54
004b5c74: ldr          r3, [r3, #0x10]
004b5c76: blx          r3
004b5c78: ldr          r3, [r5]
004b5c7a: vldr         s0, [r7, #0x18]
004b5c7e: movs         r2, #0xf
004b5c80: ldr          r3, [r3, #0x10]
004b5c82: str          r2, [sp, #0x54]
004b5c84: vcvt.s32.f32 s0, s0
004b5c88: mov          r0, r3
004b5c8a: ldr          r3, [r3]
004b5c8c: vmov         r2, s0
004b5c90: add          r1, sp, #0x54
004b5c92: ldr          r3, [r3, #0x10]
004b5c94: blx          r3
004b5c96: ldr          r3, [r5]
004b5c98: movs         r2, #0xb
004b5c9a: str          r2, [sp, #0x54]
004b5c9c: ldr          r3, [r3, #0x10]
004b5c9e: ldrb.w       sl, [sp, #0xe8]
004b5ca2: add          r1, sp, #0x54
004b5ca4: mov          r0, r3
004b5ca6: ldr          r3, [r3]
004b5ca8: mov          r2, sl
004b5caa: ldr          r3, [r3, #0x10]
004b5cac: blx          r3
004b5cae: ldr          r3, [r5]
004b5cb0: movs         r2, #0xc
004b5cb2: str          r2, [sp, #0x54]
004b5cb4: ldr          r3, [r3, #0x10]
004b5cb6: ldrsh.w      r2, [sp, #0xec]
004b5cba: add          r1, sp, #0x54
004b5cbc: mov          r0, r3
004b5cbe: ldr          r3, [r3]
004b5cc0: ldr          r3, [r3, #0x10]
004b5cc2: blx          r3
004b5cc4: ldr.w        lr, [sp, #0xd0]
004b5cc8: ldr          r6, [r5, #0x1c]
004b5cca: movs         r3, #0
004b5ccc: movs         r2, #1
004b5cce: cmp.w        lr, #0
004b5cd2: beq          #0x4b5ce4
004b5cd4: strb         r2, [r6, #4]
004b5cd6: ldm.w        lr, {r0, r1, r2, r3}
004b5cda: add.w        r4, r6, #8
004b5cde: stm          r4!, {r0, r1, r2, r3}
004b5ce0: ldr          r3, [sp, #0xd4]
004b5ce2: b            #0x4b5ce6
004b5ce4: strb         r3, [r6, #4]
004b5ce6: str          r3, [r6, #0x18]
004b5ce8: ldr          r3, [r5]
004b5cea: movs         r2, #0x1d
004b5cec: str          r2, [sp, #0x54]
004b5cee: ldr          r4, [r3, #0x10]
004b5cf0: ldr          r3, [r5, #0x1c]
004b5cf2: add          r1, sp, #0x54
004b5cf4: mov          r0, r4
004b5cf6: ldrb         r2, [r3, #0x1c]
004b5cf8: ldr          r3, [r4]
004b5cfa: ldr          r3, [r3, #0x10]
004b5cfc: blx          r3
004b5cfe: ldr          r3, [r5]
004b5d00: movs         r2, #0x1e
004b5d02: str          r2, [sp, #0x54]
004b5d04: ldr          r4, [r3, #0x10]
004b5d06: ldr          r3, [r5, #0x1c]
004b5d08: add          r1, sp, #0x54
004b5d0a: mov          r0, r4
004b5d0c: ldrb         r2, [r3, #4]
004b5d0e: ldr          r3, [r4]
004b5d10: ldr          r3, [r3, #0x10]
004b5d12: blx          r3
004b5d14: ldr          r3, [r5]
004b5d16: movs         r2, #2
004b5d18: str          r2, [sp, #0x54]
004b5d1a: ldr          r3, [r3, #0x10]
004b5d1c: ldr          r2, [r5, #0x30]
004b5d1e: add          r1, sp, #0x54
004b5d20: mov          r0, r3
004b5d22: ldr          r3, [r3]
004b5d24: ldr          r3, [r3, #0x10]
004b5d26: blx          r3
004b5d28: ldr          r3, [r5]
004b5d2a: movs         r2, #3
004b5d2c: str          r2, [sp, #0x54]
004b5d2e: ldr          r3, [r3, #0x10]
004b5d30: ldr.w        sb, [sp, #0xb4]
004b5d34: add          r1, sp, #0x54
004b5d36: mov          r0, r3
004b5d38: ldr          r3, [r3]
004b5d3a: mov          r2, sb
004b5d3c: ldr          r3, [r3, #0x10]
004b5d3e: blx          r3
004b5d40: ldr          r3, [r5]
004b5d42: movs         r2, #0x1b
004b5d44: str          r2, [sp, #0x54]
004b5d46: ldr          r3, [r3, #0x10]
004b5d48: ldrb.w       r6, [sp, #0xb8]
004b5d4c: add          r1, sp, #0x54
004b5d4e: mov          r0, r3
004b5d50: ldr          r3, [r3]
004b5d52: mov          r2, r6
004b5d54: ldr          r3, [r3, #0x10]
004b5d56: blx          r3
004b5d58: ldr          r0, [r5, #0x10]
004b5d5a: mov          r1, r7
004b5d5c: bl           #0x4e6348
004b5d60: ldr          r3, [r5, #0x10]
004b5d62: movs         r2, #8
004b5d64: str          r2, [sp, #0x54]
004b5d66: ldr          r3, [r3, #0x18]
004b5d68: ldr          r2, [sp, #0xe4]
004b5d6a: add          r1, sp, #0x54
004b5d6c: str          r3, [sp, #0x60]
004b5d6e: ldr          r3, [r5]
004b5d70: ldr          r3, [r3, #0x10]
004b5d72: mov          r0, r3
004b5d74: ldr          r3, [r3]
004b5d76: ldr          r3, [r3, #0x10]
004b5d78: blx          r3
004b5d7a: ldr          r4, [sp, #0xd8]
004b5d7c: ldr          r0, [r5, #0x20]
004b5d7e: ldr          r1, [sp, #0xe4]
004b5d80: mov          r2, r4
004b5d82: bl           #0x4e4ea8
004b5d86: ldr          r3, [sp, #0xf8]
004b5d88: str          r3, [sp, #8]
004b5d8a: ldrb.w       r3, [sp, #0xf4]
004b5d8e: str          r3, [sp, #4]
004b5d90: ldr          r3, [r5, #0x20]
004b5d92: ldr          r0, [r5, #0x18]
004b5d94: str          r3, [sp]
004b5d96: add          r1, sp, #0x68
004b5d98: mov          r3, r4
004b5d9a: mov          r2, r8
004b5d9c: bl           #0x4e60e0
004b5da0: ldr          r3, [r5, #0x1c]
004b5da2: ldr          r0, [r5, #8]
004b5da4: mov          r2, r6
004b5da6: str          r3, [sp, #0x18]
004b5da8: ldr          r3, [sp, #0xb0]
004b5daa: mov          r1, sb
004b5dac: str          r7, [sp, #0x1c]
004b5dae: str          r3, [sp, #0x14]
004b5db0: ldr          r3, [sp, #0x50]
004b5db2: str          r3, [sp, #0x10]
004b5db4: add          r3, sp, #0x68
004b5db6: str          r3, [sp, #0xc]
004b5db8: ldr          r3, [sp, #0x58]
004b5dba: str          r3, [sp, #8]
004b5dbc: ldrb.w       r3, [sp, #0xac]
004b5dc0: str          r3, [sp, #4]
004b5dc2: ldr          r3, [sp, #0xa8]
004b5dc4: str          r3, [sp]
004b5dc6: ldr          r3, [sp, #0x5c]
004b5dc8: bl           #0x4e3fd4
004b5dcc: add.w        r0, r5, #0x24
004b5dd0: ldm          r0!, {r1, r2, r3}
004b5dd2: add          r4, sp, #0x68
004b5dd4: ldr          r7, [r5, #0x30]
004b5dd6: stm          r4!, {r1, r2, r3}
004b5dd8: ldr          r2, [r5, #0x10]
004b5dda: ldrh.w       r3, [sp, #0x68]
004b5dde: ldrsh.w      r0, [r2, #0x18]
004b5de2: ldr          r2, [r2, #8]
004b5de4: add          r3, r2
004b5de6: sxth         r1, r3
004b5de8: ldrsh.w      r3, [sp, #0x6e]
004b5dec: subs         r3, r3, r2
004b5dee: sxth         r2, r3
004b5df0: subs         r3, r1, r0
004b5df2: strh.w       r3, [sp, #0x68]
004b5df6: subs         r3, r2, r0
004b5df8: strh.w       r3, [sp, #0x6e]
004b5dfc: ldrsh.w      r3, [sp, #0x6a]
004b5e00: subs         r3, r3, r0
004b5e02: strh.w       r3, [sp, #0x6a]
004b5e06: ldrsh.w      r3, [sp, #0x6c]
004b5e0a: subs         r3, r3, r0
004b5e0c: strh.w       r3, [sp, #0x6c]
004b5e10: cmp.w        r8, #2
004b5e14: bne          #0x4b5e22
004b5e16: ldr          r2, [sp, #0xcc]
004b5e18: ldr          r1, [sp, #0xc8]
004b5e1a: mov          r0, r5
004b5e1c: bl           #0x4b5f98
004b5e20: b            #0x4b5f0c
004b5e22: ldr          r6, [sp, #0xc4]
004b5e24: cmp          r6, #3
004b5e26: beq          #0x4b5f02
004b5e28: cmp          r6, #4
004b5e2a: beq          #0x4b5f02
004b5e2c: ldrb.w       r3, [sp, #0xf4]
004b5e30: add.w        r0, r5, #0x24
004b5e34: str.w        sl, [sp, #0x40]
004b5e38: str          r3, [sp, #0x48]
004b5e3a: ldrsh.w      r3, [sp, #0xec]
004b5e3e: str.w        sb, [sp, #0x2c]
004b5e42: add          r4, sp, #0xc
004b5e44: str          r3, [sp, #0x44]
004b5e46: ldr          r3, [sp, #0x60]
004b5e48: str          r3, [sp, #0x3c]
004b5e4a: ldr          r3, [sp, #0x50]
004b5e4c: str          r3, [sp, #0x38]
004b5e4e: ldrb.w       r3, [sp, #0xb8]
004b5e52: str          r3, [sp, #0x34]
004b5e54: ldrb.w       r3, [sp, #0xe0]
004b5e58: str          r3, [sp, #0x30]
004b5e5a: ldr          r3, [r5, #0x20]
004b5e5c: str          r3, [sp, #0x28]
004b5e5e: ldr          r3, [sp, #0xd8]
004b5e60: str          r3, [sp, #0x24]
004b5e62: ldr          r3, [sp, #0x68]
004b5e64: str          r3, [sp, #0x18]
004b5e66: ldr          r3, [sp, #0x6c]
004b5e68: str          r3, [sp, #0x1c]
004b5e6a: ldr          r3, [sp, #0x70]
004b5e6c: str          r3, [sp, #0x20]
004b5e6e: ldm          r0!, {r1, r2, r3}
004b5e70: stm          r4!, {r1, r2, r3}
004b5e72: add.w        r3, r5, #0x30
004b5e76: ldrd         r1, r2, [r5, #8]
004b5e7a: ldr          r0, [r5, #4]
004b5e7c: str          r3, [sp]
004b5e7e: ldr          r3, [r5, #0x1c]
004b5e80: str          r6, [sp, #8]
004b5e82: str.w        r8, [sp, #4]
004b5e86: bl           #0x4e52b8
004b5e8a: ldr          r3, [r5, #8]
004b5e8c: ldr          r1, [r5, #0x1c]
004b5e8e: movs         r4, #0
004b5e90: ldr          r2, [r3, #8]
004b5e92: strb.w       r4, [r2, #0x2d]
004b5e96: ldrb         r3, [r1, #0x1c]
004b5e98: ldr          r0, [r2, #0x18]
004b5e9a: cbz          r3, #0x4b5eae
004b5e9c: ldr          r3, [r1, #0x30]
004b5e9e: cmp          r3, #1
004b5ea0: bne          #0x4b5ea8
004b5ea2: movs         r3, #2
004b5ea4: str          r3, [r2, #0x18]
004b5ea6: b            #0x4b5ec8
004b5ea8: movs         r1, #1
004b5eaa: str          r1, [r2, #0x18]
004b5eac: b            #0x4b5eca
004b5eae: cmp.w        r8, #1
004b5eb2: bne          #0x4b5eba
004b5eb4: movs         r3, #3
004b5eb6: str          r3, [r2, #0x18]
004b5eb8: b            #0x4b5ec8
004b5eba: cmp.w        r8, #0
004b5ebe: bne          #0x4b5ec6
004b5ec0: movs         r3, #3
004b5ec2: str          r3, [r2, #0x18]
004b5ec4: b            #0x4b5ec8
004b5ec6: str          r4, [r2, #0x18]
004b5ec8: movs         r1, #1
004b5eca: ldr          r3, [r2, #0x18]
004b5ecc: cmp          r3, r0
004b5ece: beq          #0x4b5ed4
004b5ed0: strb.w       r1, [r2, #0x2d]
004b5ed4: ldr          r1, [r5, #0x34]
004b5ed6: cmp          r1, sb
004b5ed8: bne          #0x4b5ef8
004b5eda: ldr          r3, [r5, #0x30]
004b5edc: cbz          r3, #0x4b5ee6
004b5ede: cmp          r3, #0x14
004b5ee0: beq          #0x4b5ee6
004b5ee2: cmp          r3, #0x1e
004b5ee4: bne          #0x4b5ef8
004b5ee6: cbz          r7, #0x4b5ef0
004b5ee8: cmp          r7, #0x14
004b5eea: beq          #0x4b5ef0
004b5eec: cmp          r7, #0x1e
004b5eee: bne          #0x4b5ef8
004b5ef0: ldr          r3, [r5, #0x10]
004b5ef2: ldr          r3, [r3, #0x10]
004b5ef4: str          r3, [r5, #0x34]
004b5ef6: b            #0x4b5f0c
004b5ef8: ldr          r0, [r5, #0x10]
004b5efa: movs         r2, #0
004b5efc: bl           #0x4e6450
004b5f00: b            #0x4b5f0c
004b5f02: ldrb.w       r1, [sp, #0xdc]
004b5f06: mov          r0, r5
004b5f08: bl           #0x4b6084
004b5f0c: ldr          r3, [r5, #0x10]
004b5f0e: movs         r2, #4
004b5f10: str          r2, [sp, #0x60]
004b5f12: ldr          r3, [r3, #0x18]
004b5f14: ldr          r2, [r5, #0x30]
004b5f16: add          r1, sp, #0x60
004b5f18: str          r3, [r5, #0x3c]
004b5f1a: ldr          r3, [r5]
004b5f1c: ldr          r3, [r3, #0x10]
004b5f1e: mov          r0, r3
004b5f20: ldr          r3, [r3]
004b5f22: ldr          r3, [r3, #0x10]
004b5f24: blx          r3
004b5f26: ldr          r3, [r5]
004b5f28: movs         r2, #5
004b5f2a: str          r2, [sp, #0x60]
004b5f2c: ldr          r3, [r3, #0x10]
004b5f2e: ldr          r2, [r5, #0x34]
004b5f30: add          r1, sp, #0x60
004b5f32: mov          r0, r3
004b5f34: ldr          r3, [r3]
004b5f36: ldr          r3, [r3, #0x10]
004b5f38: blx          r3
004b5f3a: ldr          r3, [r5]
004b5f3c: movs         r2, #6
004b5f3e: str          r2, [sp, #0x60]
004b5f40: ldr          r4, [r3, #0x10]
004b5f42: ldr          r3, [r5, #0x34]
004b5f44: add          r1, sp, #0x60
004b5f46: mov          r0, r4
004b5f48: sub.w        r2, r3, sb
004b5f4c: ldr          r3, [r4]
004b5f4e: ldr          r3, [r3, #0x10]
004b5f50: blx          r3
004b5f52: ldr          r3, [r5]
004b5f54: movs         r2, #7
004b5f56: str          r2, [sp, #0x60]
004b5f58: ldr          r3, [r3, #0x10]
004b5f5a: ldr          r2, [r5, #0x38]
004b5f5c: add          r1, sp, #0x60
004b5f5e: mov          r0, r3
004b5f60: ldr          r3, [r3]
004b5f62: ldr          r3, [r3, #0x10]
004b5f64: blx          r3
004b5f66: ldr          r3, [r5]
004b5f68: movs         r2, #0x10
004b5f6a: str          r2, [sp, #0x60]
004b5f6c: ldr          r3, [r3, #0x10]
004b5f6e: ldr          r2, [r5, #0x3c]
004b5f70: add          r1, sp, #0x60
004b5f72: mov          r0, r3
004b5f74: ldr          r3, [r3]
004b5f76: ldr          r3, [r3, #0x10]
004b5f78: blx          r3
004b5f7a: ldr          r0, [r5, #8]
004b5f7c: bl           #0x4e4ab4
004b5f80: ldr          r0, [r5, #8]
004b5f82: bl           #0x4e4b48
004b5f86: ldr          r0, [r5, #8]
004b5f88: add          sp, #0x84
004b5f8a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b5f8e: b.w          #0x4e4c00
