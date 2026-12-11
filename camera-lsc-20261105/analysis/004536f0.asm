004536f0: push.w       {r3, r4, r5, r6, fp, lr}
004536f4: add.w        fp, sp, #0x10
004536f8: movw         r3, #0x2030
004536fc: movt         r3, #0x5a
00453700: ldr          r2, [pc, #0x60] ; literal 0x7370694e
00453702: mov          r5, r0
00453704: ldr          r3, [r3]
00453706: movs         r1, #4
00453708: mov.w        r0, #0x200
0045370c: blx          r3
0045370e: mov          r4, r0
00453710: cbz          r4, #0x45375a
00453712: movw         r3, #0x2030
00453716: movt         r3, #0x5a
0045371a: ldr          r2, [pc, #0x48] ; literal 0x7370694e
0045371c: movs         r6, #0
0045371e: ldr          r3, [r3]
00453720: movs         r1, #1
00453722: mov.w        r0, #0x200
00453726: str          r6, [r4]
00453728: blx          r3
0045372a: cbz          r0, #0x453732
0045372c: movs         r3, #0
0045372e: strb         r3, [r0]
00453730: b            #0x453734
00453732: movs         r0, #0
00453734: str          r0, [r4]
00453736: cbnz         r0, #0x453752
00453738: movw         r3, #0x2148
0045373c: movt         r3, #0x5a
00453740: ldr          r1, [pc, #0x20] ; literal 0x7370694e
00453742: mov          r0, r4
00453744: ldr          r3, [r3]
00453746: str          r6, [r4]
00453748: blx          r3
0045374a: mvn          r0, #0x102
0045374e: pop.w        {r3, r4, r5, r6, fp, pc}
00453752: str          r4, [r5]
00453754: movs         r0, #0
00453756: pop.w        {r3, r4, r5, r6, fp, pc}
0045375a: mvn          r0, #0x102
0045375e: pop.w        {r3, r4, r5, r6, fp, pc}
