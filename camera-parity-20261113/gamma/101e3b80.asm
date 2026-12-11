101e3b80: push.w       {r3, r4, fp, lr}
101e3b84: add.w        fp, sp, #8
101e3b88: mov          r4, r2
101e3b8a: ldr          r2, [r0, #8]
101e3b8c: ldr          r3, [r2, #0xc]
101e3b8e: cbnz         r3, #0x101e3bac
101e3b90: ldrb         r0, [r4, #0x14]
101e3b92: ldr          r3, [r4, #4]
101e3b94: mul          r0, r0, r3
101e3b98: ldr          r3, [r4]
101e3b9a: mul          r3, r0, r3
101e3b9e: lsrs         r3, r3, #3
101e3ba0: add.w        r3, r3, #0x400000
101e3ba4: movs         r0, #0
101e3ba6: str          r3, [r1]
101e3ba8: pop.w        {r3, r4, fp, pc}
101e3bac: cmp          r3, #1
101e3bae: bne          #0x101e3bbe
101e3bb0: ldr          r0, [r2, #4]
101e3bb2: mov          r2, r1
101e3bb4: mov          r1, r4
101e3bb6: bl           #0x101abf94
101e3bba: pop.w        {r3, r4, fp, pc}
101e3bbe: ldrb         r2, [r4, #0x14]
101e3bc0: ldr          r3, [r4, #4]
101e3bc2: mul          r2, r2, r3
101e3bc6: ldr          r3, [r4]
101e3bc8: mul          r3, r2, r3
101e3bcc: lsrs         r3, r3, #3
101e3bce: movs         r0, #0
101e3bd0: str          r3, [r1]
101e3bd2: pop.w        {r3, r4, fp, pc}
