0049eef8: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0049eefc: add.w        fp, sp, #0x28
0049ef00: mov          r6, r2
0049ef02: ldr          r3, [r6, #0xc]
0049ef04: movs         r7, #0
0049ef06: mov          sb, r1
0049ef08: mov          r8, r0
0049ef0a: cbz          r3, #0x49ef64
0049ef0c: ldrb         r3, [r6]
0049ef0e: movs         r5, #0
0049ef10: cbz          r3, #0x49ef5c
0049ef12: ldr          r3, [r6, #0xc]
0049ef14: ldr.w        r4, [r3, r5, lsl #2]
0049ef18: ldr          r3, [r4, #0x1c]
0049ef1a: cbz          r3, #0x49ef54
0049ef1c: ldr          r3, [r4, #0x20]
0049ef1e: cbz          r3, #0x49ef54
0049ef20: ldr          r3, [r4, #0x14]
0049ef22: cbz          r3, #0x49ef54
0049ef24: ldr          r3, [r4, #0x18]
0049ef26: cbz          r3, #0x49ef54
0049ef28: ldrh         r3, [r4]
0049ef2a: cbz          r3, #0x49ef54
0049ef2c: ldrh         r3, [r4, #2]
0049ef2e: cbz          r3, #0x49ef54
0049ef30: ldr          r1, [r6, #8]
0049ef32: ldrh         r2, [r4]
0049ef34: uxth         r3, r3
0049ef36: ldrb         r1, [r1, r5]
0049ef38: str          r4, [sp, #8]
0049ef3a: ldrb.w       r4, [r8, #2]
0049ef3e: mul          r1, r1, r3
0049ef42: mov          r0, r8
0049ef44: mul          r1, r1, r2
0049ef48: str          r4, [sp]
0049ef4a: add.w        r1, sb, r1, lsl #4
0049ef4e: bl           #0x49f6b4
0049ef52: orrs         r7, r0
0049ef54: ldrb         r3, [r6]
0049ef56: adds         r5, r5, #1
0049ef58: cmp          r5, r3
0049ef5a: blt          #0x49ef12
0049ef5c: mov          r0, r7
0049ef5e: add          sp, #0x10
0049ef60: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0049ef64: mvn          r0, #0x104
0049ef68: add          sp, #0x10
0049ef6a: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
