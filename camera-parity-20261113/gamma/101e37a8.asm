101e37a8: push.w       {r3, r4, r5, r6, fp, lr}
101e37ac: add.w        fp, sp, #0x10
101e37b0: movw         r3, #0x60e0
101e37b4: movt         r3, #0x1024
101e37b8: mov          r5, r0
101e37ba: movs         r0, #8
101e37bc: ldr          r3, [r3]
101e37be: blx          r3
101e37c0: mov          r4, r0
101e37c2: cbz          r4, #0x101e3802
101e37c4: movw         r3, #0xbe2c
101e37c8: movt         r3, #0x102e
101e37cc: adds         r0, r4, #4
101e37ce: str          r3, [r4]
101e37d0: movs         r3, #0
101e37d2: str          r3, [r4, #4]
101e37d4: bl           #0x101ebd00
101e37d8: mov          r6, r0
101e37da: cbz          r6, #0x101e37fa
101e37dc: ldr          r3, [r4]
101e37de: movs         r1, #0
101e37e0: mov          r0, r4
101e37e2: ldr          r3, [r3, #8]
101e37e4: blx          r3
101e37e6: movw         r3, #0x6010
101e37ea: movt         r3, #0x1024
101e37ee: mov          r0, r4
101e37f0: ldr          r3, [r3]
101e37f2: blx          r3
101e37f4: mov          r0, r6
101e37f6: pop.w        {r3, r4, r5, r6, fp, pc}
101e37fa: str          r4, [r5]
101e37fc: movs         r0, #0
101e37fe: pop.w        {r3, r4, r5, r6, fp, pc}
101e3802: mvn          r0, #0x102
101e3806: pop.w        {r3, r4, r5, r6, fp, pc}
