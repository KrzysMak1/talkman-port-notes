004ef610: push.w       {fp, lr}
004ef614: mov          fp, sp
004ef616: ldrb         r3, [r0, #4]
004ef618: cmp          r3, #5
004ef61a: beq          #0x4ef622
004ef61c: movs         r0, #0
004ef61e: pop.w        {fp, pc}
004ef622: ldr          r3, [r0, #8]
004ef624: str          r3, [r1]
004ef626: ldr          r3, [r0, #0xc]
004ef628: movs         r0, #1
004ef62a: str          r3, [r1, #4]
004ef62c: pop.w        {fp, pc}
