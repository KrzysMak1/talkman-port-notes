004b5dc8: bl       #0x4e3fd4
004b5dcc: add.w    r0, r5, #0x24
004b5dd0: ldm      r0!, {r1, r2, r3}
004b5dd2: add      r4, sp, #0x68
004b5dd4: ldr      r7, [r5, #0x30]
004b5dd6: stm      r4!, {r1, r2, r3}
004b5dd8: ldr      r2, [r5, #0x10]
004b5dda: ldrh.w   r3, [sp, #0x68]
004b5dde: ldrsh.w  r0, [r2, #0x18]
004b5de2: ldr      r2, [r2, #8]
004b5de4: add      r3, r2
004b5de6: sxth     r1, r3
004b5de8: ldrsh.w  r3, [sp, #0x6e]
004b5dec: subs     r3, r3, r2
004b5dee: sxth     r2, r3
004b5df0: subs     r3, r1, r0
004b5df2: strh.w   r3, [sp, #0x68]
004b5df6: subs     r3, r2, r0
004b5df8: strh.w   r3, [sp, #0x6e]
004b5dfc: ldrsh.w  r3, [sp, #0x6a]
004b5e00: subs     r3, r3, r0
004b5e02: strh.w   r3, [sp, #0x6a]
004b5e06: ldrsh.w  r3, [sp, #0x6c]
004b5e0a: subs     r3, r3, r0
004b5e0c: strh.w   r3, [sp, #0x6c]
004b5e10: cmp.w    r8, #2
004b5e14: bne      #0x4b5e22
004b5e16: ldr      r2, [sp, #0xcc]
004b5e18: ldr      r1, [sp, #0xc8]
004b5e1a: mov      r0, r5
004b5e1c: bl       #0x4b5f98
004b5e20: b        #0x4b5f0c
004b5e22: ldr      r6, [sp, #0xc4]
004b5e24: cmp      r6, #3
004b5e26: beq      #0x4b5f02
004b5e28: cmp      r6, #4
004b5e2a: beq      #0x4b5f02
004b5e2c: ldrb.w   r3, [sp, #0xf4]
004b5e30: add.w    r0, r5, #0x24
004b5e34: str.w    sl, [sp, #0x40]
004b5e38: str      r3, [sp, #0x48]
004b5e3a: ldrsh.w  r3, [sp, #0xec]
004b5e3e: str.w    sb, [sp, #0x2c]
004b5e42: add      r4, sp, #0xc
004b5e44: str      r3, [sp, #0x44]
004b5e46: ldr      r3, [sp, #0x60]
004b5e48: str      r3, [sp, #0x3c]
004b5e4a: ldr      r3, [sp, #0x50]
004b5e4c: str      r3, [sp, #0x38]
004b5e4e: ldrb.w   r3, [sp, #0xb8]
004b5e52: str      r3, [sp, #0x34]
004b5e54: ldrb.w   r3, [sp, #0xe0]
004b5e58: str      r3, [sp, #0x30]
004b5e5a: ldr      r3, [r5, #0x20]
004b5e5c: str      r3, [sp, #0x28]
004b5e5e: ldr      r3, [sp, #0xd8]
004b5e60: str      r3, [sp, #0x24]
004b5e62: ldr      r3, [sp, #0x68]
004b5e64: str      r3, [sp, #0x18]
004b5e66: ldr      r3, [sp, #0x6c]
004b5e68: str      r3, [sp, #0x1c]
004b5e6a: ldr      r3, [sp, #0x70]
004b5e6c: str      r3, [sp, #0x20]
004b5e6e: ldm      r0!, {r1, r2, r3}
004b5e70: stm      r4!, {r1, r2, r3}
004b5e72: add.w    r3, r5, #0x30
004b5e76: ldrd     r1, r2, [r5, #8]
004b5e7a: ldr      r0, [r5, #4]
004b5e7c: str      r3, [sp]
004b5e7e: ldr      r3, [r5, #0x1c]
004b5e80: str      r6, [sp, #8]
004b5e82: str.w    r8, [sp, #4]
004b5e86: bl       #0x4e52b8
004b5e8a: ldr      r3, [r5, #8]
004b5e8c: ldr      r1, [r5, #0x1c]
004b5e8e: movs     r4, #0
004b5e90: ldr      r2, [r3, #8]
004b5e92: strb.w   r4, [r2, #0x2d]
004b5e96: ldrb     r3, [r1, #0x1c]
004b5e98: ldr      r0, [r2, #0x18]
004b5e9a: cbz      r3, #0x4b5eae
004b5e9c: ldr      r3, [r1, #0x30]
004b5e9e: cmp      r3, #1
004b5ea0: bne      #0x4b5ea8
004b5ea2: movs     r3, #2
004b5ea4: str      r3, [r2, #0x18]
004b5ea6: b        #0x4b5ec8
004b5ea8: movs     r1, #1
004b5eaa: str      r1, [r2, #0x18]
004b5eac: b        #0x4b5eca
004b5eae: cmp.w    r8, #1
004b5eb2: bne      #0x4b5eba
004b5eb4: movs     r3, #3
004b5eb6: str      r3, [r2, #0x18]
