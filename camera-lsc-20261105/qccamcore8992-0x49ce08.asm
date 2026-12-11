0049ce08: push.w       {r4, r5, r6, r7, fp, lr}
0049ce0c: add.w        fp, sp, #0x10
0049ce10: ldrb.w       r3, [r0, #0x104]
0049ce14: movs         r7, #0
0049ce16: mov          r5, r1
0049ce18: mov          r4, r0
0049ce1a: cbz          r3, #0x49ce28
0049ce1c: ldr.w        r3, [r0, #0x108]
0049ce20: cbz          r3, #0x49ce28
0049ce22: ldr.w        r3, [r0, #0x10c]
0049ce26: cbnz         r3, #0x49ce40
0049ce28: ldrb.w       r3, [r4, #0x110]
0049ce2c: cmp          r3, #0
0049ce2e: beq          #0x49cecc
0049ce30: ldr.w        r3, [r4, #0x114]
0049ce34: cmp          r3, #0
0049ce36: beq          #0x49cecc
0049ce38: ldr.w        r3, [r4, #0x118]
0049ce3c: cmp          r3, #0
0049ce3e: beq          #0x49cecc
0049ce40: mov          r0, r5
0049ce42: bl           #0x4d3ae0
0049ce46: ldrb.w       r2, [r4, #0x110]
0049ce4a: ldrb.w       r1, [r4, #0x104]
0049ce4e: mov          r0, r5
0049ce50: bl           #0x4d39d4
0049ce54: mov          r7, r0
0049ce56: cbnz         r7, #0x49cecc
0049ce58: ldr.w        r1, [r4, #0x108]
0049ce5c: ldrb         r6, [r5]
0049ce5e: cbz          r1, #0x49ce7a
0049ce60: ldr.w        r3, [r4, #0x10c]
0049ce64: cbz          r3, #0x49ce7a
0049ce66: ldr          r0, [r5, #4]
0049ce68: lsls         r2, r6, #1
0049ce6a: bl           #0x4010e0
0049ce6e: ldr.w        r1, [r4, #0x10c]
0049ce72: ldr          r0, [r5, #8]
0049ce74: lsls         r2, r6, #1
0049ce76: bl           #0x4010e0
0049ce7a: ldr.w        r1, [r4, #0x114]
0049ce7e: ldrb         r6, [r5, #0xc]
0049ce80: cbz          r1, #0x49ceb6
0049ce82: ldr.w        r3, [r4, #0x118]
0049ce86: cbz          r3, #0x49ce9c
0049ce88: ldr          r0, [r5, #0x10]
0049ce8a: lsls         r2, r6, #1
0049ce8c: bl           #0x4010e0
0049ce90: ldr.w        r1, [r4, #0x118]
0049ce94: ldr          r0, [r5, #0x14]
0049ce96: lsls         r2, r6, #1
0049ce98: bl           #0x4010e0
0049ce9c: ldr.w        r3, [r4, #0x114]
0049cea0: cbz          r3, #0x49ceb6
0049cea2: ldr.w        r1, [r4, #0x11c]
0049cea6: cbz          r1, #0x49ceb6
0049cea8: ldr          r0, [r5, #0x18]
0049ceaa: lsls         r2, r6, #1
0049ceac: bl           #0x4010e0
0049ceb0: mov          r0, r7
0049ceb2: pop.w        {r4, r5, r6, r7, fp, pc}
0049ceb6: ldrb         r3, [r5, #0xc]
0049ceb8: movs         r2, #0
0049ceba: cbz          r3, #0x49cecc
0049cebc: movs         r1, #0x64
0049cebe: ldr          r3, [r5, #0x18]
0049cec0: strh.w       r1, [r3, r2, lsl #1]
0049cec4: ldrb         r3, [r5, #0xc]
0049cec6: adds         r2, r2, #1
0049cec8: cmp          r2, r3
0049ceca: blt          #0x49cebe
0049cecc: mov          r0, r7
0049cece: pop.w        {r4, r5, r6, r7, fp, pc}
