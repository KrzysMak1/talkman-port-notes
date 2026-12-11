004a0cd0: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
004a0cd4: add.w        fp, sp, #0x20
004a0cd8: mov          r6, r0
004a0cda: ldr          r3, [r6, #8]
004a0cdc: mov          r5, r1
004a0cde: ldr          r2, [r3, #4]
004a0ce0: ldr          r3, [r2, #8]
004a0ce2: cmp          r3, #1
004a0ce4: beq          #0x4a0cee
004a0ce6: ldr          r4, [pc, #0x1dc] ; literal 0xfffffefe
004a0ce8: mov          r0, r4
004a0cea: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
004a0cee: ldr          r1, [r2, #4]
004a0cf0: ldr          r3, [r1, #0xc]
004a0cf2: cmp          r3, #0
004a0cf4: beq.w        #0x4a0ea6
004a0cf8: ldr          r3, [r1, #0x10]
004a0cfa: cmp          r3, #0
004a0cfc: beq.w        #0x4a0ea6
004a0d00: mov.w        sb, #0
004a0d04: mvn.w        r8, sb
004a0d08: strd         r8, r8, [r2, #0x10]
004a0d0c: strd         r8, r3, [r2, #0x18]
004a0d10: str.w        sb, [r2, #0xc]
004a0d14: str          r3, [r2, #0x20]
004a0d16: ldrb.w       r3, [r5, #0x29]
004a0d1a: movs         r7, #0
004a0d1c: cbz          r3, #0x4a0d20
004a0d1e: movs         r7, #1
004a0d20: ldr          r4, [r6, #8]
004a0d22: ldr          r2, [r4, #4]
004a0d24: ldr          r3, [r2, #8]
004a0d26: cmp          r3, #1
004a0d28: bne          #0x4a0ce6
004a0d2a: ldr          r2, [r2, #0x20]
004a0d2c: cmp          r2, #0
004a0d2e: beq.w        #0x4a0ea6
004a0d32: movw         r3, #0xc6f7
004a0d36: strh.w       r3, [sp]
004a0d3a: movs         r3, #0
004a0d3c: str          r3, [sp, #4]
004a0d3e: ldr          r3, [r2, #0xc]
004a0d40: add          r2, sp, #4
004a0d42: mov          r1, sp
004a0d44: add.w        r0, r3, #0x14
004a0d48: ldr          r3, [r3, #0x14]
004a0d4a: ldr          r3, [r3, #0xc]
004a0d4c: blx          r3
004a0d4e: ldr          r1, [sp, #4]
004a0d50: cmp          r1, #0
004a0d52: beq.w        #0x4a0ea6
004a0d56: mov          r0, r1
004a0d58: bl           #0x4eea80
004a0d5c: ldr          r2, [r1, #0x14]
004a0d5e: cmp          r0, #4
004a0d60: bls          #0x4a0d64
004a0d62: ldr          r2, [r1, #0x10]
004a0d64: cmp          r2, #0
004a0d66: beq.w        #0x4a0ea6
004a0d6a: ldr          r3, [r4, #0xc]
004a0d6c: cmp          r2, r3
004a0d6e: bhi.w        #0x4a0ea6
004a0d72: ldr          r3, [r4, #8]
004a0d74: add          r3, r2
004a0d76: movs         r2, #1
004a0d78: strd         r7, r2, [r3]
004a0d7c: ldrb.w       r3, [r5, #0x250]
004a0d80: cbz          r3, #0x4a0db2
004a0d82: ldr.w        r3, [r5, #0x254]
004a0d86: subs         r1, r3, #1
004a0d88: cmp          r1, #3
004a0d8a: bhi          #0x4a0da2
004a0d8c: tbb          [pc, r1]
004a0d90: lsls         r2, r0, #0x10
004a0d92: lsrs         r6, r0, #0x20
004a0d94: movs         r2, #1
004a0d96: b            #0x4a0da2
004a0d98: movs         r2, #6
004a0d9a: b            #0x4a0da2
004a0d9c: movs         r2, #3
004a0d9e: b            #0x4a0da2
004a0da0: movs         r2, #8
004a0da2: ldr          r0, [r6, #8]
004a0da4: mov.w        r1, #0x112
004a0da8: bl           #0x4dae38
004a0dac: mov          r4, r0
004a0dae: cmp          r4, #0
004a0db0: bne          #0x4a0eaa
004a0db2: ldr          r0, [r6, #8]
004a0db4: bl           #0x4db0b4
004a0db8: mov          r4, r0
004a0dba: cmp          r4, #0
004a0dbc: bne          #0x4a0eaa
004a0dbe: ldrh         r2, [r5, #0x2c]
004a0dc0: ldr          r0, [r6, #8]
004a0dc2: movw         r1, #0x9209
004a0dc6: bl           #0x4dae38
004a0dca: cmp          r0, #0
004a0dcc: bne          #0x4a0ea0
004a0dce: ldr.w        r1, [r5, #0x248]
004a0dd2: movs         r2, #0
004a0dd4: cmp          r1, #3
004a0dd6: bhi          #0x4a0de2
004a0dd8: tbb          [pc, r1]
004a0ddc: lsls         r2, r0, #8
004a0dde: lsls         r2, r0, #8
004a0de0: movs         r2, #1
004a0de2: ldr          r0, [r6, #8]
004a0de4: movw         r1, #0x9207
004a0de8: bl           #0x4dae38
004a0dec: cmp          r0, #0
004a0dee: bne          #0x4a0ea0
004a0df0: vldr         s1, [r5, #0x24c]
004a0df4: vcmpe.f32    s1, #0
004a0df8: vmrs         apsr_nzcv, fpscr
004a0dfc: ble          #0x4a0e04
004a0dfe: vldr         d1, [pc, #0xbc]
004a0e02: b            #0x4a0e08
004a0e04: vldr         d1, [pc, #0xac]
004a0e08: vldr         s0, [pc, #0xa4]
004a0e0c: ldr          r0, [r6, #8]
004a0e0e: movs         r3, #6
004a0e10: movw         r1, #0x9204
004a0e14: vmul.f32     s0, s1, s0
004a0e18: vcvt.f64.f32 d0, s0
004a0e1c: vadd.f64     d0, d0, d1
004a0e20: vcvt.s32.f64 s0, d0
004a0e24: vmov         r2, s0
004a0e28: bl           #0x4daea0
004a0e2c: cbnz         r0, #0x4a0ea0
004a0e2e: ldrh         r2, [r5, #0x30]
004a0e30: ldr          r0, [r6, #8]
004a0e32: movw         r1, #0xa402
004a0e36: bl           #0x4dae38
004a0e3a: cbnz         r0, #0x4a0ea0
004a0e3c: ldrh         r2, [r5, #0x38]
004a0e3e: ldr          r0, [r6, #8]
004a0e40: movw         r1, #0xa403
004a0e44: bl           #0x4dae38
004a0e48: cbnz         r0, #0x4a0ea0
004a0e4a: ldrh         r2, [r5, #0x34]
004a0e4c: ldr          r0, [r6, #8]
004a0e4e: movw         r1, #0xa406
004a0e52: bl           #0x4dae38
004a0e56: cbnz         r0, #0x4a0ea0
004a0e58: ldrh         r2, [r5, #0x3c]
004a0e5a: ldr          r0, [r6, #8]
004a0e5c: movw         r1, #0x9208
004a0e60: bl           #0x4dae38
004a0e64: cbnz         r0, #0x4a0ea0
004a0e66: ldrb.w       r3, [r5, #0x2e8]
004a0e6a: cbz          r3, #0x4a0eaa
004a0e6c: ldr          r3, [r6, #8]
004a0e6e: ldr          r2, [r3, #4]
004a0e70: ldr          r3, [r2, #8]
004a0e72: cmp          r3, #1
004a0e74: bne.w        #0x4a0ce6
004a0e78: ldr          r1, [r2, #0x1c]
004a0e7a: ldrh.w       r3, [r1, #0x58]
004a0e7e: cbz          r3, #0x4a0ea6
004a0e80: ldr          r3, [r1, #0x5c]
004a0e82: cbz          r3, #0x4a0ea6
004a0e84: str          r3, [r2, #0x20]
004a0e86: strd         r8, sb, [r2, #0x14]
004a0e8a: str.w        r8, [r2, #0x10]
004a0e8e: vldr         d2, [r5, #0x300]
004a0e92: vldr         d1, [r5, #0x2f8]
004a0e96: vldr         d0, [r5, #0x2f0]
004a0e9a: ldr          r0, [r6, #8]
004a0e9c: bl           #0x4a264c
004a0ea0: mov          r4, r0
004a0ea2: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
004a0ea6: mvn          r4, #0x106
004a0eaa: mov          r0, r4
004a0eac: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
