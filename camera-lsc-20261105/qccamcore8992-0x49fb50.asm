0049fb50: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049fb54: add.w        fp, sp, #0x1c
0049fb58: vpush        {d8}
0049fb5c: sub          sp, #0x3c
0049fb5e: ldr          r3, [r1, #4]
0049fb60: movs         r6, #0
0049fb62: mov          r8, r1
0049fb64: cmp          r3, #0
0049fb66: mov          sb, r0
0049fb68: beq          #0x49fbee
0049fb6a: movs         r7, #0
0049fb6c: movs         r2, #0
0049fb6e: movs         r1, #0
0049fb70: movs         r4, #0
0049fb72: movs         r5, #0
0049fb74: vldr         s16, [pc, #0x8c]
0049fb78: mov          lr, r5
0049fb7a: mvn.w        sl, r7
0049fb7e: ldr.w        r3, [r8, #8]
0049fb82: adds         r0, r7, r3
0049fb84: ldr          r3, [r0, #4]
0049fb86: cmp          r3, #4
0049fb88: bne          #0x49fbe2
0049fb8a: strd         r1, r4, [sp, #0x2c]
0049fb8e: mov          r1, sp
0049fb90: strd         sl, sl, [sp]
0049fb94: strd         sl, sl, [sp, #8]
0049fb98: str.w        sl, [sp, #0x10]
0049fb9c: strb.w       r2, [sp, #0x14]
0049fba0: vstr         s16, [sp, #0x18]
0049fba4: vstr         s16, [sp, #0x1c]
0049fba8: strd         sl, sl, [sp, #0x20]
0049fbac: vstr         s16, [sp, #0x28]
0049fbb0: strd         r5, lr, [sp, #0x34]
0049fbb4: bl           #0x45b7b8
0049fbb8: cbnz         r0, #0x49fbfa
0049fbba: ldr.w        r4, [sb, #4]
0049fbbe: mov          r1, sp
0049fbc0: add.w        r0, r4, #0x98
0049fbc4: bl           #0x4d4cc4
0049fbc8: mov          r5, r0
0049fbca: add.w        r0, r4, #0x5c
0049fbce: mov          r1, sp
0049fbd0: bl           #0x4d4cc4
0049fbd4: orrs         r0, r5
0049fbd6: bne          #0x49fbfa
0049fbd8: movs         r2, #0
0049fbda: movs         r1, #0
0049fbdc: movs         r4, #0
0049fbde: movs         r5, #0
0049fbe0: mov          lr, r5
0049fbe2: ldr.w        r3, [r8, #4]
0049fbe6: adds         r6, r6, #1
0049fbe8: adds         r7, #0x14
0049fbea: cmp          r6, r3
0049fbec: blo          #0x49fb7e
0049fbee: movs         r0, #0
0049fbf0: add          sp, #0x3c
0049fbf2: vpop         {d8}
0049fbf6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049fbfa: add          sp, #0x3c
0049fbfc: vpop         {d8}
0049fc00: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
