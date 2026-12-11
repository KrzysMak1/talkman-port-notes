101f2bc0: push.w       {fp, lr}
101f2bc4: mov          fp, sp
101f2bc6: movs         r3, #0
101f2bc8: strd         r3, r3, [r1]
101f2bcc: ldr          r3, [pc, #0x30] ; 0x1040001a
101f2bce: str          r3, [r1, #8]
101f2bd0: ldr          r3, [r1]
101f2bd2: add.w        r3, r3, r3, lsl #1
101f2bd6: add.w        r2, r1, r3, lsl #2
101f2bda: ldr          r3, [pc, #0x20] ; 0x1050000e
101f2bdc: str          r3, [r2, #0xc]
101f2bde: ldr          r3, [r1]
101f2be0: add.w        r3, r3, r3, lsl #1
101f2be4: add.w        r2, r1, r3, lsl #2
101f2be8: mov.w        r3, #0xc00
101f2bec: str          r3, [r2, #0x10]
101f2bee: ldr          r3, [r1]
101f2bf0: adds         r3, r3, #1
101f2bf2: str          r3, [r1]
101f2bf4: movs         r0, #0
101f2bf6: pop.w        {fp, pc}
