10050c48: push.w       {r4, r5, fp, lr}
10050c4c: add.w        fp, sp, #8
10050c50: mov          r4, r1
10050c52: mov          r5, r0
10050c54: bl           #0x10050ba8
10050c58: tst.w        r4, #1
10050c5c: mov          r0, r5
10050c5e: beq          #0x10050c6a
10050c60: bl           #0x1020e308
10050c64: mov          r0, r5
10050c66: pop.w        {r4, r5, fp, pc}
10050c6a: pop.w        {r4, r5, fp, pc}
