0048e878: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
0048e87c: add.w        fp, sp, #0x18
0048e880: movw         r3, #0x2030
0048e884: movt         r3, #0x5a
0048e888: mov          r4, r2
0048e88a: ldr          r2, [pc, #0x7c]
0048e88c: ldr          r3, [r3]
0048e88e: mov          r6, r1
0048e890: mov          r7, r0
0048e892: mov.w        r1, #0x1a80
0048e896: mov.w        r0, #0x200
0048e89a: blx          r3
0048e89c: cbz          r0, #0x48e8f2
0048e89e: bl           #0x48ea2c
0048e8a2: mov          r5, r0
0048e8a4: cbz          r5, #0x48e8f4
0048e8a6: mov          r3, r6
0048e8a8: mov          r2, r7
0048e8aa: add.w        r1, r0, #8
0048e8ae: str          r4, [sp]
0048e8b0: bl           #0x48ec0c
0048e8b4: mov          r4, r0
0048e8b6: addw         r0, r5, #0xc18
0048e8ba: add.w        r1, r5, #8
0048e8be: bl           #0x43f8fc
0048e8c2: movw         r3, #0x1828
0048e8c6: mov          r2, r0
0048e8c8: adds         r0, r5, r3
0048e8ca: add.w        r1, r5, #0x10
0048e8ce: bl           #0x41dc74
0048e8d2: orrs.w       r3, r2, r4
0048e8d6: beq          #0x48e8f4
0048e8d8: ldr          r3, [r5]
0048e8da: movs         r1, #0
0048e8dc: mov          r0, r5
0048e8de: ldr          r3, [r3]
0048e8e0: blx          r3
0048e8e2: movw         r3, #0x2148
0048e8e6: movt         r3, #0x5a
0048e8ea: ldr          r1, [pc, #0x1c]
0048e8ec: mov          r0, r5
0048e8ee: ldr          r3, [r3]
0048e8f0: blx          r3
0048e8f2: movs         r5, #0
0048e8f4: movw         r0, #0xe90c
0048e8f8: movt         r0, #0x57
0048e8fc: mov          r1, r5
0048e8fe: bl           #0x442b80
0048e902: mov          r0, r5
0048e904: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
