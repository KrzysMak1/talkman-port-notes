00008dac: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00008db0: sub          sp, #0xc
00008db2: mov          r4, r0
00008db4: movw         r0, #0x4ca0
00008db8: ldr          r0, [r4, r0]
00008dba: movw         r1, #0x5a2c
00008dbe: ldr          r1, [r4, r1]
00008dc0: cmp          r1, #1
00008dc2: bne          #0x8dd6
00008dc4: movw         r1, #0x1004
00008dc8: adds         r7, r0, r1
00008dca: addw         r1, r0, #0xf4c
00008dce: str          r1, [sp, #8]
00008dd0: addw         sl, r0, #0xe94
00008dd4: b            #0x8df2
00008dd6: movw         r1, #0x3c1c
00008dda: movw         r2, #0x105c
00008dde: ldrb         r1, [r4, r1]
00008de0: adds         r7, r0, r2
00008de2: addw         sl, r0, #0xeec
00008de6: addw         r2, r0, #0xfa4
00008dea: str          r2, [sp, #8]
00008dec: tst.w        r1, #2
00008df0: bne          #0x8e02
00008df2: movs         r0, #0
00008df4: movs         r6, #0
00008df6: str          r0, [sp, #4]
00008df8: mov.w        fp, #0
00008dfc: mov.w        sb, #0
00008e00: b            #0x8e1c
00008e02: movw         r1, #0x12c8
00008e06: adds         r6, r0, r1
00008e08: movw         r1, #0x1210
00008e0c: add.w        fp, r0, r1
00008e10: mov.w        sb, #1
00008e14: movw         r1, #0x1158
00008e18: add          r0, r1
00008e1a: str          r0, [sp, #4]
00008e1c: movw         r0, #0x3c28
00008e20: add.w        r8, r4, r0
00008e24: movs         r1, #0x58
00008e26: mov          r0, r8
00008e28: blx          #0x5d68
00008e2c: movw         r0, #0x3c98
00008e30: adds         r5, r4, r0
00008e32: movs         r1, #0x58
00008e34: mov          r0, r5
00008e36: blx          #0x5d68
00008e3a: movw         r0, #0x34b0
00008e3e: ldr          r0, [r4, r0]
00008e40: cbz          r0, #0x8e66
00008e42: ldr          r1, [pc, #0xd0] ; 0x269d0
00008e44: movs         r0, #4
00008e46: ldr          r2, [pc, #0xd0] ; 0x269f4
00008e48: add          r1, pc
00008e4a: add          r2, pc
00008e4c: blx          #0x5e58
00008e50: mov          r0, r8
00008e52: mov          r1, r7
00008e54: movs         r2, #0x58
00008e56: blx          #0x5e7c
00008e5a: cmp.w        sb, #0
00008e5e: beq          #0x8ebc
00008e60: mov          r0, r5
00008e62: mov          r1, r6
00008e64: b            #0x8eb6
00008e66: movw         r0, #0x3d0c
00008e6a: ldr          r0, [r4, r0]
00008e6c: cmp          r0, #1
00008e6e: bne          #0x8e94
00008e70: ldr          r1, [pc, #0xb0] ; 0x269e8
00008e72: movs         r0, #4
00008e74: ldr          r2, [pc, #0xb0] ; 0x269c6
00008e76: add          r1, pc
00008e78: add          r2, pc
00008e7a: blx          #0x5e58
00008e7e: ldr          r1, [sp, #8]
00008e80: mov          r0, r8
00008e82: movs         r2, #0x58
00008e84: blx          #0x5e7c
00008e88: cmp.w        sb, #0
00008e8c: beq          #0x8ebc
00008e8e: mov          r0, r5
00008e90: mov          r1, fp
00008e92: b            #0x8eb6
00008e94: ldr          r1, [pc, #0x84] ; 0x269e3
00008e96: movs         r0, #4
00008e98: ldr          r2, [pc, #0x84] ; 0x269a2
00008e9a: add          r1, pc
00008e9c: add          r2, pc
00008e9e: blx          #0x5e58
00008ea2: mov          r0, r8
00008ea4: mov          r1, sl
00008ea6: movs         r2, #0x58
00008ea8: blx          #0x5e7c
00008eac: cmp.w        sb, #0
00008eb0: beq          #0x8ebc
00008eb2: ldr          r1, [sp, #4]
00008eb4: mov          r0, r5
00008eb6: movs         r2, #0x58
00008eb8: blx          #0x5e7c
00008ebc: ldr          r5, [pc, #0x70] ; 0x2697c
00008ebe: movs         r0, #4
00008ec0: ldr          r1, [pc, #0x68] ; 0x269dd
00008ec2: add          r5, pc
00008ec4: add          r1, pc
00008ec6: mov          r2, r5
00008ec8: blx          #0x5e58
00008ecc: ldr.w        r8, [pc, #0x64] ; 0x269e4
00008ed0: movw         r0, #0x3c28
00008ed4: ldr.w        sb, [pc, #0x60] ; 0x269f7
00008ed8: add          r4, r0
00008eda: add          r8, pc
00008edc: mvn          r6, #0x15
00008ee0: add          sb, pc
00008ee2: add.w        r7, r6, #0x16
00008ee6: ldr          r0, [r4]
00008ee8: str          r0, [sp]
00008eea: movs         r0, #4
00008eec: mov          r1, r8
00008eee: mov          r2, r5
00008ef0: mov          r3, r7
00008ef2: blx          #0x5e58
00008ef6: ldr          r0, [r4, #0x70]
00008ef8: mov          r1, sb
00008efa: str          r0, [sp]
00008efc: movs         r0, #4
00008efe: mov          r2, r5
00008f00: mov          r3, r7
00008f02: blx          #0x5e58
00008f06: adds         r4, #4
00008f08: adds         r6, #1
00008f0a: bne          #0x8ee2
00008f0c: add          sp, #0xc
00008f0e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00008f12: nop          
00008f14: ldr          r0, [r2, #0x1c]
00008f16: movs         r2, r0
00008f18: ldr          r4, [r6, #0x1c]
00008f1a: movs         r2, r0
00008f1c: ldr          r3, [r4, #0x1c]
00008f1e: movs         r2, r0
00008f20: ldr          r2, [r4, #0x18]
00008f22: movs         r2, r0
00008f24: ldr          r0, [r5, #0x1c]
00008f26: movs         r2, r0
00008f28: ldr          r6, [r0, #0x1c]
00008f2a: movs         r2, r0
00008f2c: ldr          r5, [r3, #0x1c]
00008f2e: movs         r2, r0
00008f30: ldr          r4, [r7, #0x14]
00008f32: movs         r2, r0
00008f34: ldr          r4, [r4, #0x1c]
00008f36: movs         r2, r0
00008f38: ldr          r7, [r6, #0x1c]
00008f3a: movs         r2, r0
