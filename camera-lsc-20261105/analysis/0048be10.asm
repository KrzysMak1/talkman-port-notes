0048be10: push.w       {r3, r4, fp, lr}
0048be14: add.w        fp, sp, #8
0048be18: movw         r3, #0xa104
0048be1c: movt         r3, #0x5e
0048be20: mov          r4, r0
0048be22: tst.w        r1, #1
0048be26: str          r3, [r4]
0048be28: beq          #0x48be34
0048be2a: bl           #0x402260
0048be2e: mov          r0, r4
0048be30: pop.w        {r3, r4, fp, pc}
0048be34: pop.w        {r3, r4, fp, pc}
