101e1b0c: push.w       {r4, r5, r6, r7, r8, fp, lr}
101e1b10: add.w        fp, sp, #0x14
101e1b14: sub          sp, #0x44
101e1b16: mov          r4, r0
101e1b18: ldr          r6, [r4, #0x34]
101e1b1a: movs         r7, #0
101e1b1c: mov          r8, r2
101e1b1e: mov          r5, r1
101e1b20: cbz          r6, #0x101e1b3a
101e1b22: movs         r1, #1
101e1b24: mov          r0, r6
101e1b26: bl           #0x100a7ef8
101e1b2a: cbz          r0, #0x101e1b3a
101e1b2c: ldrb.w       r3, [r6, #0x28]
101e1b30: mov          r7, r6
101e1b32: cbz          r3, #0x101e1b3a
101e1b34: ldr          r3, [r6, #0x10]
101e1b36: adds         r3, r3, #1
101e1b38: str          r3, [r6, #0x10]
101e1b3a: movw         r3, #0x6198
101e1b3e: movt         r3, #0x1024
101e1b42: add          r0, sp, #0x20
101e1b44: ldr          r3, [r3]
101e1b46: blx          r3
101e1b48: ldr          r2, [sp, #0x34]
101e1b4a: ldr          r0, [r4, #0x34]
101e1b4c: str.w        r2, [r4, #0x180]
101e1b50: cbz          r0, #0x101e1b76
101e1b52: ldrb.w       r3, [r0, #0x28]
101e1b56: cbz          r3, #0x101e1b76
101e1b58: movs         r3, #2
101e1b5a: str          r3, [sp, #0x10]
101e1b5c: movs         r3, #1
101e1b5e: str          r3, [sp, #8]
101e1b60: movs         r3, #9
101e1b62: str          r3, [sp]
101e1b64: str          r2, [sp, #0x14]
101e1b66: movs         r3, #3
101e1b68: movs         r2, #3
101e1b6a: movs         r1, #1
101e1b6c: str.w        r8, [sp, #0xc]
101e1b70: str          r5, [sp, #4]
101e1b72: bl           #0x100a6ed8
101e1b76: cbnz         r5, #0x101e1b7c
101e1b78: ldr          r0, [pc, #0x1dc] ; 0xfffffefa
101e1b7a: b            #0x101e1d40
101e1b7c: ldr          r3, [r4, #4]
101e1b7e: cmp          r3, #0
101e1b80: bne.w        #0x101e1d3e
101e1b84: str          r5, [r4, #4]
101e1b86: strb.w       r8, [r4, #8]
101e1b8a: cmp.w        r8, #0
101e1b8e: bne          #0x101e1bb8
101e1b90: cmp          r5, #1
101e1b92: beq          #0x101e1bb8
101e1b94: cmp          r5, #2
101e1b96: beq          #0x101e1ba4
101e1b98: cmp          r5, #3
101e1b9a: beq          #0x101e1ba0
101e1b9c: ldr          r0, [pc, #0x1b8] ; 0xfffffefa
101e1b9e: b            #0x101e1d40
101e1ba0: movs         r1, #2
101e1ba2: b            #0x101e1ba6
101e1ba4: movs         r1, #0
101e1ba6: mov.w        r3, #0x158
101e1baa: add.w        r2, r4, #0x38
101e1bae: bl           #0x101e38f4
101e1bb2: cmp          r0, #0
101e1bb4: bne.w        #0x101e1d40
101e1bb8: ldrb         r3, [r4, #8]
101e1bba: cmp          r3, #1
101e1bbc: bne          #0x101e1bfe
101e1bbe: movw         r3, #0x60e0
101e1bc2: movt         r3, #0x1024
101e1bc6: movs         r0, #0xc
101e1bc8: ldr          r3, [r3]
101e1bca: blx          r3
101e1bcc: cmp          r0, #0
101e1bce: beq.w        #0x101e1d04
101e1bd2: movw         r3, #0xa780
101e1bd6: movt         r3, #0x102e
101e1bda: str          r3, [r0]
101e1bdc: movs         r3, #0
101e1bde: strd         r3, r3, [r0, #4]
101e1be2: ldr.w        r5, [r4, #0x120]
101e1be6: str.w        r0, [r4, #0x18c]
101e1bea: cbz          r5, #0x101e1bfe
101e1bec: movs         r1, #6
101e1bee: str          r5, [r0, #8]
101e1bf0: bl           #0x100ec80c
101e1bf4: cmp          r0, #0
101e1bf6: bne.w        #0x101e1d40
101e1bfa: movs         r3, #6
101e1bfc: str          r3, [r5, #8]
101e1bfe: mov          r0, r4
101e1c00: bl           #0x101e2fe0
101e1c04: cmp          r0, #0
101e1c06: bne.w        #0x101e1d40
101e1c0a: mov          r0, r4
101e1c0c: bl           #0x101e2ecc
101e1c10: cmp          r0, #0
101e1c12: bne.w        #0x101e1d40
101e1c16: mov          r0, r4
101e1c18: bl           #0x101e2e3c
101e1c1c: cmp          r0, #0
101e1c1e: bne.w        #0x101e1d40
101e1c22: ldrd         r0, r5, [r4, #0x2c]
101e1c26: ldr          r2, [r4, #0x28]
101e1c28: ldr          r1, [r4, #0x20]
101e1c2a: ldr          r3, [r5, #0x10]
101e1c2c: cmp          r3, #0
101e1c2e: bne.w        #0x101e1d3e
101e1c32: ldr          r3, [r5, #0x14]
101e1c34: cmp          r3, #0
101e1c36: bne.w        #0x101e1d3e
101e1c3a: ldr          r3, [r5, #0x18]
101e1c3c: cmp          r3, #0
101e1c3e: bne          #0x101e1d3e
101e1c40: cmp          r0, #0
101e1c42: beq          #0x101e1b9c
101e1c44: cmp          r1, #0
101e1c46: beq          #0x101e1b9c
101e1c48: cmp          r2, #0
101e1c4a: beq          #0x101e1b9c
101e1c4c: movs         r3, #0
101e1c4e: str          r3, [sp, #0x18]
101e1c50: ldr.w        r3, [r5, #0x348]
101e1c54: strd         r0, r1, [r5, #0x10]
101e1c58: str          r2, [r5, #0x18]
101e1c5a: mov          r0, r3
101e1c5c: ldr          r3, [r3]
101e1c5e: movw         r1, #0x79e8
101e1c62: movt         r1, #0x102d
101e1c66: add          r2, sp, #0x18
101e1c68: ldr          r3, [r3, #0x14]
101e1c6a: blx          r3
101e1c6c: cmp          r0, #0
101e1c6e: bne          #0x101e1d40
101e1c70: ldr          r3, [r5, #0x18]
101e1c72: ldr          r1, [sp, #0x18]
101e1c74: mov          r0, r3
101e1c76: ldr          r3, [r3]
101e1c78: ldr          r3, [r3, #8]
101e1c7a: blx          r3
101e1c7c: cmp          r0, #0
101e1c7e: bne          #0x101e1d40
101e1c80: ldrb         r3, [r4, #8]
101e1c82: cmp          r3, #1
101e1c84: bne          #0x101e1d3a
101e1c86: ldr          r1, [pc, #0xd4] ; 0x101d0
101e1c88: ldr          r0, [r4, #0x20]
101e1c8a: bl           #0x10041624
101e1c8e: ldr          r0, [r4, #0x20]
101e1c90: bl           #0x100401e0
101e1c94: ldrh         r2, [r0, #0x14]
101e1c96: movw         r3, #0x1a64
101e1c9a: mov          r1, r0
101e1c9c: str          r2, [r4, r3]
101e1c9e: ldrh         r2, [r0, #0x1c]
101e1ca0: ldrh         r3, [r0, #0x18]
101e1ca2: mul          r3, r2, r3
101e1ca6: asrs         r2, r3, #8
101e1ca8: movw         r3, #0x1a68
101e1cac: str          r2, [r4, r3]
101e1cae: ldrh         r2, [r0, #0x18]
101e1cb0: adds         r3, r3, #4
101e1cb2: str          r2, [r4, r3]
101e1cb4: ldrh         r2, [r0, #0x1c]
101e1cb6: movw         r3, #0x1a70
101e1cba: str          r2, [r4, r3]
101e1cbc: ldr          r2, [r0, #0xc]
101e1cbe: add.w        r3, r4, #0x1a60
101e1cc2: str          r2, [r3]
101e1cc4: ldr          r3, [r4, #0x1c]
101e1cc6: mov          r0, r3
101e1cc8: ldr          r3, [r3]
101e1cca: ldr          r3, [r3, #0xc]
101e1ccc: blx          r3
101e1cce: ldr          r0, [r4, #0x20]
101e1cd0: bl           #0x10043f6c
101e1cd4: ldr          r3, [r4, #0x1c]
101e1cd6: mov          r1, r0
101e1cd8: mov          r0, r3
101e1cda: ldr          r3, [r3]
101e1cdc: ldr          r3, [r3, #0x14]
101e1cde: blx          r3
101e1ce0: ldr          r0, [r4, #0x24]
101e1ce2: bl           #0x10091fd4
101e1ce6: ldr          r3, [r4, #0x1c]
101e1ce8: mov          r1, r0
101e1cea: mov          r0, r3
101e1cec: ldr          r3, [r3]
101e1cee: ldr          r3, [r3, #0x40]
101e1cf0: blx          r3
101e1cf2: ldr          r3, [r4, #4]
101e1cf4: cmp          r3, #1
101e1cf6: beq          #0x101e1d3a
101e1cf8: cmp          r3, #2
101e1cfa: beq          #0x101e1d20
101e1cfc: cmp          r3, #3
101e1cfe: beq          #0x101e1d0a
101e1d00: ldr          r0, [pc, #0x54] ; 0xfffffefa
101e1d02: b            #0x101e1d40
101e1d04: mvn          r0, #0x102
101e1d08: b            #0x101e1d40
101e1d0a: cmn.w        r4, #0x38
101e1d0e: beq          #0x101e1d36
101e1d10: movs         r0, #2
101e1d12: mov.w        r2, #0x158
101e1d16: add.w        r1, r4, #0x38
101e1d1a: bl           #0x101ebe10
101e1d1e: b            #0x101e1d38
101e1d20: cmn.w        r4, #0x38
101e1d24: beq          #0x101e1d36
101e1d26: movs         r0, #0
101e1d28: mov.w        r2, #0x158
101e1d2c: add.w        r1, r4, #0x38
101e1d30: bl           #0x101ebe10
101e1d34: b            #0x101e1d38
101e1d36: ldr          r0, [pc, #0x20] ; 0xfffffefa
101e1d38: cbnz         r0, #0x101e1d40
101e1d3a: movs         r0, #0
101e1d3c: b            #0x101e1d40
101e1d3e: ldr          r0, [pc, #0x14] ; 0xfffffefe
101e1d40: cbz          r7, #0x101e1d4e
101e1d42: ldrb.w       r3, [r7, #0x28]
101e1d46: cbz          r3, #0x101e1d4e
101e1d48: ldr          r3, [r7, #0x10]
101e1d4a: subs         r3, r3, #1
101e1d4c: str          r3, [r7, #0x10]
101e1d4e: add          sp, #0x44
101e1d50: pop.w        {r4, r5, r6, r7, r8, fp, pc}
