10071f48: push.w       {r3, r4, fp, lr}
10071f4c: add.w        fp, sp, #8
10071f50: movw         r3, #0x60e0
10071f54: movt         r3, #0x1024
10071f58: movs         r0, #8
10071f5a: ldr          r3, [r3]
10071f5c: blx          r3
10071f5e: mov          r4, r0
10071f60: cbz          r4, #0x10071f90
10071f62: movw         r3, #0x26cc
10071f66: movt         r3, #0x102d
10071f6a: str          r3, [r4]
10071f6c: movs         r3, #0
10071f6e: str          r3, [r4, #4]
10071f70: bl           #0x100890f0
10071f74: str          r0, [r4, #4]
10071f76: cbnz         r0, #0x10071f92
10071f78: ldr          r3, [r4]
10071f7a: movs         r1, #0
10071f7c: mov          r0, r4
10071f7e: ldr          r3, [r3]
10071f80: blx          r3
10071f82: movw         r3, #0x6010
10071f86: movt         r3, #0x1024
10071f8a: mov          r0, r4
10071f8c: ldr          r3, [r3]
10071f8e: blx          r3
10071f90: movs         r4, #0
10071f92: movw         r0, #0x2698
10071f96: movt         r0, #0x102d
10071f9a: mov          r1, r4
10071f9c: bl           #0x1003fda0
10071fa0: mov          r0, r4
10071fa2: pop.w        {r3, r4, fp, pc}
