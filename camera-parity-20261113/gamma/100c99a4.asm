100c99a4: push.w       {r0, r1, r2, r3, r4, r5, fp, lr}
100c99a8: add.w        fp, sp, #0x18
100c99ac: ldr          r4, [r0]
100c99ae: mov          r5, r3
100c99b0: cbz          r4, #0x100c99f0
100c99b2: ldr          r0, [r4]
100c99b4: cbz          r0, #0x100c99f0
100c99b6: cbnz         r1, #0x100c99c0
100c99b8: ldr          r0, [pc, #0x3c] ; 0xfffffefa
100c99ba: add          sp, #0x10
100c99bc: pop.w        {r4, r5, fp, pc}
100c99c0: movs         r3, #0
100c99c2: str          r3, [sp, #8]
100c99c4: ldr          r0, [r4]
100c99c6: movw         r4, #0x6124
100c99ca: movt         r4, #0x1024
100c99ce: str          r3, [sp]
100c99d0: add          r3, sp, #8
100c99d2: ldr          r4, [r4]
100c99d4: blx          r4
100c99d6: cmp          r0, #1
100c99d8: bne          #0x100c99e6
100c99da: ldr          r3, [sp, #8]
100c99dc: movs         r0, #0
100c99de: str          r3, [r5]
100c99e0: add          sp, #0x10
100c99e2: pop.w        {r4, r5, fp, pc}
100c99e6: mvn          r0, #0x104
100c99ea: add          sp, #0x10
100c99ec: pop.w        {r4, r5, fp, pc}
100c99f0: ldr          r0, [pc, #4] ; 0xfffffefa
100c99f2: add          sp, #0x10
100c99f4: pop.w        {r4, r5, fp, pc}
