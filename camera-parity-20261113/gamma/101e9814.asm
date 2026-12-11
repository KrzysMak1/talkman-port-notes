101e9814: push.w       {r4, r5, fp, lr}
101e9818: add.w        fp, sp, #8
101e981c: movw         r3, #0xc4e4
101e9820: movt         r3, #0x102e
101e9824: mov          r5, r0
101e9826: mov          r4, r1
101e9828: str          r3, [r5]
101e982a: bl           #0x101eb3f4
101e982e: tst.w        r4, #1
101e9832: mov          r0, r5
101e9834: beq          #0x101e9840
101e9836: bl           #0x1020e308
101e983a: mov          r0, r5
101e983c: pop.w        {r4, r5, fp, pc}
101e9840: pop.w        {r4, r5, fp, pc}
