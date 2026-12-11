101e260c: push.w       {r2, r3, fp, lr}
101e2610: add.w        fp, sp, #8
101e2614: ldr          r3, [r0, #0x10]
101e2616: cbz          r3, #0x101e262e
101e2618: movs         r2, #0
101e261a: str          r2, [sp]
101e261c: mov          r0, r3
101e261e: ldr          r3, [r3]
101e2620: mov          r2, sp
101e2622: ldr          r3, [r3, #0x10]
101e2624: blx          r3
101e2626: cbnz         r0, #0x101e262e
101e2628: ldr          r0, [sp]
101e262a: pop.w        {r2, r3, fp, pc}
101e262e: movs         r0, #0
101e2630: pop.w        {r2, r3, fp, pc}
