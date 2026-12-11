101e7cdc: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
101e7ce0: add.w        fp, sp, #0x20
101e7ce4: mov          r6, r0
101e7ce6: ldr          r5, [r6, #0x18]
101e7ce8: movs         r4, #0
101e7cea: mov          r7, r1
101e7cec: cbz          r5, #0x101e7d06
101e7cee: movs         r1, #7
101e7cf0: mov          r0, r5
101e7cf2: bl           #0x100a7ef8
101e7cf6: cbz          r0, #0x101e7d06
101e7cf8: ldrb.w       r3, [r5, #0x28]
101e7cfc: mov          r4, r5
101e7cfe: cbz          r3, #0x101e7d06
101e7d00: ldr          r3, [r5, #0x10]
101e7d02: adds         r3, r3, #1
101e7d04: str          r3, [r5, #0x10]
101e7d06: ldr          r3, [r6, #0x20]
101e7d08: mov          r1, r7
101e7d0a: add.w        r0, r3, #0x158
101e7d0e: bl           #0x1009fd7c
101e7d12: mov          r5, r0
101e7d14: ldr          r0, [r6, #0x18]
101e7d16: cbz          r0, #0x101e7d36
101e7d18: ldrb.w       r3, [r0, #0x28]
101e7d1c: cbz          r3, #0x101e7d36
101e7d1e: movs         r3, #2
101e7d20: str          r3, [sp, #8]
101e7d22: movs         r3, #0x16
101e7d24: str          r3, [sp]
101e7d26: movs         r3, #2
101e7d28: movs         r1, #7
101e7d2a: mov.w        r2, #0x10c
101e7d2e: str          r5, [sp, #0xc]
101e7d30: str          r7, [sp, #4]
101e7d32: bl           #0x100a6ed8
101e7d36: mov          r0, r5
101e7d38: cbz          r4, #0x101e7d46
101e7d3a: ldrb.w       r3, [r4, #0x28]
101e7d3e: cbz          r3, #0x101e7d46
101e7d40: ldr          r3, [r4, #0x10]
101e7d42: subs         r3, r3, #1
101e7d44: str          r3, [r4, #0x10]
101e7d46: add          sp, #0x10
101e7d48: pop.w        {r4, r5, r6, r7, fp, pc}
