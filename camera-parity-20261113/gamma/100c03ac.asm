100c03ac: push         {r0, r1, r2, r3}
100c03ae: push.w       {r1, r2, r3, r4, fp, lr}
100c03b2: add.w        fp, sp, #0x10
100c03b6: ldr          r4, [r0, #4]
100c03b8: ldr          r1, [sp, #0x28]
100c03ba: mov          r0, r4
100c03bc: ldr          r4, [r4]
100c03be: str          r1, [sp]
100c03c0: add          r1, sp, #0x1c
100c03c2: ldr.w        r4, [r4, #0xac]
100c03c6: blx          r4
100c03c8: pop.w        {r1, r2, r3, r4, fp}
100c03cc: ldr          pc, [sp], #0x14
