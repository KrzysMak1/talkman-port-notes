004da574: push.w       {r4, r5, fp, lr}
004da578: add.w        fp, sp, #8
004da57c: movw         r3, #0xabb0
004da580: movt         r3, #0x5e
004da584: mov          r5, r0
004da586: mov          r4, r1
004da588: str          r3, [r5]
004da58a: bl           #0x4da5a4
004da58e: tst.w        r4, #1
004da592: mov          r0, r5
004da594: beq          #0x4da5a0
004da596: bl           #0x402260
004da59a: mov          r0, r5
004da59c: pop.w        {r4, r5, fp, pc}
004da5a0: pop.w        {r4, r5, fp, pc}
