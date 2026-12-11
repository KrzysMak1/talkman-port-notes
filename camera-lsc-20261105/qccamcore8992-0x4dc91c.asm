004dc91c: push.w       {r4, r5, fp, lr}
004dc920: add.w        fp, sp, #8
004dc924: mov          r4, r0
004dc926: ldr          r0, [r4, #8]
004dc928: movw         r3, #0xabb8
004dc92c: movt         r3, #0x5e
004dc930: mov          r5, r1
004dc932: str          r3, [r4]
004dc934: cbz          r0, #0x4dc944
004dc936: movw         r3, #0x2148
004dc93a: movt         r3, #0x5a
004dc93e: ldr          r1, [pc, #0x20]
004dc940: ldr          r3, [r3]
004dc942: blx          r3
004dc944: movs         r3, #0
004dc946: str          r3, [r4, #8]
004dc948: tst.w        r5, #1
004dc94c: mov          r0, r4
004dc94e: beq          #0x4dc95a
004dc950: bl           #0x402260
004dc954: mov          r0, r4
004dc956: pop.w        {r4, r5, fp, pc}
004dc95a: pop.w        {r4, r5, fp, pc}
