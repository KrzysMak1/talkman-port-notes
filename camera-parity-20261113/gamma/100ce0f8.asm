100ce0f8: push.w       {r4, r5, fp, lr}
100ce0fc: add.w        fp, sp, #8
100ce100: mov          r4, r1
100ce102: mov          r5, r0
100ce104: bl           #0x100ce120
100ce108: tst.w        r4, #1
100ce10c: mov          r0, r5
100ce10e: beq          #0x100ce11a
100ce110: bl           #0x1020e308
100ce114: mov          r0, r5
100ce116: pop.w        {r4, r5, fp, pc}
100ce11a: pop.w        {r4, r5, fp, pc}
