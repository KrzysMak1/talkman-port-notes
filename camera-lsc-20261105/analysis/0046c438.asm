0046c438: push.w       {fp, lr}
0046c43c: mov          fp, sp
0046c43e: movw         r3, #0x2030
0046c442: movt         r3, #0x5a
0046c446: ldr          r2, [pc, #0x24] ; literal 0x7370694e
0046c448: movs         r1, #8
0046c44a: ldr          r3, [r3]
0046c44c: mov.w        r0, #0x200
0046c450: blx          r3
0046c452: cbz          r0, #0x46c466
0046c454: movs         r3, #0
0046c456: str          r3, [r0, #4]
0046c458: movw         r3, #0x9a70
0046c45c: movt         r3, #0x5e
0046c460: str          r3, [r0]
0046c462: pop.w        {fp, pc}
0046c466: movs         r0, #0
0046c468: pop.w        {fp, pc}
