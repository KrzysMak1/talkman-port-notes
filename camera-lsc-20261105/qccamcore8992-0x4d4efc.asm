004d4efc: push.w       {r4, r5, fp, lr}
004d4f00: add.w        fp, sp, #8
004d4f04: movw         r3, #0xaba8
004d4f08: movt         r3, #0x5e
004d4f0c: mov          r5, r0
004d4f0e: mov          r4, r1
004d4f10: str          r3, [r5]
004d4f12: bl           #0x4d5314
004d4f16: add.w        r0, r5, #0x2c
004d4f1a: bl           #0x4d3618
004d4f1e: adds         r0, r5, #4
004d4f20: bl           #0x4d3618
004d4f24: tst.w        r4, #1
004d4f28: mov          r0, r5
004d4f2a: beq          #0x4d4f36
004d4f2c: bl           #0x402260
004d4f30: mov          r0, r5
004d4f32: pop.w        {r4, r5, fp, pc}
004d4f36: pop.w        {r4, r5, fp, pc}
