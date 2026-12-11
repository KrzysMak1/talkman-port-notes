00446a94: push.w       {r4, r5, fp, lr}
00446a98: add.w        fp, sp, #8
00446a9c: movw         r3, #0x8b88
00446aa0: movt         r3, #0x5e
00446aa4: mov          r4, r0
00446aa6: mov          r5, r1
00446aa8: str          r3, [r4]
00446aaa: ldr          r3, [r4, #4]
00446aac: cbz          r3, #0x446ad6
00446aae: bl           #0x446b9c
00446ab2: ldr          r3, [r4, #4]
00446ab4: cbz          r3, #0x446ad2
00446ab6: mov          r0, r3
00446ab8: ldr          r3, [r3]
00446aba: movs         r1, #0
00446abc: ldr          r3, [r3]
00446abe: blx          r3
00446ac0: ldr          r0, [r4, #4]
00446ac2: cbz          r0, #0x446ad2
00446ac4: movw         r3, #0x2148
00446ac8: movt         r3, #0x5a
00446acc: ldr          r1, [pc, #0x1c]
00446ace: ldr          r3, [r3]
00446ad0: blx          r3
00446ad2: movs         r3, #0
00446ad4: str          r3, [r4, #4]
00446ad6: tst.w        r5, #1
00446ada: mov          r0, r4
00446adc: beq          #0x446ae8
00446ade: bl           #0x402260
00446ae2: mov          r0, r4
00446ae4: pop.w        {r4, r5, fp, pc}
00446ae8: pop.w        {r4, r5, fp, pc}
