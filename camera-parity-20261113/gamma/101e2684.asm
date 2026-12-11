101e2684: push.w       {r1, r2, r3, r4, fp, lr}
101e2688: add.w        fp, sp, #0x10
101e268c: ldr.w        r2, [r0, #0x120]
101e2690: mov          r4, r1
101e2692: cbnz         r2, #0x101e269c
101e2694: mvn          r0, #0x104
101e2698: pop.w        {r1, r2, r3, r4, fp, pc}
101e269c: movw         r3, #0xfe9d
101e26a0: str          r3, [sp, #4]
101e26a2: ldr          r3, [r2, #4]
101e26a4: cbz          r3, #0x101e26ca
101e26a6: movs         r2, #0
101e26a8: str          r2, [sp]
101e26aa: add.w        r0, r3, #0x14
101e26ae: ldr          r3, [r3, #0x14]
101e26b0: mov          r2, sp
101e26b2: add          r1, sp, #4
101e26b4: ldr          r3, [r3, #0xc]
101e26b6: blx          r3
101e26b8: cmp          r0, #1
101e26ba: bne          #0x101e26ca
101e26bc: ldr          r3, [sp]
101e26be: cbz          r3, #0x101e26ca
101e26c0: ldr          r3, [r3, #0xc]
101e26c2: movs         r0, #0
101e26c4: str          r3, [r4]
101e26c6: pop.w        {r1, r2, r3, r4, fp, pc}
101e26ca: mvn          r0, #0x106
101e26ce: pop.w        {r1, r2, r3, r4, fp, pc}
