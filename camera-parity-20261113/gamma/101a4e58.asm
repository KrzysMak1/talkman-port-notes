101a4e58: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
101a4e5c: add.w        fp, sp, #0x20
101a4e60: mov          r5, r0
101a4e62: ldr          r4, [r5, #0x18]
101a4e64: mov.w        sl, #0
101a4e68: strb.w       sl, [r0]
101a4e6c: cbz          r4, #0x101a4eb6
101a4e6e: ldr          r0, [r4]
101a4e70: cbz          r0, #0x101a4e7e
101a4e72: movw         r3, #0x6010
101a4e76: movt         r3, #0x1024
101a4e7a: ldr          r3, [r3]
101a4e7c: blx          r3
101a4e7e: str.w        sl, [r4]
101a4e82: str.w        sl, [r4, #0x14]
101a4e86: ldr          r4, [r5, #0x18]
101a4e88: cbz          r4, #0x101a4eb2
101a4e8a: ldr          r0, [r4]
101a4e8c: cbz          r0, #0x101a4e9a
101a4e8e: movw         r3, #0x6010
101a4e92: movt         r3, #0x1024
101a4e96: ldr          r3, [r3]
101a4e98: blx          r3
101a4e9a: str.w        sl, [r4]
101a4e9e: str.w        sl, [r4, #0x14]
101a4ea2: ldr          r0, [r5, #0x18]
101a4ea4: cbz          r0, #0x101a4eb2
101a4ea6: movw         r3, #0x6010
101a4eaa: movt         r3, #0x1024
101a4eae: ldr          r3, [r3]
101a4eb0: blx          r3
101a4eb2: str.w        sl, [r5, #0x18]
101a4eb6: movw         r8, #0x6010
101a4eba: movt         r8, #0x1024
101a4ebe: movw         sb, #0x6010
101a4ec2: movt         sb, #0x1024
101a4ec6: movw         r7, #0x6010
101a4eca: movt         r7, #0x1024
101a4ece: movs         r6, #4
101a4ed0: movs         r1, #0
101a4ed2: ldr          r4, [r5, #0x1c]
101a4ed4: cbz          r4, #0x101a4f2c
101a4ed6: ldr          r0, [r4]
101a4ed8: cbz          r0, #0x101a4ee2
101a4eda: ldr.w        r3, [r8]
101a4ede: blx          r3
101a4ee0: movs         r1, #0
101a4ee2: adds         r3, r4, #4
101a4ee4: add.w        r2, r3, #0xa0
101a4ee8: str.w        sl, [r4]
101a4eec: str          r1, [r3], #4
101a4ef0: cmp          r3, r2
101a4ef2: bne          #0x101a4eec
101a4ef4: str.w        sl, [r4, #0xc4]
101a4ef8: ldr          r4, [r5, #0x1c]
101a4efa: cbz          r4, #0x101a4f26
101a4efc: ldr          r0, [r4]
101a4efe: cbz          r0, #0x101a4f06
101a4f00: ldr.w        r3, [sb]
101a4f04: blx          r3
101a4f06: adds         r3, r4, #4
101a4f08: add.w        r2, r3, #0xa0
101a4f0c: str.w        sl, [r4]
101a4f10: movs         r1, #0
101a4f12: str          r1, [r3], #4
101a4f16: cmp          r3, r2
101a4f18: bne          #0x101a4f12
101a4f1a: str.w        sl, [r4, #0xc4]
101a4f1e: ldr          r0, [r5, #0x1c]
101a4f20: cbz          r0, #0x101a4f26
101a4f22: ldr          r3, [r7]
101a4f24: blx          r3
101a4f26: str.w        sl, [r5, #0x1c]
101a4f2a: movs         r1, #0
101a4f2c: adds         r5, r5, #4
101a4f2e: subs         r6, r6, #1
101a4f30: bne          #0x101a4ed2
101a4f32: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
