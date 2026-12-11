101e3680: push         {r0, r1, r2, r3}
101e3682: push.w       {r3, r4, r5, r6, fp, lr}
101e3686: add.w        fp, sp, #0x10
101e368a: ldr          r4, [r0, #8]
101e368c: mov          r5, r3
101e368e: mov          r6, r2
101e3690: cbnz         r4, #0x101e369c
101e3692: ldr          r0, [pc, #0x3c] ; 0xfffffefe
101e3694: pop.w        {r3, r4, r5, r6, fp}
101e3698: ldr          pc, [sp], #0x14
101e369c: movs         r3, #0
101e369e: str          r3, [sp]
101e36a0: ldr          r3, [r4, #0x14]
101e36a2: mov          r2, sp
101e36a4: add          r1, sp, #0x1c
101e36a6: ldr          r3, [r3, #0xc]
101e36a8: add.w        r0, r4, #0x14
101e36ac: blx          r3
101e36ae: cbnz         r0, #0x101e36bc
101e36b0: mvn          r0, #0x106
101e36b4: pop.w        {r3, r4, r5, r6, fp}
101e36b8: ldr          pc, [sp], #0x14
101e36bc: ldr          r0, [sp]
101e36be: mov          r2, r5
101e36c0: mov          r1, r6
101e36c2: bl           #0x101eb7a8
101e36c6: pop.w        {r3, r4, r5, r6, fp}
101e36ca: ldr          pc, [sp], #0x14
