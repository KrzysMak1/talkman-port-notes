100c038c: push         {r0, r1, r2, r3}
100c038e: push.w       {r3, r4, fp, lr}
100c0392: add.w        fp, sp, #8
100c0396: ldr          r4, [r0, #4]
100c0398: add          r1, sp, #0x14
100c039a: mov          r0, r4
100c039c: ldr          r4, [r4]
100c039e: ldr.w        r4, [r4, #0xa8]
100c03a2: blx          r4
100c03a4: pop.w        {r3, r4, fp}
100c03a8: ldr          pc, [sp], #0x14
