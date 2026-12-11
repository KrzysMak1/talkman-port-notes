100ed590: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
100ed594: add.w        fp, sp, #0x28
100ed598: mov          r6, r1
100ed59a: cmp          r6, #0
100ed59c: mov          sb, r3
100ed59e: mov          r5, r2
100ed5a0: beq          #0x100ed634
100ed5a2: cmp          r5, #0
100ed5a4: beq          #0x100ed634
100ed5a6: movs         r3, #0
100ed5a8: mov.w        r8, #0x100
100ed5ac: strb.w       r3, [sp, #8]
100ed5b0: cmp          r5, r8
100ed5b2: bhi          #0x100ed5d6
100ed5b4: add          r2, sp, #8
100ed5b6: ldr          r1, [sp, #0x34]
100ed5b8: str          r2, [sp]
100ed5ba: ldr          r2, [sp, #0x3c]
100ed5bc: mov          r3, sb
100ed5be: mov          r0, r6
100ed5c0: bl           #0x100ed1f8
100ed5c4: ldr          r3, [sp, #0x44]
100ed5c6: mov          r7, r0
100ed5c8: ldrb.w       r0, [sp, #8]
100ed5cc: strb         r0, [r3]
100ed5ce: mov          r0, r7
100ed5d0: add          sp, #0x10
100ed5d2: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
100ed5d6: ldr          r4, [sp, #0x40]
100ed5d8: add          r3, sp, #8
100ed5da: ldr          r1, [sp, #0x38]
100ed5dc: str          r3, [sp]
100ed5de: ldr          r3, [sp, #0x30]
100ed5e0: mov          r2, r4
100ed5e2: mov          r0, r5
100ed5e4: bl           #0x100ed1f8
100ed5e8: ldrh         r4, [r4]
100ed5ea: mov          r7, r0
100ed5ec: cmp          r5, r4
100ed5ee: bhs          #0x100ed626
100ed5f0: add          r2, sp, #8
100ed5f2: ldr          r1, [sp, #0x34]
100ed5f4: str          r2, [sp]
100ed5f6: ldr          r2, [sp, #0x3c]
100ed5f8: movs         r3, #0
100ed5fa: strb.w       r3, [sp, #8]
100ed5fe: mov          r3, sb
100ed600: mov          r0, r6
100ed602: bl           #0x100ed1f8
100ed606: ldrb.w       r1, [sp, #8]
100ed60a: uxth         r2, r5
100ed60c: str          r2, [sp, #4]
100ed60e: movs         r2, #0
100ed610: mov          r3, r8
100ed612: mov          r7, r0
100ed614: str          r4, [sp]
100ed616: bl           #0x100ee7bc
100ed61a: ldr          r3, [sp, #0x44]
100ed61c: strb         r0, [r3]
100ed61e: mov          r0, r7
100ed620: add          sp, #0x10
100ed622: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
100ed626: ldr          r3, [sp, #0x44]
100ed628: movs         r0, #0
100ed62a: strb         r0, [r3]
100ed62c: mov          r0, r7
100ed62e: add          sp, #0x10
100ed630: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
100ed634: ldr          r0, [pc, #4] ; 0xfffffefa
100ed636: add          sp, #0x10
100ed638: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
