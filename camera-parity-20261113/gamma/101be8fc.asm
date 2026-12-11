101be8fc: push.w       {fp, lr}
101be900: mov          fp, sp
101be902: mov          r3, r0
101be904: cbz          r3, #0x101be912
101be906: ldr          r3, [r3]
101be908: ldr          r3, [r3]
101be90a: blx          r3
101be90c: movs         r0, #0
101be90e: pop.w        {fp, pc}
101be912: movs         r0, #0
101be914: pop.w        {fp, pc}
