0049f6b4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049f6b8: add.w        fp, sp, #0x1c
0049f6bc: sub          sp, #0x14
0049f6be: mov          r6, r3
0049f6c0: mov          r7, r2
0049f6c2: mov          r8, r1
0049f6c4: mov          sb, r0
0049f6c6: mul          sl, r2, r3
0049f6ca: cmp          r0, #0
0049f6cc: beq          #0x49f76e
0049f6ce: cmp          r1, #0
0049f6d0: beq          #0x49f76e
0049f6d2: ldr          r5, [sp, #0x40]
0049f6d4: ldr          r4, [r5, #0x20]
0049f6d6: cmp          r4, #0
0049f6d8: beq          #0x49f76e
0049f6da: ldr          r4, [r5, #0x1c]
0049f6dc: cmp          r4, #0
0049f6de: beq          #0x49f76e
0049f6e0: ldr          r4, [r5, #0x18]
0049f6e2: cmp          r4, #0
0049f6e4: beq          #0x49f76e
0049f6e6: ldr          r0, [r5, #0x14]
0049f6e8: cmp          r0, #0
0049f6ea: beq          #0x49f76e
0049f6ec: cmp          r7, #1
0049f6ee: blt          #0x49f76e
0049f6f0: cmp          r6, #1
0049f6f2: blt          #0x49f76e
0049f6f4: ldr          r3, [sp, #0x38]
0049f6f6: movs         r4, #3
0049f6f8: mov          r2, r7
0049f6fa: cmp          r3, #3
0049f6fc: ldr.w        r3, [sb, #0x18]
0049f700: mov          r1, r8
0049f702: it           eq
0049f704: moveq        r4, #0
0049f706: str          r3, [sp, #4]
0049f708: ldrb.w       r3, [sb, #0x14]
0049f70c: str          r3, [sp]
0049f70e: mov          r3, r6
0049f710: bl           #0x49f778
0049f714: ldr.w        r3, [sb, #0x18]
0049f718: ldr          r0, [r5, #0x18]
0049f71a: add.w        r1, r8, sl, lsl #2
0049f71e: str          r3, [sp, #4]
0049f720: ldrb.w       r3, [sb, #0x14]
0049f724: mov          r2, r7
0049f726: str          r3, [sp]
0049f728: mov          r3, r6
0049f72a: bl           #0x49f778
0049f72e: ldr.w        r3, [sb, #0x18]
0049f732: ldr          r0, [r5, #0x1c]
0049f734: add.w        r1, r8, sl, lsl #3
0049f738: str          r3, [sp, #4]
0049f73a: ldrb.w       r3, [sb, #0x14]
0049f73e: mov          r2, r7
0049f740: str          r3, [sp]
0049f742: mov          r3, r6
0049f744: bl           #0x49f778
0049f748: ldr.w        r3, [sb, #0x18]
0049f74c: ldr          r0, [r5, #0x20]
0049f74e: mov          r2, r7
0049f750: str          r3, [sp, #4]
0049f752: ldrb.w       r3, [sb, #0x14]
0049f756: str          r3, [sp]
0049f758: mul          r3, r4, sl
0049f75c: add.w        r1, r8, r3, lsl #2
0049f760: mov          r3, r6
0049f762: bl           #0x49f778
0049f766: movs         r0, #0
0049f768: add          sp, #0x14
0049f76a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049f76e: mvn          r0, #0x104
0049f772: add          sp, #0x14
0049f774: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
