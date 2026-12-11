004ef5f4: push.w       {fp, lr}
004ef5f8: mov          fp, sp
004ef5fa: ldrb         r3, [r0, #4]
004ef5fc: cmp          r3, #4
004ef5fe: beq          #0x4ef606
004ef600: movs         r0, #0
004ef602: pop.w        {fp, pc}
004ef606: ldr          r3, [r0, #8]
004ef608: movs         r0, #1
004ef60a: str          r3, [r1]
004ef60c: pop.w        {fp, pc}
