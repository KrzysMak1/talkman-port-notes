0041ffd8: push.w       {r4, r5, fp, lr}
0041ffdc: add.w        fp, sp, #8
0041ffe0: mov          r4, r1
0041ffe2: mov          r5, r0
0041ffe4: bl           #0x41fffc
0041ffe8: tst.w        r4, #1
0041ffec: beq          #0x41fff4
0041ffee: mov          r0, r5
0041fff0: bl           #0x402260
0041fff4: mov          r0, r5
0041fff6: pop.w        {r4, r5, fp, pc}
