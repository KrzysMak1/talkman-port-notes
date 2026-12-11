0045cda0: push.w       {r4, r5, r6, fp, lr}
0045cda4: add.w        fp, sp, #0xc
0045cda8: sub          sp, #0x14
0045cdaa: mov          r5, r0
0045cdac: ldr          r3, [r5, #4]
0045cdae: cbnz         r3, #0x45cdb8
0045cdb0: movs         r0, #0
0045cdb2: add          sp, #0x14
0045cdb4: pop.w        {r4, r5, r6, fp, pc}
0045cdb8: mov          r0, r3
0045cdba: ldr          r3, [r3]
0045cdbc: movw         r1, #0xa804
0045cdc0: movt         r1, #0x57
0045cdc4: add.w        r2, r5, #0x10
0045cdc8: ldr.w        r3, [r3, #0x8c]
0045cdcc: blx          r3
0045cdce: ldr          r3, [r5, #4]
0045cdd0: movw         r1, #0xace4
0045cdd4: movt         r1, #0x57
0045cdd8: add.w        r2, r5, #0x12
0045cddc: mov          r0, r3
0045cdde: ldr          r3, [r3]
0045cde0: ldr.w        r3, [r3, #0x90]
0045cde4: blx          r3
0045cde6: ldr          r3, [r5, #4]
0045cde8: movw         r1, #0xacec
0045cdec: movt         r1, #0x57
0045cdf0: add.w        r2, r5, #0x14
0045cdf4: mov          r0, r3
0045cdf6: ldr          r3, [r3]
0045cdf8: ldr.w        r3, [r3, #0x90]
0045cdfc: blx          r3
0045cdfe: ldr          r3, [r5, #4]
0045ce00: movw         r1, #0xacf4
0045ce04: movt         r1, #0x57
0045ce08: add.w        r2, r5, #0x18
0045ce0c: mov          r0, r3
0045ce0e: ldr          r3, [r3]
0045ce10: ldr.w        r3, [r3, #0x84]
0045ce14: blx          r3
0045ce16: ldr          r3, [r5, #4]
0045ce18: movw         r1, #0xad00
0045ce1c: movt         r1, #0x57
0045ce20: add.w        r2, r5, #0x1c
0045ce24: mov          r0, r3
0045ce26: ldr          r3, [r3]
0045ce28: ldr.w        r3, [r3, #0x84]
0045ce2c: blx          r3
0045ce2e: ldr          r3, [r5, #4]
0045ce30: movw         r1, #0xad0c
0045ce34: movt         r1, #0x57
0045ce38: add.w        r2, r5, #0x20
0045ce3c: mov          r0, r3
0045ce3e: ldr          r3, [r3]
0045ce40: ldr.w        r3, [r3, #0x8c]
0045ce44: blx          r3
0045ce46: ldr          r3, [r5, #4]
0045ce48: movw         r1, #0xad18
0045ce4c: movt         r1, #0x57
0045ce50: add.w        r2, r5, #0x21
0045ce54: mov          r0, r3
0045ce56: ldr          r3, [r3]
0045ce58: ldr.w        r3, [r3, #0x8c]
0045ce5c: blx          r3
0045ce5e: ldr          r4, [r5, #4]
0045ce60: movw         r1, #0xa954
0045ce64: movt         r1, #0x57
0045ce68: movs         r6, #0
0045ce6a: mov          r0, r4
0045ce6c: ldr          r4, [r4]
0045ce6e: movs         r3, #0
0045ce70: add.w        r2, r5, #0x24
0045ce74: ldr.w        r4, [r4, #0xc0]
0045ce78: str          r6, [sp, #0xc]
0045ce7a: str          r6, [sp, #8]
0045ce7c: str          r6, [sp, #4]
0045ce7e: str          r6, [sp]
0045ce80: blx          r4
0045ce82: ldr          r4, [r5, #4]
0045ce84: movw         r1, #0xad60
0045ce88: movt         r1, #0x57
0045ce8c: movs         r3, #0
0045ce8e: mov          r0, r4
0045ce90: ldr          r4, [r4]
0045ce92: add.w        r2, r5, #0x28
0045ce96: str          r6, [sp, #0xc]
0045ce98: ldr.w        r4, [r4, #0xc0]
0045ce9c: str          r6, [sp, #8]
0045ce9e: str          r6, [sp, #4]
0045cea0: str          r6, [sp]
0045cea2: blx          r4
0045cea4: ldr          r3, [r5, #4]
0045cea6: movw         r1, #0xad4c
0045ceaa: movt         r1, #0x57
0045ceae: add.w        r2, r5, #0x2c
0045ceb2: mov          r0, r3
0045ceb4: ldr          r3, [r3]
0045ceb6: ldr.w        r3, [r3, #0x8c]
0045ceba: blx          r3
0045cebc: ldr          r4, [r5, #4]
0045cebe: mov          r0, r4
0045cec0: ldr          r4, [r4]
0045cec2: movw         r1, #0xad6c
0045cec6: movt         r1, #0x57
0045ceca: movs         r3, #0
0045cecc: ldr.w        r4, [r4, #0xc0]
0045ced0: add.w        r2, r5, #0x30
0045ced4: str          r6, [sp, #0xc]
0045ced6: str          r6, [sp, #8]
0045ced8: str          r6, [sp, #4]
0045ceda: str          r6, [sp]
0045cedc: blx          r4
0045cede: ldr          r3, [r5, #4]
0045cee0: movw         r1, #0xad28
0045cee4: movt         r1, #0x57
0045cee8: add.w        r2, r5, #0x34
0045ceec: mov          r0, r3
0045ceee: ldr          r3, [r3]
0045cef0: ldr.w        r3, [r3, #0x8c]
0045cef4: blx          r3
0045cef6: ldr          r4, [r5, #4]
0045cef8: movw         r1, #0xad84
0045cefc: movt         r1, #0x57
0045cf00: movs         r3, #0
0045cf02: mov          r0, r4
0045cf04: ldr          r4, [r4]
0045cf06: add.w        r2, r5, #0x38
0045cf0a: str          r6, [sp, #0xc]
0045cf0c: ldr.w        r4, [r4, #0xc4]
0045cf10: str          r6, [sp, #8]
0045cf12: str          r6, [sp, #4]
0045cf14: str          r6, [sp]
0045cf16: blx          r4
0045cf18: ldr          r4, [r5, #4]
0045cf1a: movw         r1, #0xad94
0045cf1e: movt         r1, #0x57
0045cf22: movs         r3, #0
0045cf24: mov          r0, r4
0045cf26: ldr          r4, [r4]
0045cf28: add.w        r2, r5, #0x3c
0045cf2c: str          r6, [sp, #0xc]
0045cf2e: ldr.w        r4, [r4, #0xc4]
0045cf32: str          r6, [sp, #8]
0045cf34: str          r6, [sp, #4]
0045cf36: str          r6, [sp]
0045cf38: blx          r4
0045cf3a: ldr          r3, [r5, #4]
0045cf3c: movw         r1, #0xad38
0045cf40: movt         r1, #0x57
0045cf44: add.w        r2, r5, #0x40
0045cf48: mov          r0, r3
0045cf4a: ldr          r3, [r3]
0045cf4c: ldr.w        r3, [r3, #0x8c]
0045cf50: blx          r3
0045cf52: ldr          r4, [r5, #4]
0045cf54: movw         r1, #0xada4
0045cf58: movt         r1, #0x57
0045cf5c: movs         r3, #0
0045cf5e: mov          r0, r4
0045cf60: ldr          r4, [r4]
0045cf62: add.w        r2, r5, #0x44
0045cf66: str          r6, [sp, #0xc]
0045cf68: ldr.w        r4, [r4, #0xc4]
0045cf6c: str          r6, [sp, #8]
0045cf6e: str          r6, [sp, #4]
0045cf70: str          r6, [sp]
0045cf72: blx          r4
0045cf74: ldr          r4, [r5, #4]
0045cf76: movw         r1, #0xadb0
0045cf7a: movt         r1, #0x57
0045cf7e: movs         r3, #0
0045cf80: mov          r0, r4
0045cf82: ldr          r4, [r4]
0045cf84: add.w        r2, r5, #0x48
0045cf88: str          r6, [sp, #0xc]
0045cf8a: ldr.w        r4, [r4, #0xc4]
0045cf8e: str          r6, [sp, #8]
0045cf90: str          r6, [sp, #4]
0045cf92: str          r6, [sp]
0045cf94: blx          r4
0045cf96: ldr          r4, [r5, #4]
0045cf98: movw         r1, #0xadc0
0045cf9c: movt         r1, #0x57
0045cfa0: str          r6, [sp, #0xc]
0045cfa2: str          r6, [sp, #8]
0045cfa4: str          r6, [sp, #4]
0045cfa6: str          r6, [sp]
0045cfa8: movs         r3, #0
0045cfaa: add.w        r2, r5, #0x4c
0045cfae: mov          r0, r4
0045cfb0: ldr          r4, [r4]
0045cfb2: ldr.w        r4, [r4, #0xc4]
0045cfb6: blx          r4
0045cfb8: movs         r0, #0
0045cfba: add          sp, #0x14
0045cfbc: pop.w        {r4, r5, r6, fp, pc}
