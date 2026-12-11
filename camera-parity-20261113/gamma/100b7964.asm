100b7964: push.w       {r3, r4, fp, lr}
100b7968: add.w        fp, sp, #8
100b796c: mov          r4, r0
100b796e: movs         r3, #0
100b7970: mov          r0, sp
100b7972: str          r3, [sp]
100b7974: bl           #0x100b7984
100b7978: cbnz         r0, #0x100b797e
100b797a: ldr          r3, [sp]
100b797c: str          r3, [r4]
100b797e: pop.w        {r3, r4, fp, pc}
