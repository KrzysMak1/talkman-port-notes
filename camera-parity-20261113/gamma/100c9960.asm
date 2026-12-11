100c9960: push.w       {r3, r4, fp, lr}
100c9964: add.w        fp, sp, #8
100c9968: ldr          r3, [r0]
100c996a: mov          r4, r1
100c996c: cbz          r3, #0x100c9998
100c996e: ldr          r0, [r3]
100c9970: cbz          r0, #0x100c9998
100c9972: cbz          r4, #0x100c9998
100c9974: movw         r3, #0x6128
100c9978: movt         r3, #0x1024
100c997c: movs         r1, #0
100c997e: ldr          r3, [r3]
100c9980: blx          r3
100c9982: cmp.w        r0, #-1
100c9986: bne          #0x100c9990
100c9988: mvn          r0, #0x104
100c998c: pop.w        {r3, r4, fp, pc}
100c9990: str          r0, [r4]
100c9992: movs         r0, #0
100c9994: pop.w        {r3, r4, fp, pc}
100c9998: ldr          r0, [pc, #4] ; 0xfffffefa
100c999a: pop.w        {r3, r4, fp, pc}
