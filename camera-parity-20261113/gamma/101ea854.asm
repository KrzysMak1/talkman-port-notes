101ea854: push.w       {r4, r5, fp, lr}
101ea858: add.w        fp, sp, #8
101ea85c: movw         r3, #0xc52c
101ea860: movt         r3, #0x102e
101ea864: mov          r5, r0
101ea866: mov          r4, r1
101ea868: str          r3, [r5]
101ea86a: bl           #0x101eb3f4
101ea86e: tst.w        r4, #1
101ea872: mov          r0, r5
101ea874: beq          #0x101ea880
101ea876: bl           #0x1020e308
101ea87a: mov          r0, r5
101ea87c: pop.w        {r4, r5, fp, pc}
101ea880: pop.w        {r4, r5, fp, pc}
