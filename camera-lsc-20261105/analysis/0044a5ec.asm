0044a5ec: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0044a5f0: add.w        fp, sp, #0x1c
0044a5f4: sub          sp, #0x1c
0044a5f6: ldr          r4, [r0, #4]
0044a5f8: strd         r2, r3, [sp, #0x10]
0044a5fc: mov          lr, r2
0044a5fe: cmp          r4, #0
0044a600: mov          sl, r1
0044a602: mov          r8, r0
0044a604: beq.w        #0x44a70a
0044a608: ldrb.w       r1, [r4, #0x4e4]
0044a60c: cmp          r1, #0
0044a60e: beq          #0x44a70a
0044a610: ldr.w        r2, [r4, #0x4e8]
0044a614: cmp          r2, #0
0044a616: beq          #0x44a70a
0044a618: ldr.w        r7, [r4, #0x4ec]
0044a61c: cmp          r7, #0
0044a61e: beq          #0x44a70a
0044a620: ldr.w        r4, [r4, #0x4f0]
0044a624: cmp          r4, #0
0044a626: beq          #0x44a70a
0044a628: movs         r5, #0
0044a62a: movs         r6, #0
0044a62c: cmp          r1, #1
0044a62e: bls          #0x44a64c
0044a630: movs         r3, #0
0044a632: strd         r3, r3, [sp, #8]
0044a636: add          r3, sp, #0xc
0044a638: str          r3, [sp]
0044a63a: add          r3, sp, #8
0044a63c: sxtb.w       r0, lr
0044a640: bl           #0x44b2a4
0044a644: cmp          r0, #0
0044a646: bne          #0x44a704
0044a648: ldrd         r5, r6, [sp, #8]
0044a64c: add.w        r3, r5, r5, lsl #2
0044a650: add.w        lr, r6, r6, lsl #2
0044a654: add.w        sb, r7, r3, lsl #2
0044a658: add.w        r7, r7, lr, lsl #2
0044a65c: cmp.w        sl, #0
0044a660: beq          #0x44a68c
0044a662: add.w        r4, r4, r3, lsl #2
0044a666: ldm.w        r4, {r0, r1, r2, r3}
0044a66a: stm.w        sb, {r0, r1, r2, r3}
0044a66e: ldr          r3, [r4, #0x10]
0044a670: str.w        r3, [sb, #0x10]
0044a674: ldr.w        r3, [r8, #4]
0044a678: ldr.w        r3, [r3, #0x4f0]
0044a67c: add.w        r4, r3, lr, lsl #2
0044a680: ldm.w        r4, {r0, r1, r2, r3}
0044a684: stm.w        r7, {r0, r1, r2, r3}
0044a688: ldr          r3, [r4, #0x10]
0044a68a: str          r3, [r7, #0x10]
0044a68c: ldr.w        r3, [r8, #4]
0044a690: ldr          r2, [r7]
0044a692: ldr.w        r1, [sb]
0044a696: ldr.w        r3, [r3, #0x4e8]
0044a69a: ldrsb        r5, [r3, r5]
0044a69c: ldrsb        r4, [r3, r6]
0044a69e: ldr          r6, [sp, #0x10]
0044a6a0: mov          r3, r5
0044a6a2: str          r4, [sp]
0044a6a4: str          r6, [sp, #4]
0044a6a6: bl           #0x44b434
0044a6aa: ldr.w        r8, [sp, #0x14]
0044a6ae: mov          r3, r5
0044a6b0: str          r6, [sp, #4]
0044a6b2: str.w        r0, [r8]
0044a6b6: ldr          r2, [r7, #4]
0044a6b8: ldr.w        r1, [sb, #4]
0044a6bc: str          r4, [sp]
0044a6be: bl           #0x44b434
0044a6c2: str.w        r0, [r8, #4]
0044a6c6: ldr          r2, [r7, #8]
0044a6c8: ldr.w        r1, [sb, #8]
0044a6cc: mov          r3, r5
0044a6ce: str          r6, [sp, #4]
0044a6d0: str          r4, [sp]
0044a6d2: bl           #0x44b434
0044a6d6: str.w        r0, [r8, #8]
0044a6da: ldr          r2, [r7, #0xc]
0044a6dc: ldr.w        r1, [sb, #0xc]
0044a6e0: mov          r3, r5
0044a6e2: str          r6, [sp, #4]
0044a6e4: str          r4, [sp]
0044a6e6: bl           #0x44b434
0044a6ea: str.w        r0, [r8, #0xc]
0044a6ee: ldr          r2, [r7, #0x10]
0044a6f0: ldr.w        r1, [sb, #0x10]
0044a6f4: mov          r3, r5
0044a6f6: str          r6, [sp, #4]
0044a6f8: str          r4, [sp]
0044a6fa: bl           #0x44b434
0044a6fe: str.w        r0, [r8, #0x10]
0044a702: movs         r0, #0
0044a704: add          sp, #0x1c
0044a706: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0044a70a: mvn          r0, #0x106
0044a70e: add          sp, #0x1c
0044a710: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
