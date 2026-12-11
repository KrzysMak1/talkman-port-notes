00443d24: push.w       {r4, r5, fp, lr}
00443d28: add.w        fp, sp, #8
00443d2c: mov          r5, r1
00443d2e: ldr          r3, [r5]
00443d30: mov          r4, r0
00443d32: movs         r2, #2
00443d34: ldr          r3, [r3]
00443d36: adds         r1, r4, #4
00443d38: mov          r0, r5
00443d3a: blx          r3
00443d3c: ldr          r3, [r5]
00443d3e: movs         r2, #2
00443d40: adds         r1, r4, #6
00443d42: ldr          r3, [r3]
00443d44: mov          r0, r5
00443d46: blx          r3
00443d48: ldr          r3, [r5]
00443d4a: movs         r2, #2
00443d4c: add.w        r1, r4, #8
00443d50: ldr          r3, [r3]
00443d52: mov          r0, r5
00443d54: blx          r3
00443d56: ldr          r3, [r5]
00443d58: movs         r2, #2
00443d5a: add.w        r1, r4, #0xa
00443d5e: ldr          r3, [r3]
00443d60: mov          r0, r5
00443d62: blx          r3
00443d64: ldr          r3, [r5]
00443d66: movs         r2, #4
00443d68: add.w        r1, r4, #0xc
00443d6c: ldr          r3, [r3]
00443d6e: mov          r0, r5
00443d70: blx          r3
00443d72: ldr          r3, [r5]
00443d74: mov          r0, r5
00443d76: ldr          r3, [r3, #0x10]
00443d78: blx          r3
00443d7a: pop.w        {r4, r5, fp, pc}
