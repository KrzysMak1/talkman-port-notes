004dfcf8: push.w       {r4, r5, fp, lr}
004dfcfc: add.w        fp, sp, #8
004dfd00: movw         r3, #0xabbc
004dfd04: movt         r3, #0x5e
004dfd08: mov          r4, r0
004dfd0a: mov          r5, r1
004dfd0c: str          r3, [r4]
004dfd0e: ldr          r3, [r4, #0x38]
004dfd10: cbz          r3, #0x4dfd22
004dfd12: subs         r0, r3, #4
004dfd14: movw         r3, #0x2148
004dfd18: movt         r3, #0x5a
004dfd1c: ldr          r1, [pc, #0x28]
004dfd1e: ldr          r3, [r3]
004dfd20: blx          r3
004dfd22: movs         r3, #0
004dfd24: str          r3, [r4, #0x38]
004dfd26: movw         r3, #0x88f4
004dfd2a: movt         r3, #0x5e
004dfd2e: tst.w        r5, #1
004dfd32: mov          r0, r4
004dfd34: str          r3, [r4]
004dfd36: beq          #0x4dfd42
004dfd38: bl           #0x402260
004dfd3c: mov          r0, r4
004dfd3e: pop.w        {r4, r5, fp, pc}
004dfd42: pop.w        {r4, r5, fp, pc}
