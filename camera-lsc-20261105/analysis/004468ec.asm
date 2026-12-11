004468ec: push.w       {r3, r4, r5, r6, fp, lr}
004468f0: add.w        fp, sp, #0x10
004468f4: mov          r4, r0
004468f6: ldr          r5, [r4, #4]
004468f8: movw         r3, #0x8b7c
004468fc: movt         r3, #0x5e
00446900: mov          r6, r1
00446902: str          r3, [r4]
00446904: cbz          r5, #0x446920
00446906: ldr          r3, [r5]
00446908: movs         r1, #0
0044690a: mov          r0, r5
0044690c: ldr          r3, [r3]
0044690e: blx          r3
00446910: movw         r3, #0x2148
00446914: movt         r3, #0x5a
00446918: ldr          r1, [pc, #0x28] ; literal 0x7370694e
0044691a: mov          r0, r5
0044691c: ldr          r3, [r3]
0044691e: blx          r3
00446920: bl           #0x4596b8
00446924: movw         r3, #0x8868
00446928: movt         r3, #0x5e
0044692c: tst.w        r6, #1
00446930: mov          r0, r4
00446932: str          r3, [r4]
00446934: beq          #0x446940
00446936: bl           #0x402260
0044693a: mov          r0, r4
0044693c: pop.w        {r3, r4, r5, r6, fp, pc}
00446940: pop.w        {r3, r4, r5, r6, fp, pc}
