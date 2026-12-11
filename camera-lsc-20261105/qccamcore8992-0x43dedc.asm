0043dedc: push.w       {r3, r4, fp, lr}
0043dee0: add.w        fp, sp, #8
0043dee4: movw         r3, #0x8768
0043dee8: movt         r3, #0x5e
0043deec: mov          r4, r0
0043deee: tst.w        r1, #1
0043def2: str          r3, [r4]
0043def4: beq          #0x43df00
0043def6: bl           #0x402260
0043defa: mov          r0, r4
0043defc: pop.w        {r3, r4, fp, pc}
0043df00: pop.w        {r3, r4, fp, pc}
