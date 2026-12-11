101ea1cc: push.w       {r4, r5, fp, lr}
101ea1d0: add.w        fp, sp, #8
101ea1d4: movw         r3, #0xc508
101ea1d8: movt         r3, #0x102e
101ea1dc: mov          r5, r0
101ea1de: mov          r4, r1
101ea1e0: str          r3, [r5]
101ea1e2: bl           #0x101eb3f4
101ea1e6: tst.w        r4, #1
101ea1ea: mov          r0, r5
101ea1ec: beq          #0x101ea1f8
101ea1ee: bl           #0x1020e308
101ea1f2: mov          r0, r5
101ea1f4: pop.w        {r4, r5, fp, pc}
101ea1f8: pop.w        {r4, r5, fp, pc}
