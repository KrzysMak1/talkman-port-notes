0044988c: push.w       {fp, lr}
00449890: mov          fp, sp
00449892: ldr          r2, [r0, #8]
00449894: ldr          r3, [r2, #0xc]
00449896: cmp          r3, r1
00449898: beq          #0x4498a2
0044989a: str          r1, [r2, #0xc]
0044989c: movs         r0, #0
0044989e: pop.w        {fp, pc}
004498a2: movs         r0, #0
004498a4: pop.w        {fp, pc}
