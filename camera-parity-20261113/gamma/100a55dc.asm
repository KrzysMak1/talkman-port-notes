100a55dc: push.w       {r3, r4, fp, lr}
100a55e0: add.w        fp, sp, #8
100a55e4: mov          r4, r0
100a55e6: ldr          r3, [r4]
100a55e8: cbz          r3, #0x100a5604
100a55ea: mov          r0, r3
100a55ec: ldr          r3, [r3]
100a55ee: movs         r1, #0
100a55f0: ldr          r3, [r3]
100a55f2: blx          r3
100a55f4: ldr          r0, [r4]
100a55f6: cbz          r0, #0x100a5604
100a55f8: movw         r3, #0x6010
100a55fc: movt         r3, #0x1024
100a5600: ldr          r3, [r3]
100a5602: blx          r3
100a5604: movs         r3, #0
100a5606: str          r3, [r4]
100a5608: pop.w        {r3, r4, fp, pc}
