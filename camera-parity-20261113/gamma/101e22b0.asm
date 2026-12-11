101e22b0: push.w       {fp, lr}
101e22b4: mov          fp, sp
101e22b6: ldr          r3, [r0, #0xc]
101e22b8: cbnz         r3, #0x101e22c0
101e22ba: ldr          r0, [pc, #0x4c] ; 0xfffffefe
101e22bc: pop.w        {fp, pc}
101e22c0: ldr          r3, [r0, #4]
101e22c2: cmp          r3, #1
101e22c4: beq          #0x101e22fc
101e22c6: cmp          r3, #2
101e22c8: beq          #0x101e22e2
101e22ca: cmp          r3, #3
101e22cc: bne          #0x101e22f6
101e22ce: adds.w       r1, r0, #0x190
101e22d2: beq          #0x101e22f6
101e22d4: mov.w        r2, #0x1b80
101e22d8: movs         r0, #3
101e22da: bl           #0x101ebe10
101e22de: pop.w        {fp, pc}
101e22e2: adds.w       r1, r0, #0x190
101e22e6: beq          #0x101e22f6
101e22e8: mov.w        r2, #0x1b80
101e22ec: movs         r0, #1
101e22ee: bl           #0x101ebe10
101e22f2: pop.w        {fp, pc}
101e22f6: ldr          r0, [pc, #0xc] ; 0xfffffefa
101e22f8: pop.w        {fp, pc}
101e22fc: movs         r0, #0
101e22fe: pop.w        {fp, pc}
