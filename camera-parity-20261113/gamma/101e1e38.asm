101e1e38: push.w       {r4, r5, fp, lr}
101e1e3c: add.w        fp, sp, #8
101e1e40: ldr.w        r3, [r0, #0x114]
101e1e44: mov          r5, r1
101e1e46: ldr          r4, [r3, #4]
101e1e48: ldr          r3, [r4, #0x14]
101e1e4a: cbz          r3, #0x101e1e70
101e1e4c: cbz          r3, #0x101e1e6a
101e1e4e: mov          r0, r3
101e1e50: ldr          r3, [r3]
101e1e52: movs         r1, #0
101e1e54: ldr.w        r3, [r3, #0x80]
101e1e58: blx          r3
101e1e5a: ldr          r0, [r4, #0x14]
101e1e5c: cbz          r0, #0x101e1e6a
101e1e5e: movw         r3, #0x6010
101e1e62: movt         r3, #0x1024
101e1e66: ldr          r3, [r3]
101e1e68: blx          r3
101e1e6a: movs         r3, #0
101e1e6c: str          r3, [r4, #0x14]
101e1e6e: str          r3, [r4, #0x14]
101e1e70: ldr          r3, [r5]
101e1e72: mov          r0, r5
101e1e74: ldr          r3, [r3, #0x38]
101e1e76: blx          r3
101e1e78: str          r0, [r4, #0x14]
101e1e7a: movs         r0, #0
101e1e7c: pop.w        {r4, r5, fp, pc}
