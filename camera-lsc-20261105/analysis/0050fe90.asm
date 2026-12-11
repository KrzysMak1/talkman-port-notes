0050fe90: push.w       {fp, lr}
0050fe94: mov          fp, sp
0050fe96: ldr          r3, [r0, #0x10]
0050fe98: str          r3, [r1]
0050fe9a: ldr          r3, [r0, #0x14]
0050fe9c: movs         r0, #0
0050fe9e: str          r3, [r2]
0050fea0: pop.w        {fp, pc}
