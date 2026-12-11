100c98d0: push.w       {r4, r5, r6, fp, lr}
100c98d4: add.w        fp, sp, #0xc
100c98d8: sub          sp, #0x14
100c98da: mov          r4, r1
100c98dc: mov          r5, r0
100c98de: cbnz         r4, #0x100c98e8
100c98e0: ldr          r0, [pc, #0x78] ; 0xfffffefa
100c98e2: add          sp, #0x14
100c98e4: pop.w        {r4, r5, r6, fp, pc}
100c98e8: movw         r3, #0x60e0
100c98ec: movt         r3, #0x1024
100c98f0: movs         r0, #4
100c98f2: ldr          r3, [r3]
100c98f4: blx          r3
100c98f6: str          r0, [r5]
100c98f8: cbnz         r0, #0x100c9904
100c98fa: mvn          r0, #0x102
100c98fe: add          sp, #0x14
100c9900: pop.w        {r4, r5, r6, fp, pc}
100c9904: movs         r3, #0
100c9906: str          r3, [r0]
100c9908: mov          r0, r4
100c990a: movw         r4, #0x611c
100c990e: movt         r4, #0x1024
100c9912: movs         r3, #0x80
100c9914: str          r3, [sp, #4]
100c9916: ldr          r4, [r4]
100c9918: movs         r3, #3
100c991a: movs         r6, #0
100c991c: str          r3, [sp]
100c991e: movs         r3, #0
100c9920: movs         r2, #0
100c9922: mov.w        r1, #-0x80000000
100c9926: str          r6, [sp, #8]
100c9928: blx          r4
100c992a: ldr          r3, [r5]
100c992c: str          r0, [r3]
100c992e: ldr          r0, [r5]
100c9930: ldr          r3, [r0]
100c9932: cmp.w        r3, #-1
100c9936: bne          #0x100c9952
100c9938: cbz          r0, #0x100c9946
100c993a: movw         r3, #0x6010
100c993e: movt         r3, #0x1024
100c9942: ldr          r3, [r3]
100c9944: blx          r3
100c9946: str          r6, [r5]
100c9948: mvn          r0, #0x104
100c994c: add          sp, #0x14
100c994e: pop.w        {r4, r5, r6, fp, pc}
100c9952: movs         r0, #0
100c9954: add          sp, #0x14
100c9956: pop.w        {r4, r5, r6, fp, pc}
