004ef5d8: push.w       {fp, lr}
004ef5dc: mov          fp, sp
004ef5de: ldrb         r3, [r0, #4]
004ef5e0: cmp          r3, #3
004ef5e2: beq          #0x4ef5ea
004ef5e4: movs         r0, #0
004ef5e6: pop.w        {fp, pc}
004ef5ea: ldrh         r3, [r0, #8]
004ef5ec: movs         r0, #1
004ef5ee: strh         r3, [r1]
004ef5f0: pop.w        {fp, pc}
