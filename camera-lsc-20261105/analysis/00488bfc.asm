00488bfc: push.w       {r4, r5, r6, r7, fp, lr}
00488c00: add.w        fp, sp, #0x10
00488c04: ldr          r6, [sp, #0x18]
00488c06: mov          r7, r3
00488c08: mov          r5, r2
00488c0a: cmp          r6, #1
00488c0c: bne          #0x488c2e
00488c0e: ldr.w        r2, [r2, #0x178]
00488c12: cbz          r2, #0x488c6c
00488c14: add.w        r4, r3, r3, lsl #1
00488c18: add.w        r0, r2, r4, lsl #1
00488c1c: ldrsh.w      r0, [r0, #2]
00488c20: str          r0, [r1, #0x10]
00488c22: ldr.w        r0, [r5, #0x178]
00488c26: ldrsh.w      r0, [r0, r4, lsl #1]
00488c2a: str          r0, [r1, #0xc]
00488c2c: b            #0x488c6c
00488c2e: cbnz         r6, #0x488c4a
00488c30: ldr.w        r3, [r5, #0x17c]
00488c34: cbz          r3, #0x488c6c
00488c36: add.w        r2, r7, r7, lsl #1
00488c3a: add.w        r3, r3, r2, lsl #1
00488c3e: ldrsh.w      r3, [r3, #2]
00488c42: str          r3, [r1, #0x10]
00488c44: ldr.w        r3, [r5, #0x17c]
00488c48: b            #0x488c66
00488c4a: cmp          r6, #2
00488c4c: bne          #0x488c6c
00488c4e: ldr.w        r3, [r5, #0x180]
00488c52: cbz          r3, #0x488c6c
00488c54: add.w        r2, r7, r7, lsl #1
00488c58: add.w        r3, r3, r2, lsl #1
00488c5c: ldrsh.w      r3, [r3, #2]
00488c60: str          r3, [r1, #0x10]
00488c62: ldr.w        r3, [r5, #0x180]
00488c66: ldrsh.w      r3, [r3, r2, lsl #1]
00488c6a: str          r3, [r1, #0xc]
00488c6c: ldrb.w       r3, [r5, #0x168]
00488c70: cbz          r3, #0x488cd6
00488c72: ldr.w        r3, [r5, #0x16c]
00488c76: cbz          r3, #0x488cd6
00488c78: ldr.w        r0, [r5, #0x170]
00488c7c: cbz          r0, #0x488cd6
00488c7e: ldr.w        r4, [r5, #0x174]
00488c82: cbz          r4, #0x488cd6
00488c84: cmp          r6, #1
00488c86: bne          #0x488ca0
00488c88: lsls         r2, r7, #4
00488c8a: add          r3, r2
00488c8c: ldr          r3, [r3, #8]
00488c8e: str          r3, [r1, #8]
00488c90: ldr.w        r3, [r5, #0x16c]
00488c94: add          r3, r2
00488c96: ldr          r3, [r3, #4]
00488c98: str          r3, [r1, #4]
00488c9a: ldr.w        r3, [r5, #0x16c]
00488c9e: b            #0x488cd2
00488ca0: cmp          r6, #2
00488ca2: bne          #0x488cbc
00488ca4: lsls         r2, r7, #4
00488ca6: adds         r3, r2, r4
00488ca8: ldr          r3, [r3, #8]
00488caa: str          r3, [r1, #8]
00488cac: ldr.w        r3, [r5, #0x174]
00488cb0: add          r3, r2
00488cb2: ldr          r3, [r3, #4]
00488cb4: str          r3, [r1, #4]
00488cb6: ldr.w        r3, [r5, #0x174]
00488cba: b            #0x488cd2
00488cbc: lsls         r2, r7, #4
00488cbe: adds         r3, r2, r0
00488cc0: ldr          r3, [r3, #8]
00488cc2: str          r3, [r1, #8]
00488cc4: ldr.w        r3, [r5, #0x170]
00488cc8: add          r3, r2
00488cca: ldr          r3, [r3, #4]
00488ccc: str          r3, [r1, #4]
00488cce: ldr.w        r3, [r5, #0x170]
00488cd2: ldr          r3, [r3, r2]
00488cd4: str          r3, [r1]
00488cd6: ldr          r0, [sp, #0x1c]
00488cd8: ldr          r3, [r1, #0xc]
00488cda: ldrd         r2, r5, [r0, #0x10]
00488cde: mov          r4, r3
00488ce0: cmp          r3, r2
00488ce2: it           lt
00488ce4: movlt        r4, r2
00488ce6: cmp          r4, r5
00488ce8: bgt          #0x488cf2
00488cea: cmp          r3, r2
00488cec: bge          #0x488cf4
00488cee: mov          r3, r2
00488cf0: b            #0x488cf4
00488cf2: mov          r3, r5
00488cf4: ldr          r2, [r1, #0x10]
00488cf6: str          r3, [r1, #0xc]
00488cf8: cmp          r3, r2
00488cfa: it           lt
00488cfc: movlt        r3, r2
00488cfe: str          r3, [r1, #0x10]
00488d00: ldr          r3, [r1]
00488d02: ldr          r2, [r0, #4]
00488d04: ldr          r0, [r0, #0xc]
00488d06: mov          r4, r3
00488d08: cmp          r3, r2
00488d0a: it           lt
00488d0c: movlt        r4, r2
00488d0e: cmp          r4, r0
00488d10: bgt          #0x488d1a
00488d12: cmp          r3, r2
00488d14: bge          #0x488d1c
00488d16: mov          r3, r2
00488d18: b            #0x488d1c
00488d1a: mov          r3, r0
00488d1c: ldr          r2, [r1, #4]
00488d1e: str          r3, [r1]
00488d20: cmp          r3, r2
00488d22: it           lt
00488d24: movlt        r3, r2
00488d26: ldr          r2, [r1, #8]
00488d28: str          r3, [r1, #4]
00488d2a: cmp          r3, r2
00488d2c: blt          #0x488d34
00488d2e: str          r3, [r1, #8]
00488d30: pop.w        {r4, r5, r6, r7, fp, pc}
00488d34: str          r2, [r1, #8]
00488d36: pop.w        {r4, r5, r6, r7, fp, pc}
