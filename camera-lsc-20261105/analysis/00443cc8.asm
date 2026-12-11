00443cc8: push.w       {r4, r5, fp, lr}
00443ccc: add.w        fp, sp, #8
00443cd0: mov          r5, r1
00443cd2: ldr          r3, [r5]
00443cd4: mov          r4, r0
00443cd6: movs         r2, #2
00443cd8: ldr          r3, [r3]
00443cda: adds         r1, r4, #4
00443cdc: mov          r0, r5
00443cde: blx          r3
00443ce0: ldr          r3, [r5]
00443ce2: movs         r2, #2
00443ce4: adds         r1, r4, #6
00443ce6: ldr          r3, [r3]
00443ce8: mov          r0, r5
00443cea: blx          r3
00443cec: ldr          r3, [r5]
00443cee: movs         r2, #2
00443cf0: add.w        r1, r4, #8
00443cf4: ldr          r3, [r3]
00443cf6: mov          r0, r5
00443cf8: blx          r3
00443cfa: ldr          r3, [r5]
00443cfc: movs         r2, #2
00443cfe: add.w        r1, r4, #0xa
00443d02: ldr          r3, [r3]
00443d04: mov          r0, r5
00443d06: blx          r3
00443d08: ldr          r3, [r5]
00443d0a: movs         r2, #4
00443d0c: add.w        r1, r4, #0xc
00443d10: ldr          r3, [r3]
00443d12: mov          r0, r5
00443d14: blx          r3
00443d16: ldr          r3, [r5]
00443d18: mov          r0, r5
00443d1a: ldr          r3, [r3, #4]
00443d1c: blx          r3
00443d1e: pop.w        {r4, r5, fp, pc}
