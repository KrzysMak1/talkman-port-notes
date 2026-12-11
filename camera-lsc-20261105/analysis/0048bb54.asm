0048bb54: push.w       {r4, r5, fp, lr}
0048bb58: add.w        fp, sp, #8
0048bb5c: movw         r3, #0xa0e8
0048bb60: movt         r3, #0x5e
0048bb64: mov          r4, r0
0048bb66: mov          r5, r1
0048bb68: str          r3, [r4]
0048bb6a: ldr          r3, [r4, #0xc]
0048bb6c: cbz          r3, #0x48bb8a
0048bb6e: mov          r0, r3
0048bb70: ldr          r3, [r3]
0048bb72: movs         r1, #0
0048bb74: ldr          r3, [r3]
0048bb76: blx          r3
0048bb78: ldr          r0, [r4, #0xc]
0048bb7a: cbz          r0, #0x48bb8a
0048bb7c: movw         r3, #0x2148
0048bb80: movt         r3, #0x5a
0048bb84: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
0048bb86: ldr          r3, [r3]
0048bb88: blx          r3
0048bb8a: movs         r3, #0
0048bb8c: str          r3, [r4, #0xc]
0048bb8e: tst.w        r5, #1
0048bb92: mov          r0, r4
0048bb94: beq          #0x48bba0
0048bb96: bl           #0x402260
0048bb9a: mov          r0, r4
0048bb9c: pop.w        {r4, r5, fp, pc}
0048bba0: pop.w        {r4, r5, fp, pc}
