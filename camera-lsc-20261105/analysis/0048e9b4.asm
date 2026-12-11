0048e9b4: push.w       {r4, r5, fp, lr}
0048e9b8: add.w        fp, sp, #8
0048e9bc: mov          r4, r1
0048e9be: mov          r5, r0
0048e9c0: bl           #0x48e90c
0048e9c4: tst.w        r4, #1
0048e9c8: mov          r0, r5
0048e9ca: beq          #0x48e9d6
0048e9cc: bl           #0x402260
0048e9d0: mov          r0, r5
0048e9d2: pop.w        {r4, r5, fp, pc}
0048e9d6: pop.w        {r4, r5, fp, pc}
