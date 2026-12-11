00459b0c: push.w       {r4, r5, r6, r7, fp, lr}
00459b10: add.w        fp, sp, #0x10
00459b14: sub          sp, #0x20
00459b16: mov          r4, r0
00459b18: ldr          r3, [r4, #0x10]
00459b1a: mov          r5, r2
00459b1c: mov          r6, r1
00459b1e: ldr.w        r7, [r3, #0x154]
00459b22: cbnz         r7, #0x459b2e
00459b24: mvn          r0, #0x104
00459b28: add          sp, #0x20
00459b2a: pop.w        {r4, r5, r6, r7, fp, pc}
00459b2e: add.w        r3, r3, #0x1a20
00459b32: ldr          r2, [r3]
00459b34: ldr          r3, [r2, #0x60]
00459b36: cmp          r3, #0
00459b38: beq          #0x459c1c
00459b3a: ldr          r3, [r2, #0x58]
00459b3c: cmp          r3, #0
00459b3e: beq          #0x459c1c
00459b40: ldr          r3, [r2, #0x54]
00459b42: cmp          r3, #4
00459b44: bne          #0x459c1c
00459b46: ldr          r1, [r4, #0x18]
00459b48: add.w        r0, r2, #0x50
00459b4c: bl           #0x45b7b8
00459b50: cmp          r0, #0
00459b52: bne          #0x459b28
00459b54: ldr          r1, [r4, #0x18]
00459b56: ldrb         r3, [r1, #0x14]
00459b58: cbz          r3, #0x459b76
00459b5a: ldr          r3, [r1, #0x10]
00459b5c: ldr          r2, [r1, #0x2c]
00459b5e: mov          r0, r5
00459b60: str          r3, [sp, #8]
00459b62: ldr          r3, [r1, #0xc]
00459b64: str          r3, [sp, #4]
00459b66: ldr          r3, [r1, #0x38]
00459b68: str          r3, [sp]
00459b6a: ldrd         r1, r3, [r1, #0x30]
00459b6e: bl           #0x4a2900
00459b72: cmp          r0, #0
00459b74: bne          #0x459b28
00459b76: ldr          r3, [r7, #4]
00459b78: cbz          r3, #0x459ba2
00459b7a: add.w        r2, r5, #0x1c
00459b7e: str          r2, [sp, #0xc]
00459b80: add.w        r2, r5, #0x1e
00459b84: str          r2, [sp, #8]
00459b86: add.w        r2, r5, #0x1a
00459b8a: str          r2, [sp, #4]
00459b8c: add.w        r2, r5, #0x18
00459b90: ldrh         r1, [r6, #0x14]
00459b92: str          r2, [sp]
00459b94: ldrh         r2, [r6, #0x18]
00459b96: bl           #0x44a4fc
00459b9a: cbz          r0, #0x459bac
00459b9c: add          sp, #0x20
00459b9e: pop.w        {r4, r5, r6, r7, fp, pc}
00459ba2: movs         r3, #0x3f
00459ba4: strh         r3, [r5, #0x18]
00459ba6: strh         r3, [r5, #0x1a]
00459ba8: strh         r3, [r5, #0x1e]
00459baa: strh         r3, [r5, #0x1c]
00459bac: ldr          r1, [r4, #0x10]
00459bae: mov          r0, r1
00459bb0: bl           #0x4446b8
00459bb4: movs         r2, #0
00459bb6: strd         r2, r2, [sp, #0x10]
00459bba: strd         r2, r2, [sp, #0x18]
00459bbe: add          r2, sp, #0x18
00459bc0: str          r2, [sp, #4]
00459bc2: add          r2, sp, #0x10
00459bc4: str          r2, [sp]
00459bc6: movw         r2, #0x1cc1
00459bca: ldrsb        r2, [r1, r2]
00459bcc: ldrh         r1, [r6, #0x14]
00459bce: ldrh         r4, [r6, #0x18]
00459bd0: mov          r3, r0
00459bd2: umull        r4, r1, r4, r1
00459bd6: lsrs         r1, r4, #8
00459bd8: mov          r0, r7
00459bda: bl           #0x449cdc
00459bde: cmp          r0, #0
00459be0: bne          #0x459b28
00459be2: ldr          r3, [sp, #0x10]
00459be4: movs         r0, #0
00459be6: str          r3, [r5, #0x20]
00459be8: ldr          r3, [sp, #0x18]
00459bea: str          r3, [r5, #0x24]
00459bec: ldr.w        r3, [r6, #0x6e8]
00459bf0: str          r3, [r5, #0x28]
00459bf2: ldr.w        r3, [r6, #0x6ec]
00459bf6: str          r3, [r5, #0x2c]
00459bf8: ldr.w        r3, [r6, #0x6f0]
00459bfc: str          r3, [r5, #0x30]
00459bfe: ldrh         r3, [r6, #0x1c]
00459c00: strh         r3, [r5, #0x34]
00459c02: ldrh         r3, [r6, #0x20]
00459c04: strh         r3, [r5, #0x36]
00459c06: ldr          r3, [r6, #0x44]
00459c08: str          r3, [r5, #0x38]
00459c0a: ldr          r3, [r6, #0xc]
00459c0c: str          r3, [r5, #0x3c]
00459c0e: ldrb.w       r3, [r6, #0x30]
00459c12: strb.w       r3, [r5, #0x40]
00459c16: add          sp, #0x20
00459c18: pop.w        {r4, r5, r6, r7, fp, pc}
00459c1c: ldr          r0, [pc, #4] ; literal 0xfffffefe
00459c1e: add          sp, #0x20
00459c20: pop.w        {r4, r5, r6, r7, fp, pc}
