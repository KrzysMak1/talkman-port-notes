0048bf5c: push.w       {r4, r5, fp, lr}
0048bf60: add.w        fp, sp, #8
0048bf64: mov          r4, r1
0048bf66: mov          r5, r0
0048bf68: bl           #0x48beb4
0048bf6c: tst.w        r4, #1
0048bf70: mov          r0, r5
0048bf72: beq          #0x48bf7e
0048bf74: bl           #0x402260
0048bf78: mov          r0, r5
0048bf7a: pop.w        {r4, r5, fp, pc}
0048bf7e: pop.w        {r4, r5, fp, pc}
