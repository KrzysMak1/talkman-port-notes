004d697c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004d6980: add.w        fp, sp, #0x1c
004d6984: sub          sp, #0x14
004d6986: ldr.w        lr, [r0, #0xdc]
004d698a: strd         r3, r2, [sp, #8]
004d698e: mov          r8, r0
004d6990: ldr.w        r4, [lr, #0xc]
004d6994: ldr.w        sl, [sp, #0x3c]
004d6998: ldr          r3, [sp, #0x38]
004d699a: movs         r5, #1
004d699c: movs         r0, #0
004d699e: cmp          r4, #0
004d69a0: mov          sb, r1
004d69a2: mvn          r7, #0
004d69a6: beq.w        #0x4d6b3a
004d69aa: str          r0, [r2]
004d69ac: ldr          r2, [sp, #8]
004d69ae: ldr          r6, [sp, #0x44]
004d69b0: mov          r4, r7
004d69b2: str          r7, [r2]
004d69b4: mov          r5, r7
004d69b6: str.w        r7, [sl]
004d69ba: movs         r1, #0x3a
004d69bc: movw         r7, #0x1964
004d69c0: str          r0, [r3]
004d69c2: cbz          r6, #0x4d6a20
004d69c4: mvns         r0, r0
004d69c6: cmp          r6, r0
004d69c8: beq          #0x4d6a1e
004d69ca: movw         r3, #0x1195
004d69ce: sub.w        r2, sb, r3
004d69d2: movw         r3, #0x5da
004d69d6: cmp          r2, r3
004d69d8: bhi          #0x4d6a1e
004d69da: cmn          r6, r1
004d69dc: blt          #0x4d69ea
004d69de: cmp          r6, #0x3a
004d69e0: bgt          #0x4d69ee
004d69e2: movs         r0, #0
004d69e4: strb.w       r0, [r8, #0x134]
004d69e8: b            #0x4d6a20
004d69ea: cmp          r6, #0x3a
004d69ec: ble          #0x4d69f6
004d69ee: ldrb.w       r3, [r8, #0x134]
004d69f2: cmp          r3, #1
004d69f4: beq          #0x4d6a1e
004d69f6: cmp          r6, #0x42
004d69f8: bgt          #0x4d6a1e
004d69fa: cmn.w        r6, #0x42
004d69fe: bge          #0x4d6a0c
004d6a00: movs         r3, #1
004d6a02: movs         r4, #4
004d6a04: strb.w       r3, [r8, #0x134]
004d6a08: movs         r5, #5
004d6a0a: b            #0x4d6a7a
004d6a0c: cmn          r6, r1
004d6a0e: bge          #0x4d6a1e
004d6a10: ldrb.w       r3, [r8, #0x134]
004d6a14: cmp          r3, #1
004d6a16: bne          #0x4d6a1e
004d6a18: movs         r4, #4
004d6a1a: movs         r5, #5
004d6a1c: b            #0x4d6a7a
004d6a1e: movs         r0, #0
004d6a20: cmp.w        sb, #1
004d6a24: ble          #0x4d6a84
004d6a26: cmp          sb, r7
004d6a28: bge          #0x4d6a7a
004d6a2a: ldr          r2, [sp, #0x40]
004d6a2c: cmn          r2, r1
004d6a2e: blt          #0x4d6a3a
004d6a30: cmp          r2, #0x3a
004d6a32: bgt          #0x4d6a3e
004d6a34: strb.w       r0, [r8, #0x134]
004d6a38: b            #0x4d6a7a
004d6a3a: cmp          r2, #0x3a
004d6a3c: ble          #0x4d6a4c
004d6a3e: ldrb.w       r3, [r8, #0x134]
004d6a42: cmp          r3, #1
004d6a44: bne          #0x4d6a4c
004d6a46: movs         r4, #2
004d6a48: movs         r5, #3
004d6a4a: b            #0x4d6a7a
004d6a4c: cmp          r2, #0x42
004d6a4e: ble          #0x4d6a5c
004d6a50: movs         r3, #1
004d6a52: movs         r4, #2
004d6a54: strb.w       r3, [r8, #0x134]
004d6a58: movs         r5, #3
004d6a5a: b            #0x4d6a7a
004d6a5c: cmn.w        r2, #0x42
004d6a60: bge          #0x4d6a6a
004d6a62: movs         r3, #1
004d6a64: strb.w       r3, [r8, #0x134]
004d6a68: b            #0x4d6a76
004d6a6a: cmn          r2, r1
004d6a6c: bge          #0x4d6a7a
004d6a6e: ldrb.w       r3, [r8, #0x134]
004d6a72: cmp          r3, #1
004d6a74: bne          #0x4d6a7a
004d6a76: movs         r4, #0
004d6a78: movs         r5, #1
004d6a7a: cmp.w        sb, #1
004d6a7e: ble          #0x4d6a84
004d6a80: cmp          sb, r7
004d6a82: blt          #0x4d6a8a
004d6a84: movs         r3, #0
004d6a86: strb.w       r3, [r8, #0x134]
004d6a8a: mvn          r7, #0
004d6a8e: cmp          r4, r7
004d6a90: ble          #0x4d6b26
004d6a92: cmp          r5, r7
004d6a94: ble          #0x4d6b26
004d6a96: ldrb.w       r3, [lr]
004d6a9a: cmp          r4, r3
004d6a9c: bge          #0x4d6b26
004d6a9e: cmp          r5, r3
004d6aa0: bge          #0x4d6b26
004d6aa2: ldr.w        r1, [lr, #0xc]
004d6aa6: ldr.w        r6, [r1, r4, lsl #2]
004d6aaa: mov          r0, r6
004d6aac: bl           #0x4d35ec
004d6ab0: ldr.w        r1, [r1, r5, lsl #2]
004d6ab4: mov          r2, r0
004d6ab6: mov          r0, r1
004d6ab8: bl           #0x4d35ec
004d6abc: cbz          r2, #0x4d6afc
004d6abe: ldr          r3, [sp, #0xc]
004d6ac0: movw         r2, #0xa470
004d6ac4: movt         r2, #0x5d
004d6ac8: str          r6, [r3]
004d6aca: add.w        r3, r4, r4, lsl #1
004d6ace: add.w        r3, r2, r3, lsl #2
004d6ad2: ldr          r3, [r3, #4]
004d6ad4: ldr          r4, [sp, #8]
004d6ad6: str          r3, [r4]
004d6ad8: ldr          r3, [sp, #0x38]
004d6ada: cbz          r0, #0x4d6af0
004d6adc: str          r1, [r3]
004d6ade: add.w        r3, r5, r5, lsl #1
004d6ae2: add.w        r3, r2, r3, lsl #2
004d6ae6: ldr          r3, [r3, #4]
004d6ae8: movs         r5, #0
004d6aea: str.w        r3, [sl]
004d6aee: b            #0x4d6b3c
004d6af0: movs         r2, #0
004d6af2: str          r2, [r3]
004d6af4: str.w        r7, [sl]
004d6af8: movs         r5, #0
004d6afa: b            #0x4d6b3c
004d6afc: cbz          r0, #0x4d6b26
004d6afe: ldr          r3, [sp, #0xc]
004d6b00: movs         r2, #0
004d6b02: str          r2, [r3]
004d6b04: ldr          r3, [sp, #8]
004d6b06: movw         r2, #0xa470
004d6b0a: movt         r2, #0x5d
004d6b0e: str          r7, [r3]
004d6b10: ldr          r3, [sp, #0x38]
004d6b12: str          r1, [r3]
004d6b14: add.w        r3, r5, r5, lsl #1
004d6b18: add.w        r3, r2, r3, lsl #2
004d6b1c: ldr          r3, [r3, #4]
004d6b1e: movs         r5, #0
004d6b20: str.w        r3, [sl]
004d6b24: b            #0x4d6b3a
004d6b26: ldr          r3, [sp, #0xc]
004d6b28: movs         r2, #0
004d6b2a: str.w        r7, [sl]
004d6b2e: str          r2, [r3]
004d6b30: ldr          r3, [sp, #8]
004d6b32: movs         r5, #1
004d6b34: str          r7, [r3]
004d6b36: ldr          r3, [sp, #0x38]
004d6b38: str          r2, [r3]
004d6b3a: ldr          r4, [sp, #8]
004d6b3c: ldr.w        r3, [sl]
004d6b40: ldr          r6, [sp, #0xc]
004d6b42: ldr          r2, [r4]
004d6b44: str          r3, [sp]
004d6b46: ldr          r3, [sp, #0x38]
004d6b48: ldr          r1, [r6]
004d6b4a: movw         r0, #0xa78
004d6b4e: movt         r0, #0x58
004d6b52: ldr          r3, [r3]
004d6b54: str          r5, [sp, #4]
004d6b56: bl           #0x442b80
004d6b5a: cmp          r5, #0
004d6b5c: beq.w        #0x4d6c74
004d6b60: ldr.w        r3, [r8, #0xdc]
004d6b64: ldr          r7, [r3, #0xc]
004d6b66: cmp          r7, #0
004d6b68: beq.w        #0x4d6c74
004d6b6c: ldrb         r2, [r3, #1]
004d6b6e: ldrb         r3, [r3]
004d6b70: movw         lr, #0xa470
004d6b74: movt         lr, #0x5d
004d6b78: movs         r1, #0
004d6b7a: subs         r6, r3, r2
004d6b7c: movs         r5, #0
004d6b7e: cmp          r6, #0
004d6b80: ble          #0x4d6bbc
004d6b82: mov          r0, lr
004d6b84: ldr          r4, [r0, #4]
004d6b86: cmp          r4, sb
004d6b88: bgt          #0x4d6bbc
004d6b8a: ldr.w        r3, [r8, #0xdc]
004d6b8e: ldr          r3, [r3, #0xc]
004d6b90: ldr.w        r2, [r3, r1, lsl #2]
004d6b94: ldr          r3, [r2, #0x1c]
004d6b96: cbz          r3, #0x4d6bb0
004d6b98: ldr          r3, [r2, #0x20]
004d6b9a: cbz          r3, #0x4d6bb0
004d6b9c: ldr          r3, [r2, #0x14]
004d6b9e: cbz          r3, #0x4d6bb0
004d6ba0: ldr          r3, [r2, #0x18]
004d6ba2: cbz          r3, #0x4d6bb0
004d6ba4: ldrh         r3, [r2]
004d6ba6: cbz          r3, #0x4d6bb0
004d6ba8: ldrh         r3, [r2, #2]
004d6baa: cmp          r3, #0
004d6bac: it           ne
004d6bae: movne        r5, r1
004d6bb0: cmp          r4, sb
004d6bb2: bge          #0x4d6bbc
004d6bb4: adds         r1, r1, #1
004d6bb6: adds         r0, #0xc
004d6bb8: cmp          r1, r6
004d6bba: blt          #0x4d6b84
004d6bbc: mov          r4, r5
004d6bbe: mov          r1, r5
004d6bc0: cmp          r5, r6
004d6bc2: bge          #0x4d6c00
004d6bc4: add.w        r3, r5, r5, lsl #1
004d6bc8: add.w        r0, lr, r3, lsl #2
004d6bcc: ldr          r3, [r0, #4]
004d6bce: cmp          r3, sb
004d6bd0: blt          #0x4d6bf4
004d6bd2: ldr.w        r3, [r8, #0xdc]
004d6bd6: ldr          r3, [r3, #0xc]
004d6bd8: ldr.w        r2, [r3, r1, lsl #2]
004d6bdc: ldr          r3, [r2, #0x1c]
004d6bde: cbz          r3, #0x4d6bf4
004d6be0: ldr          r3, [r2, #0x20]
004d6be2: cbz          r3, #0x4d6bf4
004d6be4: ldr          r3, [r2, #0x14]
004d6be6: cbz          r3, #0x4d6bf4
004d6be8: ldr          r3, [r2, #0x18]
004d6bea: cbz          r3, #0x4d6bf4
004d6bec: ldrh         r3, [r2]
004d6bee: cbz          r3, #0x4d6bf4
004d6bf0: ldrh         r3, [r2, #2]
004d6bf2: cbnz         r3, #0x4d6bfe
004d6bf4: adds         r1, r1, #1
004d6bf6: adds         r0, #0xc
004d6bf8: cmp          r1, r6
004d6bfa: blt          #0x4d6bcc
004d6bfc: b            #0x4d6c00
004d6bfe: mov          r4, r1
004d6c00: ldr.w        r2, [r7, r5, lsl #2]
004d6c04: ldr          r3, [r2, #0x1c]
004d6c06: cbz          r3, #0x4d6c36
004d6c08: ldr          r3, [r2, #0x20]
004d6c0a: cbz          r3, #0x4d6c36
004d6c0c: ldr          r3, [r2, #0x14]
004d6c0e: cbz          r3, #0x4d6c36
004d6c10: ldr          r3, [r2, #0x18]
004d6c12: cbz          r3, #0x4d6c36
004d6c14: ldrh         r3, [r2]
004d6c16: cbz          r3, #0x4d6c36
004d6c18: ldrh         r3, [r2, #2]
004d6c1a: cbz          r3, #0x4d6c36
004d6c1c: ldr          r3, [sp, #0xc]
004d6c1e: mvn          r0, #0
004d6c22: movs         r1, #0
004d6c24: str          r2, [r3]
004d6c26: add.w        r3, r5, r5, lsl #1
004d6c2a: add.w        r3, lr, r3, lsl #2
004d6c2e: ldr          r3, [r3, #4]
004d6c30: ldr          r2, [sp, #8]
004d6c32: str          r3, [r2]
004d6c34: b            #0x4d6c42
004d6c36: ldr          r3, [sp, #0xc]
004d6c38: movs         r1, #0
004d6c3a: mvns         r0, r1
004d6c3c: str          r1, [r3]
004d6c3e: ldr          r3, [sp, #8]
004d6c40: str          r0, [r3]
004d6c42: ldr.w        r2, [r7, r4, lsl #2]
004d6c46: ldr          r3, [r2, #0x1c]
004d6c48: cbz          r3, #0x4d6c9e
004d6c4a: ldr          r3, [r2, #0x20]
004d6c4c: cbz          r3, #0x4d6c9e
004d6c4e: ldr          r3, [r2, #0x14]
004d6c50: cbz          r3, #0x4d6c9e
004d6c52: ldr          r3, [r2, #0x18]
004d6c54: cbz          r3, #0x4d6c9e
004d6c56: ldrh         r3, [r2]
004d6c58: cbz          r3, #0x4d6c9e
004d6c5a: ldrh         r3, [r2, #2]
004d6c5c: cbz          r3, #0x4d6c9e
004d6c5e: ldr          r3, [sp, #0x38]
004d6c60: ldr          r6, [sp, #0xc]
004d6c62: str          r2, [r3]
004d6c64: add.w        r3, r4, r4, lsl #1
004d6c68: add.w        r3, lr, r3, lsl #2
004d6c6c: ldr          r3, [r3, #4]
004d6c6e: ldr          r4, [sp, #8]
004d6c70: str.w        r3, [sl]
004d6c74: ldr          r3, [sp, #0x38]
004d6c76: ldr          r2, [r6]
004d6c78: ldr          r1, [r4]
004d6c7a: movw         r0, #0xb28
004d6c7e: movt         r0, #0x58
004d6c82: bl           #0x442b80
004d6c86: ldr          r2, [r3]
004d6c88: ldr.w        r1, [sl]
004d6c8c: movw         r0, #0xaf4
004d6c90: movt         r0, #0x58
004d6c94: bl           #0x442b80
004d6c98: add          sp, #0x14
004d6c9a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d6c9e: ldr          r3, [sp, #0x38]
004d6ca0: ldrd         r4, r6, [sp, #8]
004d6ca4: str.w        r0, [sl]
004d6ca8: str          r1, [r3]
004d6caa: b            #0x4d6c76
