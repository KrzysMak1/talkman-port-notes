100ed4ac: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100ed4b0: add.w        fp, sp, #0x1c
100ed4b4: sub          sp, #0x14
100ed4b6: mov          r7, r1
100ed4b8: cmp          r7, #0
100ed4ba: mov          r6, r3
100ed4bc: mov          r4, r2
100ed4be: beq          #0x100ed582
100ed4c0: cmp          r6, #0
100ed4c2: beq          #0x100ed582
100ed4c4: cmp          r4, #0
100ed4c6: beq          #0x100ed582
100ed4c8: movs         r3, #0
100ed4ca: mov.w        r8, #0x100
100ed4ce: strb.w       r3, [sp, #0x10]
100ed4d2: cmp          r4, r8
100ed4d4: mov          r1, r6
100ed4d6: bhi          #0x100ed504
100ed4d8: add          r2, sp, #0x10
100ed4da: str          r2, [sp, #0xc]
100ed4dc: ldr          r2, [sp, #0x54]
100ed4de: ldr          r3, [sp, #0x40]
100ed4e0: mov          r0, r7
100ed4e2: str          r2, [sp, #8]
100ed4e4: ldr          r2, [sp, #0x4c]
100ed4e6: str          r2, [sp, #4]
100ed4e8: ldr          r2, [sp, #0x48]
100ed4ea: str          r2, [sp]
100ed4ec: ldr          r2, [sp, #0x38]
100ed4ee: bl           #0x100ecdfc
100ed4f2: mov          r5, r0
100ed4f4: ldrb.w       r0, [sp, #0x10]
100ed4f8: ldr          r3, [sp, #0x58]
100ed4fa: strb         r0, [r3]
100ed4fc: mov          r0, r5
100ed4fe: add          sp, #0x14
100ed500: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100ed504: movs         r3, #0
100ed506: strb.w       r3, [sp, #0x10]
100ed50a: add          r3, sp, #0x10
100ed50c: str          r3, [sp, #0xc]
100ed50e: ldr          r3, [sp, #0x48]
100ed510: ldr.w        sl, [sp, #0x54]
100ed514: ldr.w        sb, [sp, #0x50]
100ed518: ldr          r2, [sp, #0x3c]
100ed51a: str          r3, [sp]
100ed51c: ldr          r3, [sp, #0x44]
100ed51e: mov          r0, r4
100ed520: str.w        sl, [sp, #8]
100ed524: str.w        sb, [sp, #4]
100ed528: bl           #0x100ecdfc
100ed52c: mov          r5, r0
100ed52e: cmp          r5, #0
100ed530: bne          #0x100ed4fc
100ed532: ldrh.w       sb, [sb]
100ed536: cmp          r4, sb
100ed538: bhs          #0x100ed4f4
100ed53a: movs         r3, #0
100ed53c: add.w        r2, sp, #0x11
100ed540: str          r2, [sp, #0xc]
100ed542: ldr          r2, [sp, #0x4c]
100ed544: strb.w       r3, [sp, #0x11]
100ed548: ldr          r3, [sp, #0x48]
100ed54a: str          r2, [sp, #4]
100ed54c: ldr          r2, [sp, #0x38]
100ed54e: str          r3, [sp]
100ed550: ldr          r3, [sp, #0x40]
100ed552: mov          r1, r6
100ed554: mov          r0, r7
100ed556: str.w        sl, [sp, #8]
100ed55a: bl           #0x100ecdfc
100ed55e: uxth         r2, r4
100ed560: ldrb.w       r1, [sp, #0x11]
100ed564: str          r2, [sp, #4]
100ed566: ldrb.w       r2, [sp, #0x10]
100ed56a: mov          r3, r8
100ed56c: mov          r5, r0
100ed56e: str.w        sb, [sp]
100ed572: bl           #0x100ee7bc
100ed576: ldr          r3, [sp, #0x58]
100ed578: strb         r0, [r3]
100ed57a: mov          r0, r5
100ed57c: add          sp, #0x14
100ed57e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100ed582: ldr          r0, [pc, #8] ; 0xfffffefa
100ed584: add          sp, #0x14
100ed586: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
