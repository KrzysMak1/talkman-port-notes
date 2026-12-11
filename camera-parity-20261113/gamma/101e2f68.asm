101e2f68: push.w       {r4, r5, r6, r7, r8, fp, lr}
101e2f6c: add.w        fp, sp, #0x14
101e2f70: sub          sp, #0x1c
101e2f72: mov          r6, r0
101e2f74: ldr          r5, [r6, #0x34]
101e2f76: movs         r4, #0
101e2f78: mov          r7, r2
101e2f7a: mov          r8, r1
101e2f7c: cbz          r5, #0x101e2f96
101e2f7e: movs         r1, #1
101e2f80: mov          r0, r5
101e2f82: bl           #0x100a7ef8
101e2f86: cbz          r0, #0x101e2f96
101e2f88: ldrb.w       r3, [r5, #0x28]
101e2f8c: mov          r4, r5
101e2f8e: cbz          r3, #0x101e2f96
101e2f90: ldr          r3, [r5, #0x10]
101e2f92: adds         r3, r3, #1
101e2f94: str          r3, [r5, #0x10]
101e2f96: ldr          r0, [r6, #0x34]
101e2f98: strd         r8, r7, [r6, #0xf8]
101e2f9c: cbz          r0, #0x101e2fc0
101e2f9e: ldrb.w       r3, [r0, #0x28]
101e2fa2: cbz          r3, #0x101e2fc0
101e2fa4: movs         r3, #0
101e2fa6: str          r3, [sp, #0x14]
101e2fa8: movs         r3, #2
101e2faa: str          r3, [sp, #0x10]
101e2fac: str          r3, [sp, #8]
101e2fae: str          r3, [sp]
101e2fb0: movs         r3, #3
101e2fb2: movs         r2, #0xd
101e2fb4: movs         r1, #1
101e2fb6: str          r7, [sp, #0xc]
101e2fb8: str.w        r8, [sp, #4]
101e2fbc: bl           #0x100a6ed8
101e2fc0: cbz          r4, #0x101e2fd6
101e2fc2: ldrb.w       r3, [r4, #0x28]
101e2fc6: cbz          r3, #0x101e2fce
101e2fc8: ldr          r3, [r4, #0x10]
101e2fca: subs         r3, r3, #1
101e2fcc: str          r3, [r4, #0x10]
101e2fce: movs         r0, #0
101e2fd0: add          sp, #0x1c
101e2fd2: pop.w        {r4, r5, r6, r7, r8, fp, pc}
101e2fd6: movs         r0, #0
101e2fd8: add          sp, #0x1c
101e2fda: pop.w        {r4, r5, r6, r7, r8, fp, pc}
