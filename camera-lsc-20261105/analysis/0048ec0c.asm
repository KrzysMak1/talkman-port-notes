0048ec0c: push.w       {r4, r5, r6, r7, r8, fp, lr}
0048ec10: add.w        fp, sp, #0x14
0048ec14: sub          sp, #0x14
0048ec16: ldr          r7, [sp, #0x30]
0048ec18: mov          r6, r3
0048ec1a: ldr          r3, [r2, #8]
0048ec1c: ldrb         r4, [r7, #9]
0048ec1e: mov          r5, r1
0048ec20: mov          r8, r0
0048ec22: str          r4, [sp, #8]
0048ec24: ldrh         r4, [r2, #0xe]
0048ec26: mov          r1, r6
0048ec28: mov          r0, r5
0048ec2a: str          r4, [sp, #4]
0048ec2c: ldrh         r4, [r2, #0xc]
0048ec2e: ldr          r2, [r2, #4]
0048ec30: str          r4, [sp]
0048ec32: bl           #0x43f794
0048ec36: cbz          r0, #0x48ec3e
0048ec38: add          sp, #0x14
0048ec3a: pop.w        {r4, r5, r6, r7, r8, fp, pc}
0048ec3e: ldrb         r3, [r7, #9]
0048ec40: movs         r1, #0
0048ec42: cbz          r3, #0x48ec46
0048ec44: movs         r1, #1
0048ec46: movw         r2, #0x1954
0048ec4a: add.w        r0, r8, r2
0048ec4e: mov          r3, r1
0048ec50: bl           #0x48e718
0048ec54: movw         r3, #0x1a6c
0048ec58: add.w        r4, r8, r3
0048ec5c: mov          r5, r0
0048ec5e: ldr          r0, [r4, #8]
0048ec60: cbz          r0, #0x48ec70
0048ec62: movw         r3, #0x2148
0048ec66: movt         r3, #0x5a
0048ec6a: ldr          r1, [pc, #0x38] ; literal 0x7370694e
0048ec6c: ldr          r3, [r3]
0048ec6e: blx          r3
0048ec70: ldr          r0, [r4, #0xc]
0048ec72: movs         r6, #0
0048ec74: str          r6, [r4, #8]
0048ec76: cbz          r0, #0x48ec86
0048ec78: movw         r3, #0x2148
0048ec7c: movt         r3, #0x5a
0048ec80: ldr          r1, [pc, #0x20] ; literal 0x7370694e
0048ec82: ldr          r3, [r3]
0048ec84: blx          r3
0048ec86: mov.w        r3, #0x100
0048ec8a: str          r3, [r4]
0048ec8c: movs         r3, #8
0048ec8e: adds         r0, r4, r3
0048ec90: add.w        r1, r4, #0xc
0048ec94: str          r6, [r4, #0xc]
0048ec96: str          r3, [r4, #4]
0048ec98: bl           #0x48e7e4
0048ec9c: orrs         r0, r5
0048ec9e: add          sp, #0x14
0048eca0: pop.w        {r4, r5, r6, r7, r8, fp, pc}
