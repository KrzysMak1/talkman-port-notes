0048b9d8: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0048b9dc: add.w        fp, sp, #0x18
0048b9e0: vpush        {d8}
0048b9e4: sub          sp, #0x30
0048b9e6: mov          r5, r1
0048b9e8: ldr          r3, [r5, #0x38]
0048b9ea: mov          r6, r0
0048b9ec: vldr         s16, [r1, #0x48]
0048b9f0: str          r3, [sp, #0x20]
0048b9f2: ldr          r3, [r5, #0x3c]
0048b9f4: movs         r7, #0
0048b9f6: mov          r8, r7
0048b9f8: str          r3, [sp, #0x24]
0048b9fa: ldr          r3, [r5, #0x40]
0048b9fc: str          r3, [sp, #0x28]
0048b9fe: ldr          r3, [r5, #0x44]
0048ba00: str          r3, [sp, #0x2c]
0048ba02: ldr          r3, [r6, #4]
0048ba04: ldr          r2, [r3, #0x1c]
0048ba06: ldr.w        sb, [r3, #8]
0048ba0a: ldrb         r3, [r2, #0x1c]
0048ba0c: ldr.w        r1, [sb, #8]
0048ba10: cbz          r3, #0x48ba1a
0048ba12: add.w        r7, r2, #0x20
0048ba16: add.w        r8, r2, #0x30
0048ba1a: ldr          r2, [r1, #0xc]
0048ba1c: ldr          r1, [r1, #0x18]
0048ba1e: ldr          r4, [r2, #8]
0048ba20: mov          r0, r4
0048ba22: ldr          r4, [r4]
0048ba24: ldr          r4, [r4, #8]
0048ba26: blx          r4
0048ba28: add.w        r1, sb, #0x70
0048ba2c: str          r1, [sp, #0x18]
0048ba2e: add.w        r1, r6, #0xac
0048ba32: str          r1, [sp, #0x14]
0048ba34: add.w        r1, r6, #0xb0
0048ba38: str          r1, [sp, #0x10]
0048ba3a: add.w        r1, r6, #0xa8
0048ba3e: str          r1, [sp, #0xc]
0048ba40: add.w        r1, r6, #0xa4
0048ba44: str          r1, [sp, #8]
0048ba46: add.w        r1, r6, #0xa0
0048ba4a: str          r1, [sp, #4]
0048ba4c: ldr          r0, [r0]
0048ba4e: add.w        r1, r6, #0x9c
0048ba52: str          r1, [sp]
0048ba54: add          r1, sp, #0x20
0048ba56: vmov.f32     s0, s16
0048ba5a: mov          r3, r8
0048ba5c: mov          r2, r7
0048ba5e: bl           #0x4f62c0
0048ba62: ldr          r1, [r6, #4]
0048ba64: vldr         s0, [r5, #0x48]
0048ba68: add          r2, sp, #0x20
0048ba6a: ldr          r0, [r1, #8]
0048ba6c: ldr          r1, [r1, #0x1c]
0048ba6e: add.w        r3, r0, #0x70
0048ba72: str          r3, [sp, #0x14]
0048ba74: add.w        r3, r6, #0xc8
0048ba78: str          r3, [sp, #0x10]
0048ba7a: add.w        r3, r6, #0xcc
0048ba7e: str          r3, [sp, #0xc]
0048ba80: add.w        r3, r6, #0xc4
0048ba84: str          r3, [sp, #8]
0048ba86: add.w        r3, r6, #0xc0
0048ba8a: str          r3, [sp, #4]
0048ba8c: ldr          r0, [r0, #8]
0048ba8e: add.w        r3, r6, #0xbc
0048ba92: str          r3, [sp]
0048ba94: add.w        r3, r6, #0xb8
0048ba98: bl           #0x4f3664
0048ba9c: ldrd         r2, r1, [r6, #0xac]
0048baa0: ldr          r0, [r6, #8]
0048baa2: movs         r3, #0
0048baa4: str.w        r3, [r6, #0xb4]
0048baa8: bl           #0x4b6454
0048baac: movs         r0, #0
0048baae: add          sp, #0x30
0048bab0: vpop         {d8}
0048bab4: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
