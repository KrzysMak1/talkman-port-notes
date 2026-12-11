0049732c: push.w       {r4, r5, fp, lr}
00497330: add.w        fp, sp, #8
00497334: mov          r4, r1
00497336: mov          r5, r0
00497338: bl           #0x497354
0049733c: tst.w        r4, #1
00497340: mov          r0, r5
00497342: beq          #0x49734e
00497344: bl           #0x402260
00497348: mov          r0, r5
0049734a: pop.w        {r4, r5, fp, pc}
0049734e: pop.w        {r4, r5, fp, pc}
