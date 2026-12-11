100c5c80: push.w       {r4, r5, r6, fp, lr}
100c5c84: add.w        fp, sp, #0xc
100c5c88: bl           #0x10036108
100c5c8c: sub          sp, #0x30
100c5c8e: mov          r6, r2
100c5c90: mov          r4, r0
100c5c92: str          r1, [sp, #0x14]
100c5c94: cmp          r1, #0
100c5c96: bne          #0x100c5d24
100c5c98: movs         r3, #0
100c5c9a: strb.w       r3, [sp, #0x18]
100c5c9e: str.w        r3, [sp, #0x19]
100c5ca2: str.w        r3, [sp, #0x1d]
100c5ca6: str.w        r3, [sp, #0x21]
100c5caa: str.w        r3, [sp, #0x25]
100c5cae: strh.w       r3, [sp, #0x29]
100c5cb2: strb.w       r3, [sp, #0x2b]
100c5cb6: movw         r3, #0x60d4
100c5cba: movt         r3, #0x1024
100c5cbe: movw         r2, #0x7684
100c5cc2: movt         r2, #0x102d
100c5cc6: movs         r1, #0x14
100c5cc8: ldr          r3, [r3]
100c5cca: add          r0, sp, #0x18
100c5ccc: blx          r3
100c5cce: ldr          r3, [r4, #0x14]
100c5cd0: ldr          r5, [pc, #0x358] ; 0xfffffefa
100c5cd2: cbz          r3, #0x100c5d18
100c5cd4: mov          r0, r3
100c5cd6: ldr          r3, [r3]
100c5cd8: ldr          r3, [r3, #4]
100c5cda: blx          r3
100c5cdc: cbz          r0, #0x100c5d18
100c5cde: ldr          r3, [r4, #0x14]
100c5ce0: mov          r0, r3
100c5ce2: ldr          r3, [r3]
100c5ce4: ldr          r3, [r3, #4]
100c5ce6: blx          r3
100c5ce8: ldr          r4, [r0, #4]
100c5cea: cbz          r4, #0x100c5d18
100c5cec: add          r3, sp, #0x18
100c5cee: mov          r0, r4
100c5cf0: ldr          r4, [r4]
100c5cf2: str          r3, [sp, #8]
100c5cf4: movw         r3, #0x8810
100c5cf8: movt         r3, #0x102d
100c5cfc: movw         r2, #0x8744
100c5d00: movt         r2, #0x102d
100c5d04: movw         r1, #0x76e8
100c5d08: movt         r1, #0x102d
100c5d0c: ldr          r4, [r4, #0xc]
100c5d0e: str          r3, [sp]
100c5d10: mov.w        r3, #0x1a6
100c5d14: str          r5, [sp, #4]
100c5d16: blx          r4
100c5d18: mov          r0, r5
100c5d1a: add          sp, #0x30
100c5d1c: bl           #0x10036120
100c5d20: pop.w        {r4, r5, r6, fp, pc}
100c5d24: ldr          r3, [r4, #0x14]
100c5d26: cmp          r3, #0
100c5d28: bne          #0x100c5dbc
100c5d2a: movs         r3, #0
100c5d2c: strb.w       r3, [sp, #0x18]
100c5d30: str.w        r3, [sp, #0x19]
100c5d34: str.w        r3, [sp, #0x1d]
100c5d38: str.w        r3, [sp, #0x21]
100c5d3c: str.w        r3, [sp, #0x25]
100c5d40: strh.w       r3, [sp, #0x29]
100c5d44: strb.w       r3, [sp, #0x2b]
100c5d48: movw         r3, #0x60d4
100c5d4c: movt         r3, #0x1024
100c5d50: movw         r2, #0x7650
100c5d54: movt         r2, #0x102d
100c5d58: movs         r1, #0x14
100c5d5a: ldr          r3, [r3]
100c5d5c: add          r0, sp, #0x18
100c5d5e: blx          r3
100c5d60: ldr          r3, [r4, #0x14]
100c5d62: ldr          r5, [pc, #0x2c4] ; 0xfffffefe
100c5d64: cmp          r3, #0
100c5d66: beq          #0x100c5d18
100c5d68: mov          r0, r3
100c5d6a: ldr          r3, [r3]
100c5d6c: ldr          r3, [r3, #4]
100c5d6e: blx          r3
100c5d70: cmp          r0, #0
100c5d72: beq          #0x100c5d18
100c5d74: ldr          r3, [r4, #0x14]
100c5d76: mov          r0, r3
100c5d78: ldr          r3, [r3]
100c5d7a: ldr          r3, [r3, #4]
100c5d7c: blx          r3
100c5d7e: ldr          r4, [r0, #4]
100c5d80: cmp          r4, #0
100c5d82: beq          #0x100c5d18
100c5d84: add          r3, sp, #0x18
100c5d86: mov          r0, r4
100c5d88: ldr          r4, [r4]
100c5d8a: str          r3, [sp, #8]
100c5d8c: movw         r3, #0x8810
100c5d90: movt         r3, #0x102d
100c5d94: movw         r2, #0x8744
100c5d98: movt         r2, #0x102d
100c5d9c: movw         r1, #0x76e8
100c5da0: movt         r1, #0x102d
100c5da4: ldr          r4, [r4, #0xc]
100c5da6: str          r3, [sp]
100c5da8: mov.w        r3, #0x1ac
100c5dac: str          r5, [sp, #4]
100c5dae: blx          r4
100c5db0: mov          r0, r5
100c5db2: add          sp, #0x30
100c5db4: bl           #0x10036120
100c5db8: pop.w        {r4, r5, r6, fp, pc}
100c5dbc: movs         r3, #0
100c5dbe: str          r3, [sp, #0x10]
100c5dc0: ldr          r3, [r4, #0xc]
100c5dc2: add          r2, sp, #0x10
100c5dc4: add          r1, sp, #0x14
100c5dc6: add.w        r0, r3, #0x14
100c5dca: ldr          r3, [r3, #0x14]
100c5dcc: ldr          r3, [r3, #0xc]
100c5dce: blx          r3
100c5dd0: cmp          r0, #1
100c5dd2: bne          #0x100c5de6
100c5dd4: ldr          r3, [sp, #0x10]
100c5dd6: cbz          r3, #0x100c5de6
100c5dd8: str          r3, [r6]
100c5dda: movs         r0, #0
100c5ddc: add          sp, #0x30
100c5dde: bl           #0x10036120
100c5de2: pop.w        {r4, r5, r6, fp, pc}
100c5de6: ldr          r3, [r4, #4]
100c5de8: ldr          r1, [sp, #0x14]
100c5dea: add          r2, sp, #0x10
100c5dec: mov          r0, r3
100c5dee: ldr          r3, [r3]
100c5df0: ldr          r3, [r3, #0x10]
100c5df2: blx          r3
100c5df4: cmp          r0, #0
100c5df6: bne.w        #0x100c601a
100c5dfa: ldr          r3, [sp, #0x10]
100c5dfc: cmp          r3, #0
100c5dfe: beq.w        #0x100c601a
100c5e02: mov          r0, r3
100c5e04: ldr          r3, [r3]
100c5e06: ldr          r1, [r4, #0x10]
100c5e08: ldr          r3, [r3, #8]
100c5e0a: blx          r3
100c5e0c: mov          r5, r0
100c5e0e: cmp          r5, #0
100c5e10: beq          #0x100c5ea4
100c5e12: ldr          r3, [r4, #4]
100c5e14: ldr          r1, [sp, #0x10]
100c5e16: mov          r0, r3
100c5e18: ldr          r3, [r3]
100c5e1a: ldr          r3, [r3, #0x14]
100c5e1c: blx          r3
100c5e1e: movs         r3, #0
100c5e20: add          r1, sp, #0x18
100c5e22: mov          r0, r5
100c5e24: strb.w       r3, [sp, #0x18]
100c5e28: str.w        r3, [sp, #0x19]
100c5e2c: str.w        r3, [sp, #0x1d]
100c5e30: str.w        r3, [sp, #0x21]
100c5e34: str.w        r3, [sp, #0x25]
100c5e38: strh.w       r3, [sp, #0x29]
100c5e3c: strb.w       r3, [sp, #0x2b]
100c5e40: bl           #0x100b7898
100c5e44: ldr          r3, [r4, #0x14]
100c5e46: cmp          r3, #0
100c5e48: beq.w        #0x100c5d18
100c5e4c: mov          r0, r3
100c5e4e: ldr          r3, [r3]
100c5e50: ldr          r3, [r3, #4]
100c5e52: blx          r3
100c5e54: cmp          r0, #0
100c5e56: beq.w        #0x100c5d18
100c5e5a: ldr          r3, [r4, #0x14]
100c5e5c: mov          r0, r3
100c5e5e: ldr          r3, [r3]
100c5e60: ldr          r3, [r3, #4]
100c5e62: blx          r3
100c5e64: ldr          r4, [r0, #4]
100c5e66: cmp          r4, #0
100c5e68: beq.w        #0x100c5d18
100c5e6c: add          r3, sp, #0x18
100c5e6e: mov          r0, r4
100c5e70: ldr          r4, [r4]
100c5e72: str          r3, [sp, #8]
100c5e74: movw         r3, #0x8810
100c5e78: movt         r3, #0x102d
100c5e7c: movw         r2, #0x8744
100c5e80: movt         r2, #0x102d
100c5e84: movw         r1, #0x76e8
100c5e88: movt         r1, #0x102d
100c5e8c: ldr          r4, [r4, #0xc]
100c5e8e: str          r3, [sp]
100c5e90: movw         r3, #0x1c5
100c5e94: str          r5, [sp, #4]
100c5e96: blx          r4
100c5e98: mov          r0, r5
100c5e9a: add          sp, #0x30
100c5e9c: bl           #0x10036120
100c5ea0: pop.w        {r4, r5, r6, fp, pc}
100c5ea4: ldr          r0, [r4, #0xc]
100c5ea6: add          r2, sp, #0x10
100c5ea8: add          r1, sp, #0x14
100c5eaa: bl           #0x10070210
100c5eae: mov          r5, r0
100c5eb0: cmp          r5, #0
100c5eb2: beq          #0x100c5f46
100c5eb4: ldr          r3, [r4, #4]
100c5eb6: ldr          r1, [sp, #0x10]
100c5eb8: mov          r0, r3
100c5eba: ldr          r3, [r3]
100c5ebc: ldr          r3, [r3, #0x14]
100c5ebe: blx          r3
100c5ec0: movs         r3, #0
100c5ec2: add          r1, sp, #0x18
100c5ec4: mov          r0, r5
100c5ec6: strb.w       r3, [sp, #0x18]
100c5eca: str.w        r3, [sp, #0x19]
100c5ece: str.w        r3, [sp, #0x1d]
100c5ed2: str.w        r3, [sp, #0x21]
100c5ed6: str.w        r3, [sp, #0x25]
100c5eda: strh.w       r3, [sp, #0x29]
100c5ede: strb.w       r3, [sp, #0x2b]
100c5ee2: bl           #0x100b7898
100c5ee6: ldr          r3, [r4, #0x14]
100c5ee8: cmp          r3, #0
100c5eea: beq.w        #0x100c5d18
100c5eee: mov          r0, r3
100c5ef0: ldr          r3, [r3]
100c5ef2: ldr          r3, [r3, #4]
100c5ef4: blx          r3
100c5ef6: cmp          r0, #0
100c5ef8: beq.w        #0x100c5d18
100c5efc: ldr          r3, [r4, #0x14]
100c5efe: mov          r0, r3
100c5f00: ldr          r3, [r3]
100c5f02: ldr          r3, [r3, #4]
100c5f04: blx          r3
100c5f06: ldr          r4, [r0, #4]
100c5f08: cmp          r4, #0
100c5f0a: beq.w        #0x100c5d18
100c5f0e: add          r3, sp, #0x18
100c5f10: mov          r0, r4
100c5f12: ldr          r4, [r4]
100c5f14: str          r3, [sp, #8]
100c5f16: movw         r3, #0x8810
100c5f1a: movt         r3, #0x102d
100c5f1e: movw         r2, #0x8744
100c5f22: movt         r2, #0x102d
100c5f26: movw         r1, #0x76e8
100c5f2a: movt         r1, #0x102d
100c5f2e: ldr          r4, [r4, #0xc]
100c5f30: str          r3, [sp]
100c5f32: movw         r3, #0x1cd
100c5f36: str          r5, [sp, #4]
100c5f38: blx          r4
100c5f3a: mov          r0, r5
100c5f3c: add          sp, #0x30
100c5f3e: bl           #0x10036120
100c5f42: pop.w        {r4, r5, r6, fp, pc}
100c5f46: ldr          r3, [sp, #0x10]
100c5f48: str          r3, [r6]
100c5f4a: ldr          r3, [r4, #0x14]
100c5f4c: mov          r0, r3
100c5f4e: ldr          r3, [r3]
100c5f50: ldr          r3, [r3, #4]
100c5f52: blx          r3
100c5f54: mov          r5, r0
100c5f56: cmp          r5, #0
100c5f58: beq          #0x100c600e
100c5f5a: ldr          r1, [sp, #0x10]
100c5f5c: bl           #0x100c8330
100c5f60: mov          r6, r0
100c5f62: cbz          r6, #0x100c5fdc
100c5f64: movs         r3, #0
100c5f66: add          r1, sp, #0x18
100c5f68: strb.w       r3, [sp, #0x18]
100c5f6c: str.w        r3, [sp, #0x19]
100c5f70: str.w        r3, [sp, #0x1d]
100c5f74: str.w        r3, [sp, #0x21]
100c5f78: str.w        r3, [sp, #0x25]
100c5f7c: strh.w       r3, [sp, #0x29]
100c5f80: strb.w       r3, [sp, #0x2b]
100c5f84: bl           #0x100b7898
100c5f88: ldr          r3, [r4, #0x14]
100c5f8a: cbz          r3, #0x100c5fd0
100c5f8c: mov          r0, r3
100c5f8e: ldr          r3, [r3]
100c5f90: ldr          r3, [r3, #4]
100c5f92: blx          r3
100c5f94: cbz          r0, #0x100c5fd0
100c5f96: ldr          r3, [r4, #0x14]
100c5f98: mov          r0, r3
100c5f9a: ldr          r3, [r3]
100c5f9c: ldr          r3, [r3, #4]
100c5f9e: blx          r3
100c5fa0: ldr          r4, [r0, #4]
100c5fa2: cbz          r4, #0x100c5fd0
100c5fa4: add          r3, sp, #0x18
100c5fa6: mov          r0, r4
100c5fa8: ldr          r4, [r4]
100c5faa: str          r3, [sp, #8]
100c5fac: movw         r3, #0x8810
100c5fb0: movt         r3, #0x102d
100c5fb4: movw         r2, #0x8744
100c5fb8: movt         r2, #0x102d
100c5fbc: movw         r1, #0x76e8
100c5fc0: movt         r1, #0x102d
100c5fc4: ldr          r4, [r4, #0xc]
100c5fc6: str          r3, [sp]
100c5fc8: mov.w        r3, #0x1da
100c5fcc: str          r6, [sp, #4]
100c5fce: blx          r4
100c5fd0: mov          r0, r6
100c5fd2: add          sp, #0x30
100c5fd4: bl           #0x10036120
100c5fd8: pop.w        {r4, r5, r6, fp, pc}
100c5fdc: ldr          r3, [r5, #4]
100c5fde: cbz          r3, #0x100c5ff2
100c5fe0: mov          r0, r3
100c5fe2: ldr          r3, [r3]
100c5fe4: ldr          r3, [r3, #8]
100c5fe6: blx          r3
100c5fe8: mov          r3, r0
100c5fea: cbz          r3, #0x100c5ff2
100c5fec: ldr          r3, [r3]
100c5fee: ldr          r3, [r3, #4]
100c5ff0: blx          r3
100c5ff2: ldr          r3, [r5, #0x14]
100c5ff4: cbz          r3, #0x100c6000
100c5ff6: mov          r0, r3
100c5ff8: ldr          r3, [r3]
100c5ffa: ldr          r1, [sp, #0x10]
100c5ffc: ldr          r3, [r3, #8]
100c5ffe: blx          r3
100c6000: ldr          r3, [r5, #8]
100c6002: cbz          r3, #0x100c600e
100c6004: mov          r0, r3
100c6006: ldr          r3, [r3]
100c6008: ldr          r1, [sp, #0x10]
100c600a: ldr          r3, [r3, #4]
100c600c: blx          r3
100c600e: movs         r0, #0
100c6010: add          sp, #0x30
100c6012: bl           #0x10036120
100c6016: pop.w        {r4, r5, r6, fp, pc}
100c601a: mvn          r0, #0x104
100c601e: add          sp, #0x30
100c6020: bl           #0x10036120
100c6024: pop.w        {r4, r5, r6, fp, pc}
