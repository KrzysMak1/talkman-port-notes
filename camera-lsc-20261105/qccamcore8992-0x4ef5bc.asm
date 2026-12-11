004ef5bc: push.w       {fp, lr}
004ef5c0: mov          fp, sp
004ef5c2: ldrb         r3, [r0, #4]
004ef5c4: cmp          r3, #2
004ef5c6: beq          #0x4ef5ce
004ef5c8: movs         r0, #0
004ef5ca: pop.w        {fp, pc}
004ef5ce: ldrb         r3, [r0, #8]
004ef5d0: movs         r0, #1
004ef5d2: strb         r3, [r1]
004ef5d4: pop.w        {fp, pc}
