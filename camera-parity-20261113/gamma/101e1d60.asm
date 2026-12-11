101e1d60: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
101e1d64: add.w        fp, sp, #0x18
101e1d68: sub          sp, #0x28
101e1d6a: mov          r7, r0
101e1d6c: ldr          r4, [r7, #0x34]
101e1d6e: movs         r5, #0
101e1d70: mov          r8, r2
101e1d72: mov          sb, r1
101e1d74: cbz          r4, #0x101e1d8e
101e1d76: movs         r1, #1
101e1d78: mov          r0, r4
101e1d7a: bl           #0x100a7ef8
101e1d7e: cbz          r0, #0x101e1d8e
101e1d80: ldrb.w       r3, [r4, #0x28]
101e1d84: mov          r5, r4
101e1d86: cbz          r3, #0x101e1d8e
101e1d88: ldr          r3, [r4, #0x10]
101e1d8a: adds         r3, r3, #1
101e1d8c: str          r3, [r4, #0x10]
101e1d8e: add.w        r0, r7, #0x38
101e1d92: mov          r2, r8
101e1d94: mov          r1, sb
101e1d96: bl           #0x101e2ca4
101e1d9a: mov          r6, r0
101e1d9c: cbnz         r6, #0x101e1df4
101e1d9e: ldr          r3, [r7, #0x30]
101e1da0: movw         r1, #0x79e8
101e1da4: movt         r1, #0x102d
101e1da8: add          r2, sp, #0x20
101e1daa: ldr.w        r3, [r3, #0x348]
101e1dae: mov          r0, r3
101e1db0: ldr          r3, [r3]
101e1db2: ldr          r3, [r3, #0x14]
101e1db4: blx          r3
101e1db6: cbnz         r0, #0x101e1dd4
101e1db8: ldr          r4, [sp, #0x20]
101e1dba: movw         r1, #0x9480
101e1dbe: movt         r1, #0x102d
101e1dc2: mov.w        r3, #0x10000
101e1dc6: mov          r0, r4
101e1dc8: ldr          r4, [r4]
101e1dca: str          r3, [sp]
101e1dcc: mov          r3, r8
101e1dce: ldr          r4, [r4, #0x74]
101e1dd0: mov          r2, sb
101e1dd2: blx          r4
101e1dd4: ldr          r3, [r7, #0x30]
101e1dd6: ldr          r2, [r3, #8]
101e1dd8: ldr          r3, [r2, #0xc]
101e1dda: cbz          r3, #0x101e1de0
101e1ddc: cmp          r3, #1
101e1dde: bne          #0x101e1df4
101e1de0: movw         r0, #0xab18
101e1de4: movt         r0, #0x102e
101e1de8: ldr          r3, [r2, #4]
101e1dea: add.w        r1, r7, #0x11c
101e1dee: bl           #0x1003fda0
101e1df2: str          r1, [r3, #0x78]
101e1df4: ldr          r0, [r7, #0x34]
101e1df6: cbz          r0, #0x101e1e20
101e1df8: ldrb.w       r3, [r0, #0x28]
101e1dfc: cbz          r3, #0x101e1e20
101e1dfe: movs         r3, #2
101e1e00: str          r3, [sp, #0x14]
101e1e02: movs         r3, #0xc
101e1e04: str          r3, [sp, #8]
101e1e06: movs         r3, #3
101e1e08: movs         r2, #4
101e1e0a: movs         r1, #1
101e1e0c: str          r3, [sp]
101e1e0e: str          r6, [sp, #0x18]
101e1e10: str.w        sb, [sp, #0x10]
101e1e14: str.w        r8, [sp, #0xc]
101e1e18: str.w        r8, [sp, #4]
101e1e1c: bl           #0x100a6ed8
101e1e20: mov          r0, r6
101e1e22: cbz          r5, #0x101e1e30
101e1e24: ldrb.w       r3, [r5, #0x28]
101e1e28: cbz          r3, #0x101e1e30
101e1e2a: ldr          r3, [r5, #0x10]
101e1e2c: subs         r3, r3, #1
101e1e2e: str          r3, [r5, #0x10]
101e1e30: add          sp, #0x28
101e1e32: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
