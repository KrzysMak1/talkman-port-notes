004d4d94: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
004d4d98: add.w        fp, sp, #0x18
004d4d9c: sub          sp, #0x18
004d4d9e: movw         r4, #0x2030
004d4da2: movt         r4, #0x5a
004d4da6: mov          r7, r2
004d4da8: ldr          r2, [pc, #0x6c] ; literal 0x7370694e
004d4daa: ldr          r4, [r4]
004d4dac: mov          r8, r1
004d4dae: mov          sb, r0
004d4db0: mov.w        r1, #0x140
004d4db4: mov.w        r0, #0x200
004d4db8: mov          r6, r3
004d4dba: blx          r4
004d4dbc: cbz          r0, #0x4d4dfe
004d4dbe: bl           #0x4d4e1c
004d4dc2: mov          r5, r0
004d4dc4: cbz          r5, #0x4d4e00
004d4dc6: ldr          r3, [sp, #0x3c]
004d4dc8: ldr          r4, [sp, #0x44]
004d4dca: mov          r2, r8
004d4dcc: str          r3, [sp, #8]
004d4dce: ldr          r3, [sp, #0x38]
004d4dd0: str          r4, [sp, #0x10]
004d4dd2: ldr          r4, [sp, #0x40]
004d4dd4: str          r3, [sp, #4]
004d4dd6: mov          r3, r7
004d4dd8: mov          r1, sb
004d4dda: str          r4, [sp, #0xc]
004d4ddc: str          r6, [sp]
004d4dde: bl           #0x4d4f3c
004d4de2: cbz          r0, #0x4d4e00
004d4de4: ldr          r3, [r5]
004d4de6: movs         r1, #0
004d4de8: mov          r0, r5
004d4dea: ldr          r3, [r3]
004d4dec: blx          r3
004d4dee: movw         r3, #0x2148
004d4df2: movt         r3, #0x5a
004d4df6: ldr          r1, [pc, #0x20] ; literal 0x7370694e
004d4df8: mov          r0, r5
004d4dfa: ldr          r3, [r3]
004d4dfc: blx          r3
004d4dfe: movs         r5, #0
004d4e00: movw         r0, #0xa38
004d4e04: movt         r0, #0x58
004d4e08: mov          r1, r5
004d4e0a: bl           #0x442b80
004d4e0e: mov          r0, r5
004d4e10: add          sp, #0x18
004d4e12: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
