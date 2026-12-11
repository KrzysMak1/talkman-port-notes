004ef5a0: push.w       {fp, lr}
004ef5a4: mov          fp, sp
004ef5a6: ldrb         r3, [r0, #4]
004ef5a8: cmp          r3, #1
004ef5aa: beq          #0x4ef5b2
004ef5ac: movs         r0, #0
004ef5ae: pop.w        {fp, pc}
004ef5b2: ldrb         r3, [r0, #8]
004ef5b4: movs         r0, #1
004ef5b6: strb         r3, [r1]
004ef5b8: pop.w        {fp, pc}
