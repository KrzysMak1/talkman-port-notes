0048b41c: push.w       {r4, r5, fp, lr}
0048b420: add.w        fp, sp, #8
0048b424: mov          r4, r0
0048b426: ldr          r0, [r4, #4]
0048b428: movw         r3, #0xa0e4
0048b42c: movt         r3, #0x5e
0048b430: str          r3, [r4]
0048b432: cbz          r0, #0x48b44a
0048b434: bl           #0x4b5a90
0048b438: ldr          r0, [r4, #4]
0048b43a: cbz          r0, #0x48b44a
0048b43c: movw         r3, #0x2148
0048b440: movt         r3, #0x5a
0048b444: ldr          r1, [pc, #0x58] ; literal 0x7370694e
0048b446: ldr          r3, [r3]
0048b448: blx          r3
0048b44a: ldr          r3, [r4, #0xc]
0048b44c: movs         r5, #0
0048b44e: str          r5, [r4, #4]
0048b450: cbz          r3, #0x48b46e
0048b452: mov          r0, r3
0048b454: ldr          r3, [r3]
0048b456: movs         r1, #0
0048b458: ldr          r3, [r3]
0048b45a: blx          r3
0048b45c: ldr          r0, [r4, #0xc]
0048b45e: cbz          r0, #0x48b46e
0048b460: movw         r3, #0x2148
0048b464: movt         r3, #0x5a
0048b468: ldr          r1, [pc, #0x34] ; literal 0x7370694e
0048b46a: ldr          r3, [r3]
0048b46c: blx          r3
0048b46e: ldr          r3, [r4, #8]
0048b470: str          r5, [r4, #0xc]
0048b472: cbz          r3, #0x48b490
0048b474: mov          r0, r3
0048b476: ldr          r3, [r3]
0048b478: movs         r1, #0
0048b47a: ldr          r3, [r3]
0048b47c: blx          r3
0048b47e: ldr          r0, [r4, #8]
0048b480: cbz          r0, #0x48b490
0048b482: movw         r3, #0x2148
0048b486: movt         r3, #0x5a
0048b48a: ldr          r1, [pc, #0x14] ; literal 0x7370694e
0048b48c: ldr          r3, [r3]
0048b48e: blx          r3
0048b490: movw         r3, #0x8768
0048b494: movt         r3, #0x5e
0048b498: str          r5, [r4, #8]
0048b49a: str          r3, [r4, #0x68]
0048b49c: pop.w        {r4, r5, fp, pc}
