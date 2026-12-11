101eb47c: push.w       {r4, r5, r6, r7, fp, lr}
101eb480: add.w        fp, sp, #0x10
101eb484: mov          r4, r0
101eb486: ldr          r3, [r4, #0x10]
101eb488: cbz          r3, #0x101eb50a
101eb48a: mov          r0, r3
101eb48c: ldr          r3, [r3]
101eb48e: movs         r5, #0
101eb490: ldr          r3, [r3]
101eb492: blx          r3
101eb494: movs         r7, #0
101eb496: cbz          r0, #0x101eb4fa
101eb498: movw         r6, #0x6010
101eb49c: movt         r6, #0x1024
101eb4a0: ldr          r3, [r4, #0x10]
101eb4a2: mov          r1, r5
101eb4a4: mov          r0, r3
101eb4a6: ldr          r3, [r3]
101eb4a8: ldr          r3, [r3, #0x1c]
101eb4aa: blx          r3
101eb4ac: ldr          r3, [r0]
101eb4ae: cbz          r3, #0x101eb4dc
101eb4b0: ldr          r2, [r4, #0x10]
101eb4b2: mov          r1, r5
101eb4b4: ldr          r3, [r2]
101eb4b6: mov          r0, r2
101eb4b8: ldr          r2, [r3, #0x1c]
101eb4ba: blx          r2
101eb4bc: ldr          r3, [r0]
101eb4be: movs         r1, #0
101eb4c0: mov          r0, r3
101eb4c2: ldr          r3, [r3]
101eb4c4: ldr          r2, [r3, #4]
101eb4c6: blx          r2
101eb4c8: ldr          r3, [r4, #0x10]
101eb4ca: mov          r1, r5
101eb4cc: mov          r0, r3
101eb4ce: ldr          r3, [r3]
101eb4d0: ldr          r2, [r3, #0x1c]
101eb4d2: blx          r2
101eb4d4: ldr          r0, [r0]
101eb4d6: cbz          r0, #0x101eb4dc
101eb4d8: ldr          r3, [r6]
101eb4da: blx          r3
101eb4dc: ldr          r3, [r4, #0x10]
101eb4de: mov          r1, r5
101eb4e0: mov          r0, r3
101eb4e2: ldr          r3, [r3]
101eb4e4: ldr          r2, [r3, #0x1c]
101eb4e6: blx          r2
101eb4e8: str          r7, [r0]
101eb4ea: ldr          r3, [r4, #0x10]
101eb4ec: adds         r5, r5, #1
101eb4ee: mov          r0, r3
101eb4f0: ldr          r3, [r3]
101eb4f2: ldr          r2, [r3]
101eb4f4: blx          r2
101eb4f6: cmp          r5, r0
101eb4f8: blo          #0x101eb4a0
101eb4fa: ldr          r3, [r4, #0x10]
101eb4fc: mov          r0, r3
101eb4fe: ldr          r3, [r3]
101eb500: ldr          r3, [r3, #0x40]
101eb502: blx          r3
101eb504: str          r7, [r4, #0x14]
101eb506: pop.w        {r4, r5, r6, r7, fp, pc}
101eb50a: movs         r3, #0
101eb50c: str          r3, [r4, #0x14]
101eb50e: pop.w        {r4, r5, r6, r7, fp, pc}
