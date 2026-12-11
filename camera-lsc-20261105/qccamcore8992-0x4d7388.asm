004d7388: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
004d738c: add.w        fp, sp, #0x20
004d7390: movw         r4, #0x2030
004d7394: movt         r4, #0x5a
004d7398: mov          r7, r2
004d739a: ldr          r2, [pc, #0x60]
004d739c: ldr          r4, [r4]
004d739e: mov          r8, r1
004d73a0: mov          sb, r0
004d73a2: mov.w        r1, #0x24c
004d73a6: mov.w        r0, #0x200
004d73aa: mov          r6, r3
004d73ac: blx          r4
004d73ae: cbz          r0, #0x4d73e4
004d73b0: bl           #0x4d7400
004d73b4: mov          r5, r0
004d73b6: cbz          r5, #0x4d73e6
004d73b8: ldr          r4, [sp, #0x28]
004d73ba: mov          r3, r7
004d73bc: mov          r2, r8
004d73be: mov          r1, sb
004d73c0: str          r4, [sp, #4]
004d73c2: str          r6, [sp]
004d73c4: bl           #0x4d77bc
004d73c8: cbz          r0, #0x4d73e6
004d73ca: ldr          r3, [r5]
004d73cc: movs         r1, #0
004d73ce: mov          r0, r5
004d73d0: ldr          r3, [r3]
004d73d2: blx          r3
004d73d4: movw         r3, #0x2148
004d73d8: movt         r3, #0x5a
004d73dc: ldr          r1, [pc, #0x1c]
004d73de: mov          r0, r5
004d73e0: ldr          r3, [r3]
004d73e2: blx          r3
004d73e4: movs         r5, #0
004d73e6: movw         r0, #0xcb0
004d73ea: movt         r0, #0x58
004d73ee: mov          r1, r5
004d73f0: bl           #0x442b80
004d73f4: mov          r0, r5
004d73f6: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
