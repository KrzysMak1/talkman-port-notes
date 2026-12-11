101e3bd8: push.w       {r4, r5, fp, lr}
101e3bdc: add.w        fp, sp, #8
101e3be0: mov          r4, r0
101e3be2: adds         r0, #0x20
101e3be4: mov.w        r2, #0x308
101e3be8: mov          r5, r1
101e3bea: bl           #0x102453ec
101e3bee: ldr          r1, [r4, #8]
101e3bf0: movs         r0, #1
101e3bf2: strb.w       r0, [r4, #0x328]
101e3bf6: ldr          r2, [r1, #0x18]
101e3bf8: ldr          r3, [r5, #0x10]
101e3bfa: str.w        r3, [r2, #0x80]
101e3bfe: ldr          r3, [r1, #0xc]
101e3c00: cbnz         r3, #0x101e3c08
101e3c02: ldr          r0, [pc, #0x34] ; 0xfffffefe
101e3c04: pop.w        {r4, r5, fp, pc}
101e3c08: cmp          r3, #1
101e3c0a: bne          #0x101e3c1a
101e3c0c: ldr          r0, [r1, #4]
101e3c0e: mov          r1, r5
101e3c10: bl           #0x101abf24
101e3c14: cbz          r0, #0x101e3c30
101e3c16: pop.w        {r4, r5, fp, pc}
101e3c1a: ldr          r2, [r1, #8]
101e3c1c: ldrb         r3, [r5, #0x14]
101e3c1e: strb.w       r3, [r2, #0x28]
101e3c22: ldr          r3, [r5]
101e3c24: str          r3, [r2, #0x1c]
101e3c26: ldr          r3, [r5, #4]
101e3c28: str          r3, [r2, #0x20]
101e3c2a: ldr          r3, [r5, #8]
101e3c2c: str          r0, [r2, #0x2c]
101e3c2e: str          r3, [r2, #0x24]
101e3c30: movs         r0, #0
101e3c32: pop.w        {r4, r5, fp, pc}
