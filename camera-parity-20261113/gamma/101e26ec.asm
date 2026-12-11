101e26ec: push.w       {r3, r4, fp, lr}
101e26f0: add.w        fp, sp, #8
101e26f4: movw         r3, #0x9c9c
101e26f8: movt         r3, #0x102e
101e26fc: mov          r4, r0
101e26fe: tst.w        r1, #1
101e2702: str          r3, [r4]
101e2704: beq          #0x101e2710
101e2706: bl           #0x1020e308
101e270a: mov          r0, r4
101e270c: pop.w        {r3, r4, fp, pc}
101e2710: pop.w        {r3, r4, fp, pc}
