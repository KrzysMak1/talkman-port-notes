101e2dc8: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
101e2dcc: add.w        fp, sp, #0x18
101e2dd0: mov          r5, r0
101e2dd2: ldr.w        r0, [r0, #0x13c]
101e2dd6: mov          r4, r1
101e2dd8: cbz          r0, #0x101e2de6
101e2dda: movw         r3, #0x6010
101e2dde: movt         r3, #0x1024
101e2de2: ldr          r3, [r3]
101e2de4: blx          r3
101e2de6: mov.w        r8, #0
101e2dea: str.w        r8, [r5, #0x13c]
101e2dee: cbnz         r4, #0x101e2df6
101e2df0: movs         r0, #0
101e2df2: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101e2df6: mov          r0, r4
101e2df8: bl           #0x102454ac
101e2dfc: mov          r6, r0
101e2dfe: cmp          r6, #0
101e2e00: beq          #0x101e2df0
101e2e02: adds         r7, r6, #1
101e2e04: mov.w        r0, #0
101e2e08: beq          #0x101e2e18
101e2e0a: movw         r3, #0x60e0
101e2e0e: movt         r3, #0x1024
101e2e12: mov          r0, r7
101e2e14: ldr          r3, [r3]
101e2e16: blx          r3
101e2e18: mov          r2, r4
101e2e1a: movw         r4, #0x60c4
101e2e1e: movt         r4, #0x1024
101e2e22: mov          r3, r6
101e2e24: mov          r1, r7
101e2e26: ldr          r4, [r4]
101e2e28: str.w        r0, [r5, #0x13c]
101e2e2c: blx          r4
101e2e2e: ldr.w        r3, [r5, #0x13c]
101e2e32: movs         r0, #0
101e2e34: strb.w       r8, [r3, r6]
101e2e38: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
