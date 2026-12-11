00448e04: push.w       {r4, r5, r6, r7, r8, fp, lr}
00448e08: add.w        fp, sp, #0x14
00448e0c: sub          sp, #0x54
00448e0e: ldr.w        r3, [r0, #0x348]
00448e12: mov          r4, r0
00448e14: movw         r1, #0x8078
00448e18: movt         r1, #0x57
00448e1c: mov          r0, r3
00448e1e: ldr          r3, [r3]
00448e20: add          r2, sp, #0x10
00448e22: ldr          r3, [r3, #0x14]
00448e24: blx          r3
00448e26: cmp          r0, #0
00448e28: bne.w        #0x448f5a
00448e2c: ldr          r3, [r4, #0xc]
00448e2e: ldr          r7, [sp, #0x10]
00448e30: add.w        r3, r3, #0x1a20
00448e34: ldr          r2, [r3]
00448e36: ldr          r3, [r2, #0x60]
00448e38: cmp          r3, #0
00448e3a: beq.w        #0x448f60
00448e3e: ldr          r3, [r2, #0x58]
00448e40: cmp          r3, #0
00448e42: beq.w        #0x448f60
00448e46: ldr          r3, [r2, #0x54]
00448e48: cmp          r3, #4
00448e4a: bne.w        #0x448f60
00448e4e: vldr         s0, [pc, #0x11c]
00448e52: mvn          r1, #0
00448e56: strd         r1, r1, [sp, #0x18]
00448e5a: strd         r1, r1, [sp, #0x20]
00448e5e: str          r1, [sp, #0x28]
00448e60: movs         r3, #0
00448e62: strd         r1, r1, [sp, #0x38]
00448e66: add          r1, sp, #0x18
00448e68: add.w        r0, r2, #0x50
00448e6c: vstr         s0, [sp, #0x30]
00448e70: vstr         s0, [sp, #0x34]
00448e74: vstr         s0, [sp, #0x40]
00448e78: strb.w       r3, [sp, #0x2c]
00448e7c: strd         r3, r3, [sp, #0x44]
00448e80: strd         r3, r3, [sp, #0x4c]
00448e84: bl           #0x45b7b8
00448e88: cmp          r0, #0
00448e8a: bne          #0x448f5a
00448e8c: ldrb.w       r3, [sp, #0x2c]
00448e90: cmp          r3, #0
00448e92: beq          #0x448f58
00448e94: ldr          r3, [r7]
00448e96: ldrd         r6, r5, [sp, #0x24]
00448e9a: movw         r1, #0x93d8
00448e9e: movt         r1, #0x57
00448ea2: ldr          r3, [r3, #0x1c]
00448ea4: mov          r2, r6
00448ea6: mov          r0, r7
00448ea8: blx          r3
00448eaa: ldr          r3, [r7]
00448eac: ldr          r2, [sp, #0x28]
00448eae: movw         r1, #0x93e4
00448eb2: movt         r1, #0x57
00448eb6: ldr          r3, [r3, #0x1c]
00448eb8: mov          r0, r7
00448eba: blx          r3
00448ebc: ldr          r4, [r7]
00448ebe: ldr          r2, [sp, #0x44]
00448ec0: movw         r1, #0x93f0
00448ec4: movt         r1, #0x57
00448ec8: ldr          r4, [r4, #0x58]
00448eca: mul          r3, r5, r6
00448ece: mov.w        r8, #0
00448ed2: mov          r0, r7
00448ed4: str.w        r8, [sp, #0xc]
00448ed8: str.w        r8, [sp, #8]
00448edc: str.w        r8, [sp, #4]
00448ee0: str.w        r8, [sp]
00448ee4: blx          r4
00448ee6: ldr          r4, [r7]
00448ee8: ldr          r2, [sp, #0x48]
00448eea: movw         r1, #0x93fc
00448eee: movt         r1, #0x57
00448ef2: ldr          r4, [r4, #0x58]
00448ef4: mul          r3, r5, r6
00448ef8: mov          r0, r7
00448efa: str.w        r8, [sp, #0xc]
00448efe: str.w        r8, [sp, #8]
00448f02: str.w        r8, [sp, #4]
00448f06: str.w        r8, [sp]
00448f0a: blx          r4
00448f0c: ldr          r4, [r7]
00448f0e: ldr          r2, [sp, #0x50]
00448f10: movw         r1, #0x9408
00448f14: movt         r1, #0x57
00448f18: ldr          r4, [r4, #0x58]
00448f1a: mul          r3, r5, r6
00448f1e: mov          r0, r7
00448f20: str.w        r8, [sp, #0xc]
00448f24: str.w        r8, [sp, #8]
00448f28: str.w        r8, [sp, #4]
00448f2c: str.w        r8, [sp]
00448f30: blx          r4
00448f32: ldr          r4, [r7]
00448f34: ldr          r2, [sp, #0x4c]
00448f36: movw         r1, #0x9414
00448f3a: movt         r1, #0x57
00448f3e: ldr          r4, [r4, #0x58]
00448f40: mul          r3, r5, r6
00448f44: mov          r0, r7
00448f46: str.w        r8, [sp, #0xc]
00448f4a: str.w        r8, [sp, #8]
00448f4e: str.w        r8, [sp, #4]
00448f52: str.w        r8, [sp]
00448f56: blx          r4
00448f58: movs         r0, #0
00448f5a: add          sp, #0x54
00448f5c: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00448f60: ldr          r0, [pc, #4]
00448f62: add          sp, #0x54
00448f64: pop.w        {r4, r5, r6, r7, r8, fp, pc}
