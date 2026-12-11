00458db4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00458db8: add.w        fp, sp, #0x1c
00458dbc: sub          sp, #0x1c
00458dbe: mov          r4, r1
00458dc0: ldr          r7, [r4, #4]
00458dc2: mov          r5, r3
00458dc4: mov          r6, r2
00458dc6: mov          r8, r0
00458dc8: cbnz         r7, #0x458de6
00458dca: movw         r0, #0x8768
00458dce: movt         r0, #0x5e
00458dd2: ldr          r3, [sp, #0x40]
00458dd4: str          r0, [r4]
00458dd6: str          r0, [r6]
00458dd8: str          r0, [r5]
00458dda: str          r0, [r3]
00458ddc: mvn          r0, #0x104
00458de0: add          sp, #0x1c
00458de2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00458de6: movs         r3, #0
00458de8: str          r3, [sp, #0x10]
00458dea: ldr          r3, [r7, #8]
00458dec: str          r3, [sp, #0x14]
00458dee: ldr          r3, [r7, #4]
00458df0: cmp          r3, #0
00458df2: beq          #0x458e9a
00458df4: movs         r2, #0
00458df6: str          r2, [sp, #0x10]
00458df8: add.w        r0, r3, #0x14
00458dfc: ldr          r3, [r3, #0x14]
00458dfe: add          r2, sp, #0x10
00458e00: add          r1, sp, #0x14
00458e02: ldr          r3, [r3, #0xc]
00458e04: blx          r3
00458e06: cmp          r0, #1
00458e08: bne          #0x458e96
00458e0a: ldr          r0, [sp, #0x10]
00458e0c: str          r0, [sp, #0x10]
00458e0e: cmp          r0, #0
00458e10: beq          #0x458e9a
00458e12: ldr          r7, [sp, #0x40]
00458e14: ldr          r2, [r5, #4]
00458e16: ldr          r1, [r6, #4]
00458e18: ldr          r3, [r7, #4]
00458e1a: bl           #0x49cc30
00458e1e: str.w        r0, [r8, #4]
00458e22: cbz          r0, #0x458e90
00458e24: bl           #0x49f814
00458e28: str.w        r0, [r8, #8]
00458e2c: cbz          r0, #0x458e90
00458e2e: ldr.w        sb, [r8, #4]
00458e32: movw         r0, #0xb8
00458e36: movt         r0, #0x58
00458e3a: add.w        r1, sb, #4
00458e3e: bl           #0x442b80
00458e42: ldrh.w       r3, [sb, #0x72]
00458e46: ldr.w        sl, [sp, #0x50]
00458e4a: ldr          r2, [sp, #0x54]
00458e4c: str          r3, [sp, #0xc]
00458e4e: ldrh.w       r3, [sb, #0x70]
00458e52: add.w        r1, sb, #0x54
00458e56: add.w        r0, sb, #4
00458e5a: str          r3, [sp, #8]
00458e5c: ldr          r3, [sp, #0x4c]
00458e5e: str.w        sl, [sp, #4]
00458e62: str          r3, [sp]
00458e64: ldr          r3, [sp, #0x58]
00458e66: bl           #0x49fac0
00458e6a: str.w        r0, [r8, #0xc8]
00458e6e: cbz          r0, #0x458e90
00458e70: ldrb.w       r2, [sb, #4]
00458e74: cbz          r2, #0x458ed8
00458e76: ldr          r2, [r0, #4]
00458e78: ldr          r3, [sp, #0x4c]
00458e7a: ldr          r1, [sp, #0x44]
00458e7c: ldr.w        r0, [r2, #0xd8]
00458e80: ldr          r2, [sp, #0x48]
00458e82: str.w        sl, [sp]
00458e86: bl           #0x49fc98
00458e8a: str.w        r0, [r8, #0xcc]
00458e8e: cbnz         r0, #0x458ede
00458e90: mvn          r0, #0x102
00458e94: b            #0x458ef8
00458e96: movs         r3, #0
00458e98: str          r3, [sp, #0x10]
00458e9a: add          r2, sp, #0x10
00458e9c: movs         r1, #6
00458e9e: mov          r0, r7
00458ea0: bl           #0x446b4c
00458ea4: mov          r1, r0
00458ea6: ldr          r0, [sp, #0x10]
00458ea8: cbnz         r0, #0x458eba
00458eaa: add          r2, sp, #0x10
00458eac: movw         r1, #0xfe9b
00458eb0: mov          r0, r7
00458eb2: bl           #0x446b4c
00458eb6: mov          r1, r0
00458eb8: ldr          r0, [sp, #0x10]
00458eba: cmp          r1, #0
00458ebc: beq          #0x458e12
00458ebe: movw         r2, #0x8768
00458ec2: movt         r2, #0x5e
00458ec6: ldr          r3, [sp, #0x40]
00458ec8: mov          r0, r1
00458eca: str          r2, [r4]
00458ecc: str          r2, [r6]
00458ece: str          r2, [r5]
00458ed0: str          r2, [r3]
00458ed2: add          sp, #0x1c
00458ed4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00458ed8: movs         r3, #0
00458eda: str.w        r3, [r8, #0xcc]
00458ede: bl           #0x49fc08
00458ee2: str.w        r0, [r8, #0xd0]
00458ee6: cmp          r0, #0
00458ee8: beq          #0x458e90
00458eea: add.w        r2, r8, #0xc
00458eee: add.w        r1, sb, #4
00458ef2: bl           #0x459344
00458ef6: movs         r0, #0
00458ef8: movw         r3, #0x8768
00458efc: movt         r3, #0x5e
00458f00: str          r3, [r4]
00458f02: str          r3, [r6]
00458f04: str          r3, [r5]
00458f06: str          r3, [r7]
00458f08: add          sp, #0x1c
00458f0a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
