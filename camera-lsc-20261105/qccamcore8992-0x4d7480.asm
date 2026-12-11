004d7480: push.w       {r4, r5, fp, lr}
004d7484: add.w        fp, sp, #8
004d7488: movw         r3, #0xabac
004d748c: movt         r3, #0x5e
004d7490: mov          r5, r0
004d7492: mov          r4, r1
004d7494: str          r3, [r5]
004d7496: bl           #0x4d74b0
004d749a: tst.w        r4, #1
004d749e: mov          r0, r5
004d74a0: beq          #0x4d74ac
004d74a2: bl           #0x402260
004d74a6: mov          r0, r5
004d74a8: pop.w        {r4, r5, fp, pc}
004d74ac: pop.w        {r4, r5, fp, pc}
