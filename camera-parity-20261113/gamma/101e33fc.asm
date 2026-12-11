101e33fc: push.w       {r4, r5, fp, lr}
101e3400: add.w        fp, sp, #8
101e3404: movw         r3, #0x60e0
101e3408: movt         r3, #0x1024
101e340c: mov          r5, r0
101e340e: movs         r0, #0xc
101e3410: ldr          r3, [r3]
101e3412: blx          r3
101e3414: mov          r4, r0
101e3416: cbz          r4, #0x101e3460
101e3418: movw         r3, #0xbe14
101e341c: movt         r3, #0x102e
101e3420: str          r3, [r4]
101e3422: movs         r3, #0
101e3424: strd         r3, r3, [r4, #4]
101e3428: cbz          r3, #0x101e342e
101e342a: ldr          r5, [pc, #0x3c] ; 0xfffffefe
101e342c: b            #0x101e343a
101e342e: bl           #0x100a836c
101e3432: str          r0, [r4, #8]
101e3434: cbnz         r0, #0x101e3458
101e3436: mvn          r5, #0x102
101e343a: ldr          r3, [r4]
101e343c: movs         r1, #0
101e343e: mov          r0, r4
101e3440: ldr          r3, [r3, #0x14]
101e3442: blx          r3
101e3444: movw         r3, #0x6010
101e3448: movt         r3, #0x1024
101e344c: mov          r0, r4
101e344e: ldr          r3, [r3]
101e3450: blx          r3
101e3452: mov          r0, r5
101e3454: pop.w        {r4, r5, fp, pc}
101e3458: str          r4, [r5]
101e345a: movs         r0, #0
101e345c: pop.w        {r4, r5, fp, pc}
101e3460: mvn          r0, #0x102
101e3464: pop.w        {r4, r5, fp, pc}
