101f9618: push.w       {r3, r4, fp, lr}
101f961c: add.w        fp, sp, #8
101f9620: ldr          r4, [r3, #0x48]
101f9622: mov          r0, r1
101f9624: cbnz         r4, #0x101f962c
101f9626: ldr          r0, [pc, #0x60] ; 0xfffffefa
101f9628: pop.w        {r3, r4, fp, pc}
101f962c: ldr          r2, [pc, #0x54] ; 0x1050000e
101f962e: ldr          r1, [pc, #0x50] ; 0x1040001a
101f9630: movs         r3, #0x40
101f9632: bl           #0x101ecd84
101f9636: cbnz         r0, #0x101f9640
101f9638: mvn          r0, #0x106
101f963c: pop.w        {r3, r4, fp, pc}
101f9640: ldrb         r3, [r4, #0x1c]
101f9642: cbnz         r3, #0x101f9662
101f9644: movs         r2, #0
101f9646: movs         r1, #0
101f9648: add.w        r3, r4, r2, lsl #3
101f964c: ldrb.w       r3, [r3, #0x21f]
101f9650: strb         r3, [r2, r0]
101f9652: adds         r3, r1, #1
101f9654: uxth         r2, r3
101f9656: mov          r1, r2
101f9658: cmp          r2, #0x40
101f965a: blo          #0x101f9648
101f965c: movs         r0, #0
101f965e: pop.w        {r3, r4, fp, pc}
101f9662: movs         r2, #0
101f9664: movs         r1, #0
101f9666: add.w        r3, r4, r2, lsl #3
101f966a: ldrb.w       r3, [r3, #0x21f]
101f966e: strb         r3, [r2, r0]
101f9670: adds         r3, r1, #1
101f9672: uxth         r2, r3
101f9674: mov          r1, r2
101f9676: cmp          r2, #0x40
101f9678: blo          #0x101f9666
101f967a: movs         r0, #0
101f967c: pop.w        {r3, r4, fp, pc}
