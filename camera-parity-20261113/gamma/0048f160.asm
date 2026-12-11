0048f160: push.w       {fp, lr}
0048f164: mov          fp, sp
0048f166: ldr          r3, [r1]
0048f168: str.w        r3, [r0, #0xb4c]
0048f16c: ldr          r3, [r1, #4]
0048f16e: str.w        r3, [r0, #0xb50]
0048f172: ldr          r3, [r1, #8]
0048f174: str.w        r3, [r0, #0xb54]
0048f178: ldr          r3, [r1, #0xc]
0048f17a: str.w        r3, [r0, #0xb58]
0048f17e: ldrb         r3, [r1, #0x10]
0048f180: strb.w       r3, [r0, #0xb5c]
0048f184: ldr          r3, [r1, #0x18]
0048f186: str.w        r3, [r0, #0xba0]
0048f18a: ldr          r3, [r1, #0x1c]
0048f18c: str.w        r3, [r0, #0xba4]
0048f190: ldr          r3, [r1]
0048f192: cmp          r3, #1
0048f194: beq          #0x48f1aa
0048f196: cmp          r3, #2
0048f198: beq          #0x48f1aa
0048f19a: cmp          r3, #3
0048f19c: beq          #0x48f1aa
0048f19e: vldr         s0, [pc, #0x14]
0048f1a2: vstr         s0, [r0, #0x2c]
0048f1a6: pop.w        {fp, pc}
0048f1aa: ldr          r3, [r1, #0x14]
0048f1ac: str          r3, [r0, #0x2c]
0048f1ae: pop.w        {fp, pc}
