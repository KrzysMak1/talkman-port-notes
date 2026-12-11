100d1c88: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100d1c8c: add.w        fp, sp, #0x1c
100d1c90: bl           #0x10036108
100d1c94: sub          sp, #0x28
100d1c96: mov          r4, r0
100d1c98: ldr          r3, [r4, #0x64]
100d1c9a: movs         r7, #0
100d1c9c: mov          r5, r1
100d1c9e: cmp          r3, #0
100d1ca0: bne          #0x100d1d30
100d1ca2: movs         r3, #0
100d1ca4: strb.w       r3, [sp, #0x10]
100d1ca8: str.w        r3, [sp, #0x11]
100d1cac: str.w        r3, [sp, #0x15]
100d1cb0: str.w        r3, [sp, #0x19]
100d1cb4: str.w        r3, [sp, #0x1d]
100d1cb8: strh.w       r3, [sp, #0x21]
100d1cbc: strb.w       r3, [sp, #0x23]
100d1cc0: movw         r3, #0x60d4
100d1cc4: movt         r3, #0x1024
100d1cc8: movw         r2, #0x7694
100d1ccc: movt         r2, #0x102d
100d1cd0: movs         r1, #0x14
100d1cd2: ldr          r3, [r3]
100d1cd4: add          r0, sp, #0x10
100d1cd6: blx          r3
100d1cd8: ldr          r3, [r4, #4]
100d1cda: mvn          r5, #0x106
100d1cde: cbz          r3, #0x100d1d24
100d1ce0: mov          r0, r3
100d1ce2: ldr          r3, [r3]
100d1ce4: ldr          r3, [r3, #4]
100d1ce6: blx          r3
100d1ce8: cbz          r0, #0x100d1d24
100d1cea: ldr          r3, [r4, #4]
100d1cec: mov          r0, r3
100d1cee: ldr          r3, [r3]
100d1cf0: ldr          r3, [r3, #4]
100d1cf2: blx          r3
100d1cf4: ldr          r4, [r0, #4]
100d1cf6: cbz          r4, #0x100d1d24
100d1cf8: add          r3, sp, #0x10
100d1cfa: mov          r0, r4
100d1cfc: ldr          r4, [r4]
100d1cfe: str          r3, [sp, #8]
100d1d00: movw         r3, #0x970c
100d1d04: movt         r3, #0x102d
100d1d08: movw         r2, #0x9460
100d1d0c: movt         r2, #0x102d
100d1d10: movw         r1, #0x76e8
100d1d14: movt         r1, #0x102d
100d1d18: ldr          r4, [r4, #0xc]
100d1d1a: str          r3, [sp]
100d1d1c: movw         r3, #0x7ea
100d1d20: str          r5, [sp, #4]
100d1d22: blx          r4
100d1d24: mov          r0, r5
100d1d26: add          sp, #0x28
100d1d28: bl           #0x10036120
100d1d2c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100d1d30: add.w        sl, r3, #0x7a
100d1d34: ldrb.w       r4, [sl, #2]
100d1d38: ldrh.w       r8, [sl]
100d1d3c: cmp          r4, #0
100d1d3e: beq.w        #0x100d1f4e
100d1d42: strb         r4, [r5]
100d1d44: bne          #0x100d1d4a
100d1d46: movs         r6, #0
100d1d48: b            #0x100d1d86
100d1d4a: movs         r3, #0x1c
100d1d4c: mul          r3, r4, r3
100d1d50: mov.w        r6, #0
100d1d54: adds         r0, r3, #4
100d1d56: beq          #0x100d1d86
100d1d58: movw         r3, #0x60e0
100d1d5c: movt         r3, #0x1024
100d1d60: ldr          r3, [r3]
100d1d62: blx          r3
100d1d64: cbz          r0, #0x100d1d86
100d1d66: adds         r6, r0, #4
100d1d68: str          r4, [r0]
100d1d6a: cbz          r4, #0x100d1d86
100d1d6c: mov          r3, r6
100d1d6e: movs         r2, #0
100d1d70: cbz          r3, #0x100d1d80
100d1d72: strd         r2, r2, [r3]
100d1d76: strd         r2, r2, [r3, #8]
100d1d7a: strd         r2, r2, [r3, #0x10]
100d1d7e: str          r2, [r3, #0x18]
100d1d80: adds         r3, #0x1c
100d1d82: subs         r4, r4, #1
100d1d84: bne          #0x100d1d70
100d1d86: str          r6, [r5, #4]
100d1d88: ldrb.w       r3, [sl, #2]
100d1d8c: mov.w        sb, #0
100d1d90: cmp          r3, #0
100d1d92: beq.w        #0x100d1f4e
100d1d96: movs         r6, #0
100d1d98: add.w        r4, r8, sl
100d1d9c: ldr          r2, [r5, #4]
100d1d9e: ldrb         r3, [r4, #0xa]
100d1da0: strb         r3, [r6, r2]
100d1da2: ldr          r2, [r5, #4]
100d1da4: ldrb         r1, [r4, #0xb]
100d1da6: adds         r0, r6, r2
100d1da8: strb         r1, [r0, #1]
100d1daa: ldr          r3, [r5, #4]
100d1dac: ldrb         r2, [r4, #0xc]
100d1dae: adds         r1, r6, r3
100d1db0: strb         r2, [r1, #2]
100d1db2: ldr          r1, [r5, #4]
100d1db4: ldrb         r3, [r4, #0xe]
100d1db6: adds         r0, r6, r1
100d1db8: strb         r3, [r0, #3]
100d1dba: ldr          r2, [r5, #4]
100d1dbc: ldrb         r1, [r4, #0xf]
100d1dbe: adds         r3, r6, r2
100d1dc0: strb         r1, [r3, #4]
100d1dc2: ldr          r3, [r5, #4]
100d1dc4: ldrb         r2, [r4, #0x10]
100d1dc6: adds         r0, r6, r3
100d1dc8: strb         r2, [r0, #5]
100d1dca: ldr          r1, [r5, #4]
100d1dcc: ldrb         r3, [r4, #0x11]
100d1dce: adds         r2, r6, r1
100d1dd0: strb         r3, [r2, #6]
100d1dd2: ldr          r2, [r5, #4]
100d1dd4: ldrb         r1, [r4, #0x12]
100d1dd6: adds         r0, r6, r2
100d1dd8: strb         r1, [r0, #7]
100d1dda: ldr          r3, [r5, #4]
100d1ddc: ldrb         r2, [r4, #0x13]
100d1dde: adds         r1, r6, r3
100d1de0: strb         r2, [r1, #8]
100d1de2: ldr          r1, [r5, #4]
100d1de4: ldrb         r3, [r4, #0x14]
100d1de6: adds         r0, r6, r1
100d1de8: strb         r3, [r0, #9]
100d1dea: ldr          r2, [r5, #4]
100d1dec: ldrb         r1, [r4, #0x15]
100d1dee: adds         r3, r6, r2
100d1df0: strb         r1, [r3, #0xa]
100d1df2: ldr          r3, [r5, #4]
100d1df4: ldrb         r2, [r4, #0x16]
100d1df6: adds         r0, r6, r3
100d1df8: strb         r2, [r0, #0xb]
100d1dfa: ldrb         r1, [r4, #0x10]
100d1dfc: ldrb         r3, [r4, #0xf]
100d1dfe: mul          lr, r1, r3
100d1e02: cmp.w        lr, #0
100d1e06: ble          #0x100d1e4c
100d1e08: lsls.w       r8, lr, #1
100d1e0c: mov.w        r0, #0
100d1e10: beq          #0x100d1e20
100d1e12: movw         r3, #0x60e0
100d1e16: movt         r3, #0x1024
100d1e1a: mov          r0, r8
100d1e1c: ldr          r3, [r3]
100d1e1e: blx          r3
100d1e20: ldr          r3, [r5, #4]
100d1e22: add          r3, r6
100d1e24: str          r0, [r3, #0xc]
100d1e26: ldr          r3, [r5, #4]
100d1e28: add          r3, r6
100d1e2a: ldr          r0, [r3, #0xc]
100d1e2c: cbz          r0, #0x100d1e42
100d1e2e: ldrh         r3, [r4]
100d1e30: mov          r2, r8
100d1e32: adds         r1, r3, r4
100d1e34: movw         r3, #0x60bc
100d1e38: movt         r3, #0x1024
100d1e3c: ldr          r3, [r3]
100d1e3e: blx          r3
100d1e40: b            #0x100d1e4c
100d1e42: mov          r0, r5
100d1e44: bl           #0x100ce028
100d1e48: mvn          r7, #0x102
100d1e4c: ldrb         r2, [r4, #0x12]
100d1e4e: ldrb         r3, [r4, #0x11]
100d1e50: mul          r3, r2, r3
100d1e54: cmp          r3, #0
100d1e56: ble          #0x100d1e9c
100d1e58: lsls.w       r8, r3, #1
100d1e5c: mov.w        r0, #0
100d1e60: beq          #0x100d1e70
100d1e62: movw         r3, #0x60e0
100d1e66: movt         r3, #0x1024
100d1e6a: mov          r0, r8
100d1e6c: ldr          r3, [r3]
100d1e6e: blx          r3
100d1e70: ldr          r3, [r5, #4]
100d1e72: add          r3, r6
100d1e74: str          r0, [r3, #0x10]
100d1e76: ldr          r3, [r5, #4]
100d1e78: add          r3, r6
100d1e7a: ldr          r0, [r3, #0x10]
100d1e7c: cbz          r0, #0x100d1e92
100d1e7e: ldrh         r3, [r4, #2]
100d1e80: mov          r2, r8
100d1e82: adds         r1, r3, r4
100d1e84: movw         r3, #0x60bc
100d1e88: movt         r3, #0x1024
100d1e8c: ldr          r3, [r3]
100d1e8e: blx          r3
100d1e90: b            #0x100d1e9c
100d1e92: mov          r0, r5
100d1e94: bl           #0x100ce028
100d1e98: mvn          r7, #0x102
100d1e9c: ldrb         r2, [r4, #0x14]
100d1e9e: ldrb         r3, [r4, #0x13]
100d1ea0: mul          r3, r2, r3
100d1ea4: cmp          r3, #0
100d1ea6: ble          #0x100d1eec
100d1ea8: lsls.w       r8, r3, #1
100d1eac: mov.w        r0, #0
100d1eb0: beq          #0x100d1ec0
100d1eb2: movw         r3, #0x60e0
100d1eb6: movt         r3, #0x1024
100d1eba: mov          r0, r8
100d1ebc: ldr          r3, [r3]
100d1ebe: blx          r3
100d1ec0: ldr          r3, [r5, #4]
100d1ec2: add          r3, r6
100d1ec4: str          r0, [r3, #0x14]
100d1ec6: ldr          r3, [r5, #4]
100d1ec8: add          r3, r6
100d1eca: ldr          r0, [r3, #0x14]
100d1ecc: cbz          r0, #0x100d1ee2
100d1ece: ldrh         r3, [r4, #4]
100d1ed0: mov          r2, r8
100d1ed2: adds         r1, r3, r4
100d1ed4: movw         r3, #0x60bc
100d1ed8: movt         r3, #0x1024
100d1edc: ldr          r3, [r3]
100d1ede: blx          r3
100d1ee0: b            #0x100d1eec
100d1ee2: mov          r0, r5
100d1ee4: bl           #0x100ce028
100d1ee8: mvn          r7, #0x102
100d1eec: ldrb         r2, [r4, #0x16]
100d1eee: ldrb         r3, [r4, #0x15]
100d1ef0: mul          r3, r2, r3
100d1ef4: cmp          r3, #0
100d1ef6: ble          #0x100d1f3c
100d1ef8: lsls.w       r8, r3, #1
100d1efc: mov.w        r0, #0
100d1f00: beq          #0x100d1f10
100d1f02: movw         r3, #0x60e0
100d1f06: movt         r3, #0x1024
100d1f0a: mov          r0, r8
100d1f0c: ldr          r3, [r3]
100d1f0e: blx          r3
100d1f10: ldr          r3, [r5, #4]
100d1f12: add          r3, r6
100d1f14: str          r0, [r3, #0x18]
100d1f16: ldr          r3, [r5, #4]
100d1f18: add          r3, r6
100d1f1a: ldr          r0, [r3, #0x18]
100d1f1c: cbz          r0, #0x100d1f32
100d1f1e: ldrh         r3, [r4, #6]
100d1f20: mov          r2, r8
100d1f22: adds         r1, r3, r4
100d1f24: movw         r3, #0x60bc
100d1f28: movt         r3, #0x1024
100d1f2c: ldr          r3, [r3]
100d1f2e: blx          r3
100d1f30: b            #0x100d1f3c
100d1f32: mov          r0, r5
100d1f34: bl           #0x100ce028
100d1f38: mvn          r7, #0x102
100d1f3c: ldrb.w       r3, [sl, #2]
100d1f40: add.w        sb, sb, #1
100d1f44: adds         r4, #0x18
100d1f46: adds         r6, #0x1c
100d1f48: cmp          sb, r3
100d1f4a: blt.w        #0x100d1d9c
100d1f4e: mov          r0, r7
100d1f50: add          sp, #0x28
100d1f52: bl           #0x10036120
100d1f56: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
