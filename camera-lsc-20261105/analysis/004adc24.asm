004adc24: push.w       {r4, r5, r6, r7, fp, lr}
004adc28: add.w        fp, sp, #0x10
004adc2c: vpush        {d8}
004adc30: sub          sp, #8
004adc32: mov          r5, r1
004adc34: ldr          r3, [r5, #0x20]
004adc36: mov          r6, r2
004adc38: ldr          r2, [r5, #0x18]
004adc3a: ldr          r4, [r5]
004adc3c: subs         r7, r3, #1
004adc3e: vmov.f32     s17, s1
004adc42: vmov.f32     s16, s0
004adc46: cbz          r2, #0x4adc56
004adc48: vldr         s0, [pc, #0x68]
004adc4c: ldr          r3, [r5, #4]
004adc4e: mov          r1, r4
004adc50: str          r7, [sp]
004adc52: bl           #0x4ae008
004adc56: ldrb.w       r3, [r6, #0x28]
004adc5a: cbz          r3, #0x4adc74
004adc5c: ldr          r2, [r5, #8]
004adc5e: cbz          r2, #0x4adc74
004adc60: ldrb.w       r3, [r6, #0xb8]
004adc64: cbz          r3, #0x4adc74
004adc66: vmov.f32     s0, s16
004adc6a: mov          r3, r4
004adc6c: mov          r1, r4
004adc6e: str          r7, [sp]
004adc70: bl           #0x4ae008
004adc74: ldrb.w       r3, [r6, #0xc4]
004adc78: cbz          r3, #0x4adc8c
004adc7a: ldr          r2, [r5, #0xc]
004adc7c: cbz          r2, #0x4adc8c
004adc7e: vmov.f32     s0, s17
004adc82: mov          r3, r4
004adc84: mov          r1, r4
004adc86: str          r7, [sp]
004adc88: bl           #0x4ae008
004adc8c: ldrb.w       r3, [r6, #0x30]
004adc90: cbz          r3, #0x4adca4
004adc92: ldr          r2, [r5, #0x14]
004adc94: cbz          r2, #0x4adca4
004adc96: vldr         s0, [pc, #0x18]
004adc9a: mov          r3, r4
004adc9c: mov          r1, r4
004adc9e: str          r7, [sp]
004adca0: bl           #0x4ae008
004adca4: add          sp, #8
004adca6: vpop         {d8}
004adcaa: pop.w        {r4, r5, r6, r7, fp, pc}
