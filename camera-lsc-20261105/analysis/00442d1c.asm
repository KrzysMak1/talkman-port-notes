00442d1c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00442d20: add.w        fp, sp, #0x1c
00442d24: sub          sp, #0x84
00442d26: mov          r7, r0
00442d28: adds         r0, #0xc
00442d2a: mov          r8, r3
00442d2c: mov          sb, r2
00442d2e: mov          sl, r1
00442d30: bl           #0x4536f0
00442d34: mov          r6, r0
00442d36: cbz          r6, #0x442d56
00442d38: movw         r4, #0x8768
00442d3c: movt         r4, #0x5e
00442d40: ldr          r3, [sp, #0xa8]
00442d42: str.w        r4, [sl]
00442d46: str.w        r4, [sb]
00442d4a: str.w        r4, [r8]
00442d4e: str          r4, [r3]
00442d50: add          sp, #0x84
00442d52: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00442d56: ldr          r4, [r7, #8]
00442d58: movs         r5, #0
00442d5a: cbz          r4, #0x442d74
00442d5c: movs         r1, #0xd
00442d5e: mov          r0, r4
00442d60: bl           #0x4458b8
00442d64: cbz          r0, #0x442d74
00442d66: ldrb.w       r3, [r4, #0x28]
00442d6a: mov          r5, r4
00442d6c: cbz          r3, #0x442d74
00442d6e: ldr          r3, [r4, #0x10]
00442d70: adds         r3, r3, #1
00442d72: str          r3, [r4, #0x10]
00442d74: movw         r3, #0x8a84
00442d78: movt         r3, #0x5e
00442d7c: ldr          r4, [sp, #0xa8]
00442d7e: add          r2, sp, #0x60
00442d80: str          r3, [sp, #0x78]
00442d82: ldr          r3, [r4, #4]
00442d84: add          r1, sp, #0x68
00442d86: add          r0, sp, #0x70
00442d88: str          r3, [sp, #0x7c]
00442d8a: ldr          r3, [r4, #8]
00442d8c: str          r3, [sp, #0x80]
00442d8e: movw         r3, #0x8b14
00442d92: movt         r3, #0x5e
00442d96: str          r3, [sp, #0x60]
00442d98: ldr.w        r3, [r8, #4]
00442d9c: str          r3, [sp, #0x64]
00442d9e: movw         r3, #0x8b00
00442da2: movt         r3, #0x5e
00442da6: str          r3, [sp, #0x68]
00442da8: ldr.w        r3, [sb, #4]
00442dac: str          r3, [sp, #0x6c]
00442dae: movw         r3, #0x8b28
00442db2: movt         r3, #0x5e
00442db6: str          r3, [sp, #0x70]
00442db8: ldr.w        r3, [sl, #4]
00442dbc: str          r3, [sp, #0x74]
00442dbe: ldr          r3, [sp, #0xc4]
00442dc0: str          r3, [sp, #0x18]
00442dc2: ldr          r3, [sp, #0xbc]
00442dc4: str          r3, [sp, #0x10]
00442dc6: ldr          r3, [sp, #0xb8]
00442dc8: str          r3, [sp, #0xc]
00442dca: ldr          r3, [sp, #0xb4]
00442dcc: str          r3, [sp, #8]
00442dce: ldr          r3, [sp, #0xb0]
00442dd0: str          r3, [sp, #4]
00442dd2: ldr          r3, [sp, #0xac]
00442dd4: str          r3, [sp]
00442dd6: add          r3, sp, #0x78
00442dd8: bl           #0x451868
00442ddc: mov          r2, r0
00442dde: ldr          r0, [r7, #8]
00442de0: str          r2, [r7, #4]
00442de2: cbz          r0, #0x442e4c
00442de4: ldrb.w       r3, [r0, #0x28]
00442de8: cbz          r3, #0x442e4c
00442dea: movs         r3, #0x1a
00442dec: str          r3, [sp, #0x58]
00442dee: ldr          r3, [sp, #0xc4]
00442df0: str          r2, [sp, #0x5c]
00442df2: movs         r2, #0x3e
00442df4: str          r3, [sp, #0x54]
00442df6: movs         r3, #0x41
00442df8: str          r3, [sp, #0x50]
00442dfa: ldr          r3, [sp, #0xc0]
00442dfc: str          r2, [sp, #0x30]
00442dfe: str          r2, [sp, #0x28]
00442e00: str          r3, [sp, #0x4c]
00442e02: movs         r3, #0x23
00442e04: str          r3, [sp, #0x48]
00442e06: ldr          r3, [sp, #0xbc]
00442e08: str          r2, [sp, #0x20]
00442e0a: movs         r2, #0x8b
00442e0c: str          r3, [sp, #0x44]
00442e0e: movs         r3, #0x40
00442e10: str          r3, [sp, #0x40]
00442e12: ldr          r3, [sp, #0xb8]
00442e14: str          r4, [sp, #0x1c]
00442e16: str.w        r8, [sp, #0x14]
00442e1a: str          r3, [sp, #0x3c]
00442e1c: movs         r3, #0x3f
00442e1e: str          r3, [sp, #0x38]
00442e20: ldr          r3, [sp, #0xb4]
00442e22: str.w        sb, [sp, #0xc]
00442e26: str.w        sl, [sp, #4]
00442e2a: str          r3, [sp, #0x34]
00442e2c: ldr          r3, [sp, #0xb0]
00442e2e: str          r3, [sp, #0x2c]
00442e30: ldr          r3, [sp, #0xac]
00442e32: str          r3, [sp, #0x24]
00442e34: movs         r3, #0x3d
00442e36: str          r3, [sp, #0x18]
00442e38: movs         r3, #0x3c
00442e3a: str          r3, [sp, #0x10]
00442e3c: movs         r3, #0x3b
00442e3e: str          r3, [sp, #8]
00442e40: movs         r3, #0x3a
00442e42: str          r3, [sp]
00442e44: movs         r3, #0xc
00442e46: movs         r1, #0xd
00442e48: bl           #0x444990
00442e4c: ldr          r3, [r7, #4]
00442e4e: cbnz         r3, #0x442e54
00442e50: mvn          r6, #0x102
00442e54: cbz          r5, #0x442e62
00442e56: ldrb.w       r3, [r5, #0x28]
00442e5a: cbz          r3, #0x442e62
00442e5c: ldr          r3, [r5, #0x10]
00442e5e: subs         r3, r3, #1
00442e60: str          r3, [r5, #0x10]
00442e62: movw         r3, #0x8768
00442e66: movt         r3, #0x5e
00442e6a: mov          r0, r6
00442e6c: str.w        r3, [sl]
00442e70: str.w        r3, [sb]
00442e74: str.w        r3, [r8]
00442e78: str          r3, [r4]
00442e7a: add          sp, #0x84
00442e7c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
