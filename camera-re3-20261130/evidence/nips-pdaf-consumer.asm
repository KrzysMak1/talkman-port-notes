004f1dd4: push.w   {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004f1dd8: add.w    fp, sp, #0x20
004f1ddc: mov      r6, r1
004f1dde: ldr      r1, [r6, #0xc]
004f1de0: mov      sb, r2
004f1de2: mov      r4, r0
004f1de4: cbz      r1, #0x4f1dec
004f1de6: ldr      r0, [r4, #4]
004f1de8: bl       #0x4b4eb0
004f1dec: ldr      r1, [r6, #8]
004f1dee: cbz      r1, #0x4f1df6
004f1df0: ldr      r0, [r4, #4]
004f1df2: bl       #0x4b4f1c
004f1df6: ldrb     r3, [r4, #8]
004f1df8: movw     r8, #0x270f
004f1dfc: mov.w    sl, #0
004f1e00: cmp      r3, #0
004f1e02: str.w    r8, [r4, #0xc]
004f1e06: strb.w   sl, [r4, #0x10]
004f1e0a: beq      #0x4f1eb4
004f1e0c: ldrb     r3, [r4, #9]
004f1e0e: cmp      r3, #1
004f1e10: bne      #0x4f1eb4
004f1e12: ldrd     r3, r2, [r6]
004f1e16: movs     r5, #0
004f1e18: mul      r7, r2, r3
004f1e1c: cmp      r7, #0
004f1e1e: beq      #0x4f1eb4
004f1e20: ldr      r3, [r6, #0xc]
004f1e22: mov      r1, r5
004f1e24: mov      r0, r3
004f1e26: ldr      r3, [r3]
004f1e28: ldr      r3, [r3, #8]
004f1e2a: blx      r3
004f1e2c: ldr      r3, [r0]
004f1e2e: cmp      r3, #0xe5
004f1e30: bls      #0x4f1e56
004f1e32: ldr      r3, [r6, #8]
004f1e34: mov      r1, r5
004f1e36: mov      r0, r3
004f1e38: ldr      r3, [r3]
004f1e3a: ldr      r3, [r3, #8]
004f1e3c: blx      r3
004f1e3e: ldr      r3, [r0]
004f1e40: ldr      r2, [r4, #0xc]
004f1e42: cmp      r2, r3
004f1e44: ble      #0x4f1e56
004f1e46: ldr      r3, [r6, #8]
004f1e48: mov      r1, r5
004f1e4a: mov      r0, r3
004f1e4c: ldr      r3, [r3]
004f1e4e: ldr      r3, [r3, #8]
004f1e50: blx      r3
004f1e52: ldr      r3, [r0]
004f1e54: str      r3, [r4, #0xc]
004f1e56: adds     r5, r5, #1
004f1e58: cmp      r5, r7
004f1e5a: blo      #0x4f1e20
004f1e5c: ldr      r3, [r4, #0xc]
004f1e5e: cmp      r3, r8
004f1e60: beq      #0x4f1eb4
004f1e62: ldr      r1, [r4, #0x14]
004f1e64: sub.w    r0, sb, r3
004f1e68: ldr      r3, [r1, #0xc]
004f1e6a: cbnz     r3, #0x4f1e6e
004f1e6c: ldr      r3, [r1, #4]
004f1e6e: subs     r3, r3, #1
004f1e70: str      r3, [r1, #0xc]
004f1e72: ldrd     r2, r3, [r1, #4]
004f1e76: adds     r3, r3, #1
004f1e78: str      r3, [r1, #8]
004f1e7a: cmp      r3, r2
004f1e7c: bls      #0x4f1e80
004f1e7e: str      r2, [r1, #8]
004f1e80: ldrd     r2, r3, [r1, #0xc]
004f1e84: str.w    r0, [r3, r2, lsl #2]
004f1e88: ldr      r2, [r4, #0x18]
004f1e8a: ldr      r3, [r2, #0xc]
004f1e8c: cbnz     r3, #0x4f1e90
004f1e8e: ldr      r3, [r2, #4]
004f1e90: subs     r3, r3, #1
004f1e92: str      r3, [r2, #0xc]
004f1e94: ldrd     r1, r3, [r2, #4]
004f1e98: adds     r3, r3, #1
004f1e9a: str      r3, [r2, #8]
004f1e9c: cmp      r3, r1
004f1e9e: bls      #0x4f1ea2
004f1ea0: str      r1, [r2, #8]
004f1ea2: ldrd     r1, r2, [r2, #0xc]
004f1ea6: ldr      r3, [r4, #0xc]
004f1ea8: str.w    r3, [r2, r1, lsl #2]
004f1eac: movs     r3, #1
004f1eae: strb     r3, [r4, #0x10]
004f1eb0: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004f1eb4: ldr      r2, [r4, #0x14]
004f1eb6: ldr      r3, [r2, #8]
004f1eb8: cbz      r3, #0x4f1ebe
004f1eba: subs     r3, r3, #1
004f1ebc: str      r3, [r2, #8]
004f1ebe: strb.w   sl, [r4, #0x10]
004f1ec2: pop.w    {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004f1ec6: movs     r0, r0
004f1ec8: push.w   {r4, r5, fp, lr}
004f1ecc: add.w    fp, sp, #8
004f1ed0: mov      r5, r0
004f1ed2: ldrb     r3, [r5, #0x10]
004f1ed4: cmp      r3, #0
004f1ed6: ldr      r3, [r5, #0x14]
004f1ed8: beq      #0x4f1f46
004f1eda: mov      r0, r3
004f1edc: ldr      r3, [r3]
004f1ede: ldr      r3, [r3, #0x10]
004f1ee0: blx      r3
004f1ee2: ldr      r3, [r5, #0x14]
004f1ee4: ldr      r0, [r0]
004f1ee6: movs     r4, #0
004f1ee8: strd     r4, r4, [r3, #8]
004f1eec: ldr      r1, [r5, #0x14]
004f1eee: ldr      r3, [r1, #0xc]
004f1ef0: cbnz     r3, #0x4f1ef4
004f1ef2: ldr      r3, [r1, #4]
004f1ef4: subs     r3, r3, #1
004f1ef6: str      r3, [r1, #0xc]
004f1ef8: ldrd     r2, r3, [r1, #4]
004f1efc: adds     r3, r3, #1
004f1efe: str      r3, [r1, #8]
004f1f00: cmp      r3, r2
004f1f02: bls      #0x4f1f06
004f1f04: str      r2, [r1, #8]
004f1f06: ldrd     r2, r3, [r1, #0xc]
004f1f0a: str.w    r0, [r3, r2, lsl #2]
004f1f0e: ldr      r3, [r5, #0x18]
004f1f10: mov      r0, r3
004f1f12: ldr      r3, [r3]
004f1f14: ldr      r3, [r3, #0x10]
004f1f16: blx      r3
004f1f18: ldr      r3, [r5, #0x18]
004f1f1a: ldr      r0, [r0]
004f1f1c: strd     r4, r4, [r3, #8]
004f1f20: ldr      r1, [r5, #0x18]
004f1f22: ldr      r3, [r1, #0xc]
004f1f24: cbnz     r3, #0x4f1f28
004f1f26: ldr      r3, [r1, #4]
004f1f28: subs     r3, r3, #1
004f1f2a: str      r3, [r1, #0xc]
004f1f2c: ldrd     r2, r3, [r1, #4]
004f1f30: adds     r3, r3, #1
004f1f32: str      r3, [r1, #8]
004f1f34: cmp      r3, r2
004f1f36: bls      #0x4f1f3a
004f1f38: str      r2, [r1, #8]
004f1f3a: ldrd     r2, r3, [r1, #0xc]
004f1f3e: str.w    r0, [r3, r2, lsl #2]
004f1f42: pop.w    {r4, r5, fp, pc}
004f1f46: movs     r4, #0
004f1f48: strd     r4, r4, [r3, #8]
004f1f4c: ldr      r3, [r5, #0x18]
004f1f4e: strd     r4, r4, [r3, #8]
004f1f52: pop.w    {r4, r5, fp, pc}
004f1f56: movs     r0, r0
