100b899c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100b89a0: add.w        fp, sp, #0x1c
100b89a4: bl           #0x10036108
100b89a8: sub          sp, #0x40
100b89aa: mov          r6, r0
100b89ac: ldr          r4, [r6, #0xc]
100b89ae: mov          r7, r1
100b89b0: mov          r8, r3
100b89b2: ldrd         r5, r3, [r7]
100b89b6: mov          r0, r4
100b89b8: ldr          r4, [r4]
100b89ba: ldr.w        sl, [sp, #0x6c]
100b89be: strd         r3, r5, [sp, #0x1c]
100b89c2: ldr          r4, [r4, #4]
100b89c4: movs         r3, #0
100b89c6: mov          sb, r2
100b89c8: str          r3, [sp, #0x18]
100b89ca: blx          r4
100b89cc: movw         r2, #0x7800
100b89d0: movt         r2, #0x102d
100b89d4: cbz          r0, #0x100b89ea
100b89d6: ldr          r1, [r0, #0x14]
100b89d8: cbz          r1, #0x100b89ea
100b89da: str          r1, [sp, #0x18]
100b89dc: mov          r0, r1
100b89de: ldr          r1, [r1]
100b89e0: ldr          r3, [sp, #0x1c]
100b89e2: str          r2, [sp]
100b89e4: ldr          r1, [r1, #0x28]
100b89e6: mov          r2, r5
100b89e8: blx          r1
100b89ea: movs         r3, #0
100b89ec: str          r3, [sp, #0x10]
100b89ee: ldr          r3, [r6, #0x18]
100b89f0: add          r2, sp, #0x10
100b89f2: mov          r1, r7
100b89f4: add.w        r0, r3, #0x14
100b89f8: ldr          r3, [r3, #0x14]
100b89fa: ldr          r3, [r3, #0xc]
100b89fc: blx          r3
100b89fe: cmp          r0, #0
100b8a00: beq.w        #0x100b8e44
100b8a04: ldr          r3, [sp, #0x10]
100b8a06: cmp          r3, #0
100b8a08: beq.w        #0x100b8e44
100b8a0c: movs         r2, #0
100b8a0e: str          r2, [sp, #0x14]
100b8a10: mov          r0, r3
100b8a12: ldr          r3, [r3]
100b8a14: add          r1, sp, #0x14
100b8a16: ldr          r3, [r3, #4]
100b8a18: blx          r3
100b8a1a: mov          r5, r0
100b8a1c: cbz          r5, #0x100b8a7e
100b8a1e: movs         r3, #0
100b8a20: add          r1, sp, #0x28
100b8a22: strb.w       r3, [sp, #0x28]
100b8a26: str.w        r3, [sp, #0x29]
100b8a2a: str.w        r3, [sp, #0x2d]
100b8a2e: str.w        r3, [sp, #0x31]
100b8a32: str.w        r3, [sp, #0x35]
100b8a36: strh.w       r3, [sp, #0x39]
100b8a3a: strb.w       r3, [sp, #0x3b]
100b8a3e: bl           #0x100b7898
100b8a42: ldr          r3, [r6, #0xc]
100b8a44: cmp          r3, #0
100b8a46: beq.w        #0x100b8ec6
100b8a4a: mov          r0, r3
100b8a4c: ldr          r3, [r3]
100b8a4e: ldr          r3, [r3, #4]
100b8a50: blx          r3
100b8a52: cmp          r0, #0
100b8a54: beq.w        #0x100b8ec6
100b8a58: ldr          r3, [r6, #0xc]
100b8a5a: mov          r0, r3
100b8a5c: ldr          r3, [r3]
100b8a5e: ldr          r3, [r3, #4]
100b8a60: blx          r3
100b8a62: ldr          r4, [r0, #4]
100b8a64: cmp          r4, #0
100b8a66: beq.w        #0x100b8ec6
100b8a6a: add          r3, sp, #0x28
100b8a6c: str          r3, [sp, #8]
100b8a6e: movw         r3, #0x780c
100b8a72: movt         r3, #0x102d
100b8a76: str          r3, [sp]
100b8a78: mov.w        r3, #0x192
100b8a7c: b            #0x100b8eac
100b8a7e: ldrb.w       r3, [sp, #0x70]
100b8a82: ldr          r2, [sp, #0x68]
100b8a84: ldr          r1, [sp, #0x14]
100b8a86: str          r3, [sp, #0xc]
100b8a88: ldr          r3, [sp, #0x10]
100b8a8a: mov          r0, r6
100b8a8c: str.w        sl, [sp, #4]
100b8a90: str          r3, [sp, #8]
100b8a92: mov          r3, sb
100b8a94: str.w        r8, [sp]
100b8a98: bl           #0x100b9b44
100b8a9c: mov          r5, r0
100b8a9e: cbz          r5, #0x100b8b00
100b8aa0: movs         r3, #0
100b8aa2: add          r1, sp, #0x28
100b8aa4: strb.w       r3, [sp, #0x28]
100b8aa8: str.w        r3, [sp, #0x29]
100b8aac: str.w        r3, [sp, #0x2d]
100b8ab0: str.w        r3, [sp, #0x31]
100b8ab4: str.w        r3, [sp, #0x35]
100b8ab8: strh.w       r3, [sp, #0x39]
100b8abc: strb.w       r3, [sp, #0x3b]
100b8ac0: bl           #0x100b7898
100b8ac4: ldr          r3, [r6, #0xc]
100b8ac6: cmp          r3, #0
100b8ac8: beq.w        #0x100b8ec6
100b8acc: mov          r0, r3
100b8ace: ldr          r3, [r3]
100b8ad0: ldr          r3, [r3, #4]
100b8ad2: blx          r3
100b8ad4: cmp          r0, #0
100b8ad6: beq.w        #0x100b8ec6
100b8ada: ldr          r3, [r6, #0xc]
100b8adc: mov          r0, r3
100b8ade: ldr          r3, [r3]
100b8ae0: ldr          r3, [r3, #4]
100b8ae2: blx          r3
100b8ae4: ldr          r4, [r0, #4]
100b8ae6: cmp          r4, #0
100b8ae8: beq.w        #0x100b8ec6
100b8aec: add          r3, sp, #0x28
100b8aee: str          r3, [sp, #8]
100b8af0: movw         r3, #0x780c
100b8af4: movt         r3, #0x102d
100b8af8: str          r3, [sp]
100b8afa: movw         r3, #0x197
100b8afe: b            #0x100b8eac
100b8b00: ldr          r3, [r6, #8]
100b8b02: ldrd         r1, r2, [sp, #0x10]
100b8b06: mov          r0, r3
100b8b08: ldr          r3, [r3]
100b8b0a: ldr          r3, [r3, #0x2c]
100b8b0c: blx          r3
100b8b0e: mov          r5, r0
100b8b10: cbz          r5, #0x100b8b72
100b8b12: movs         r3, #0
100b8b14: add          r1, sp, #0x28
100b8b16: strb.w       r3, [sp, #0x28]
100b8b1a: str.w        r3, [sp, #0x29]
100b8b1e: str.w        r3, [sp, #0x2d]
100b8b22: str.w        r3, [sp, #0x31]
100b8b26: str.w        r3, [sp, #0x35]
100b8b2a: strh.w       r3, [sp, #0x39]
100b8b2e: strb.w       r3, [sp, #0x3b]
100b8b32: bl           #0x100b7898
100b8b36: ldr          r3, [r6, #0xc]
100b8b38: cmp          r3, #0
100b8b3a: beq.w        #0x100b8ec6
100b8b3e: mov          r0, r3
100b8b40: ldr          r3, [r3]
100b8b42: ldr          r3, [r3, #4]
100b8b44: blx          r3
100b8b46: cmp          r0, #0
100b8b48: beq.w        #0x100b8ec6
100b8b4c: ldr          r3, [r6, #0xc]
100b8b4e: mov          r0, r3
100b8b50: ldr          r3, [r3]
100b8b52: ldr          r3, [r3, #4]
100b8b54: blx          r3
100b8b56: ldr          r4, [r0, #4]
100b8b58: cmp          r4, #0
100b8b5a: beq.w        #0x100b8ec6
100b8b5e: add          r3, sp, #0x28
100b8b60: str          r3, [sp, #8]
100b8b62: movw         r3, #0x780c
100b8b66: movt         r3, #0x102d
100b8b6a: str          r3, [sp]
100b8b6c: movw         r3, #0x19d
100b8b70: b            #0x100b8eac
100b8b72: ldr          r3, [sp, #0x10]
100b8b74: mov          r0, r3
100b8b76: ldr          r3, [r3]
100b8b78: ldr          r3, [r3, #0x3c]
100b8b7a: blx          r3
100b8b7c: ldr          r3, [r6, #8]
100b8b7e: ldrd         r1, r2, [sp, #0x10]
100b8b82: mov          r0, r3
100b8b84: ldr          r3, [r3]
100b8b86: ldr          r3, [r3, #0x18]
100b8b88: blx          r3
100b8b8a: mov          r5, r0
100b8b8c: cbz          r5, #0x100b8bee
100b8b8e: movs         r3, #0
100b8b90: add          r1, sp, #0x28
100b8b92: strb.w       r3, [sp, #0x28]
100b8b96: str.w        r3, [sp, #0x29]
100b8b9a: str.w        r3, [sp, #0x2d]
100b8b9e: str.w        r3, [sp, #0x31]
100b8ba2: str.w        r3, [sp, #0x35]
100b8ba6: strh.w       r3, [sp, #0x39]
100b8baa: strb.w       r3, [sp, #0x3b]
100b8bae: bl           #0x100b7898
100b8bb2: ldr          r3, [r6, #0xc]
100b8bb4: cmp          r3, #0
100b8bb6: beq.w        #0x100b8ec6
100b8bba: mov          r0, r3
100b8bbc: ldr          r3, [r3]
100b8bbe: ldr          r3, [r3, #4]
100b8bc0: blx          r3
100b8bc2: cmp          r0, #0
100b8bc4: beq.w        #0x100b8ec6
100b8bc8: ldr          r3, [r6, #0xc]
100b8bca: mov          r0, r3
100b8bcc: ldr          r3, [r3]
100b8bce: ldr          r3, [r3, #4]
100b8bd0: blx          r3
100b8bd2: ldr          r4, [r0, #4]
100b8bd4: cmp          r4, #0
100b8bd6: beq.w        #0x100b8ec6
100b8bda: add          r3, sp, #0x28
100b8bdc: str          r3, [sp, #8]
100b8bde: movw         r3, #0x780c
100b8be2: movt         r3, #0x102d
100b8be6: str          r3, [sp]
100b8be8: movw         r3, #0x1a7
100b8bec: b            #0x100b8eac
100b8bee: ldr          r3, [r6, #4]
100b8bf0: cbnz         r3, #0x100b8c6c
100b8bf2: ldr          r3, [r6, #8]
100b8bf4: ldrd         r1, r2, [sp, #0x10]
100b8bf8: mov          r0, r3
100b8bfa: ldr          r3, [r3]
100b8bfc: ldr          r3, [r3, #0x1c]
100b8bfe: blx          r3
100b8c00: mov          r5, r0
100b8c02: cbz          r5, #0x100b8c64
100b8c04: movs         r3, #0
100b8c06: add          r1, sp, #0x28
100b8c08: strb.w       r3, [sp, #0x28]
100b8c0c: str.w        r3, [sp, #0x29]
100b8c10: str.w        r3, [sp, #0x2d]
100b8c14: str.w        r3, [sp, #0x31]
100b8c18: str.w        r3, [sp, #0x35]
100b8c1c: strh.w       r3, [sp, #0x39]
100b8c20: strb.w       r3, [sp, #0x3b]
100b8c24: bl           #0x100b7898
100b8c28: ldr          r3, [r6, #0xc]
100b8c2a: cmp          r3, #0
100b8c2c: beq.w        #0x100b8ec6
100b8c30: mov          r0, r3
100b8c32: ldr          r3, [r3]
100b8c34: ldr          r3, [r3, #4]
100b8c36: blx          r3
100b8c38: cmp          r0, #0
100b8c3a: beq.w        #0x100b8ec6
100b8c3e: ldr          r3, [r6, #0xc]
100b8c40: mov          r0, r3
100b8c42: ldr          r3, [r3]
100b8c44: ldr          r3, [r3, #4]
100b8c46: blx          r3
100b8c48: ldr          r4, [r0, #4]
100b8c4a: cmp          r4, #0
100b8c4c: beq.w        #0x100b8ec6
100b8c50: add          r3, sp, #0x28
100b8c52: str          r3, [sp, #8]
100b8c54: movw         r3, #0x780c
100b8c58: movt         r3, #0x102d
100b8c5c: str          r3, [sp]
100b8c5e: mov.w        r3, #0x1b0
100b8c62: b            #0x100b8eac
100b8c64: ldrb         r3, [r7, #8]
100b8c66: cbnz         r3, #0x100b8c92
100b8c68: movs         r5, #0
100b8c6a: b            #0x100b8ec6
100b8c6c: cmp          r3, #1
100b8c6e: bne          #0x100b8c92
100b8c70: ldr          r3, [sp, #0x10]
100b8c72: mov          r0, r3
100b8c74: ldr          r3, [r3]
100b8c76: ldr          r3, [r3, #0x44]
100b8c78: blx          r3
100b8c7a: ldr          r3, [sp, #0x10]
100b8c7c: mov          r4, r0
100b8c7e: mov          r0, r3
100b8c80: ldr          r3, [r3]
100b8c82: ldr          r3, [r3, #0x38]
100b8c84: blx          r3
100b8c86: cmp          r4, r0
100b8c88: it           eq
100b8c8a: moveq        r3, #1
100b8c8c: it           ne
100b8c8e: movne        r3, #0
100b8c90: strb         r3, [r7, #8]
100b8c92: ldrb         r3, [r7, #8]
100b8c94: cmp          r3, #0
100b8c96: beq          #0x100b8d3a
100b8c98: ldr          r3, [r6, #0xc]
100b8c9a: mov          r0, r3
100b8c9c: ldr          r3, [r3]
100b8c9e: ldr          r3, [r3, #4]
100b8ca0: blx          r3
100b8ca2: cmp          r0, #0
100b8ca4: beq          #0x100b8d3a
100b8ca6: ldr          r5, [r0, #0x1c]
100b8ca8: cmp          r5, #0
100b8caa: beq          #0x100b8d3a
100b8cac: ldr          r3, [sp, #0x14]
100b8cae: mov          r0, r3
100b8cb0: ldr          r3, [r3]
100b8cb2: ldr          r3, [r3, #0xc]
100b8cb4: blx          r3
100b8cb6: ldr          r3, [sp, #0x14]
100b8cb8: mov          r4, r0
100b8cba: mov          r0, r3
100b8cbc: ldr          r3, [r3]
100b8cbe: ldr          r3, [r3, #0x50]
100b8cc0: blx          r3
100b8cc2: mov          r2, r4
100b8cc4: ldr          r4, [r5]
100b8cc6: movw         r3, #0x7824
100b8cca: movt         r3, #0x102d
100b8cce: mov          r1, r0
100b8cd0: ldr          r4, [r4, #4]
100b8cd2: mov          r0, r5
100b8cd4: blx          r4
100b8cd6: mov          r5, r0
100b8cd8: cbz          r5, #0x100b8d3a
100b8cda: movs         r3, #0
100b8cdc: add          r1, sp, #0x28
100b8cde: strb.w       r3, [sp, #0x28]
100b8ce2: str.w        r3, [sp, #0x29]
100b8ce6: str.w        r3, [sp, #0x2d]
100b8cea: str.w        r3, [sp, #0x31]
100b8cee: str.w        r3, [sp, #0x35]
100b8cf2: strh.w       r3, [sp, #0x39]
100b8cf6: strb.w       r3, [sp, #0x3b]
100b8cfa: bl           #0x100b7898
100b8cfe: ldr          r3, [r6, #0xc]
100b8d00: cmp          r3, #0
100b8d02: beq.w        #0x100b8ec6
100b8d06: mov          r0, r3
100b8d08: ldr          r3, [r3]
100b8d0a: ldr          r3, [r3, #4]
100b8d0c: blx          r3
100b8d0e: cmp          r0, #0
100b8d10: beq.w        #0x100b8ec6
100b8d14: ldr          r3, [r6, #0xc]
100b8d16: mov          r0, r3
100b8d18: ldr          r3, [r3]
100b8d1a: ldr          r3, [r3, #4]
100b8d1c: blx          r3
100b8d1e: ldr          r4, [r0, #4]
100b8d20: cmp          r4, #0
100b8d22: beq.w        #0x100b8ec6
100b8d26: add          r3, sp, #0x28
100b8d28: str          r3, [sp, #8]
100b8d2a: movw         r3, #0x780c
100b8d2e: movt         r3, #0x102d
100b8d32: str          r3, [sp]
100b8d34: mov.w        r3, #0x1c8
100b8d38: b            #0x100b8eac
100b8d3a: ldr          r3, [sp, #0x10]
100b8d3c: mov          r0, r3
100b8d3e: ldr          r3, [r3]
100b8d40: ldr          r3, [r3, #0x4c]
100b8d42: blx          r3
100b8d44: cmp          r0, #1
100b8d46: bne          #0x100b8c68
100b8d48: ldrb         r3, [r7, #8]
100b8d4a: cmp          r3, #1
100b8d4c: bne          #0x100b8c68
100b8d4e: movs         r3, #0
100b8d50: strb         r3, [r7, #8]
100b8d52: ldr          r3, [sp, #0x10]
100b8d54: mov          r0, r3
100b8d56: ldr          r3, [r3]
100b8d58: ldr          r3, [r3, #0x40]
100b8d5a: blx          r3
100b8d5c: ldr          r3, [sp, #0x10]
100b8d5e: mov          r0, r3
100b8d60: ldr          r3, [r3]
100b8d62: ldr          r3, [r3, #0x10]
100b8d64: blx          r3
100b8d66: mov          r5, r0
100b8d68: cbz          r5, #0x100b8dca
100b8d6a: movs         r3, #0
100b8d6c: add          r1, sp, #0x28
100b8d6e: strb.w       r3, [sp, #0x28]
100b8d72: str.w        r3, [sp, #0x29]
100b8d76: str.w        r3, [sp, #0x2d]
100b8d7a: str.w        r3, [sp, #0x31]
100b8d7e: str.w        r3, [sp, #0x35]
100b8d82: strh.w       r3, [sp, #0x39]
100b8d86: strb.w       r3, [sp, #0x3b]
100b8d8a: bl           #0x100b7898
100b8d8e: ldr          r3, [r6, #0xc]
100b8d90: cmp          r3, #0
100b8d92: beq.w        #0x100b8ec6
100b8d96: mov          r0, r3
100b8d98: ldr          r3, [r3]
100b8d9a: ldr          r3, [r3, #4]
100b8d9c: blx          r3
100b8d9e: cmp          r0, #0
100b8da0: beq.w        #0x100b8ec6
100b8da4: ldr          r3, [r6, #0xc]
100b8da6: mov          r0, r3
100b8da8: ldr          r3, [r3]
100b8daa: ldr          r3, [r3, #4]
100b8dac: blx          r3
100b8dae: ldr          r4, [r0, #4]
100b8db0: cmp          r4, #0
100b8db2: beq.w        #0x100b8ec6
100b8db6: add          r3, sp, #0x28
100b8db8: str          r3, [sp, #8]
100b8dba: movw         r3, #0x780c
100b8dbe: movt         r3, #0x102d
100b8dc2: str          r3, [sp]
100b8dc4: mov.w        r3, #0x1d8
100b8dc8: b            #0x100b8eac
100b8dca: ldr          r3, [r6, #8]
100b8dcc: mov          r0, r3
100b8dce: ldr          r3, [r3]
100b8dd0: ldr          r3, [r3, #0x38]
100b8dd2: blx          r3
100b8dd4: mov          r3, r0
100b8dd6: cmp          r3, #0
100b8dd8: beq.w        #0x100b8c68
100b8ddc: ldr          r3, [r3]
100b8dde: ldr          r3, [r3, #4]
100b8de0: blx          r3
100b8de2: mov          r5, r0
100b8de4: cmp          r5, #0
100b8de6: beq.w        #0x100b8c68
100b8dea: movs         r3, #0
100b8dec: add          r1, sp, #0x28
100b8dee: strb.w       r3, [sp, #0x28]
100b8df2: str.w        r3, [sp, #0x29]
100b8df6: str.w        r3, [sp, #0x2d]
100b8dfa: str.w        r3, [sp, #0x31]
100b8dfe: str.w        r3, [sp, #0x35]
100b8e02: strh.w       r3, [sp, #0x39]
100b8e06: strb.w       r3, [sp, #0x3b]
100b8e0a: bl           #0x100b7898
100b8e0e: ldr          r3, [r6, #0xc]
100b8e10: cmp          r3, #0
100b8e12: beq          #0x100b8ec6
100b8e14: mov          r0, r3
100b8e16: ldr          r3, [r3]
100b8e18: ldr          r3, [r3, #4]
100b8e1a: blx          r3
100b8e1c: cmp          r0, #0
100b8e1e: beq          #0x100b8ec6
100b8e20: ldr          r3, [r6, #0xc]
100b8e22: mov          r0, r3
100b8e24: ldr          r3, [r3]
100b8e26: ldr          r3, [r3, #4]
100b8e28: blx          r3
100b8e2a: ldr          r4, [r0, #4]
100b8e2c: cmp          r4, #0
100b8e2e: beq          #0x100b8ec6
100b8e30: add          r3, sp, #0x28
100b8e32: str          r3, [sp, #8]
100b8e34: movw         r3, #0x780c
100b8e38: movt         r3, #0x102d
100b8e3c: str          r3, [sp]
100b8e3e: movw         r3, #0x1df
100b8e42: b            #0x100b8eac
100b8e44: movs         r3, #0
100b8e46: strb.w       r3, [sp, #0x28]
100b8e4a: str.w        r3, [sp, #0x29]
100b8e4e: str.w        r3, [sp, #0x2d]
100b8e52: str.w        r3, [sp, #0x31]
100b8e56: str.w        r3, [sp, #0x35]
100b8e5a: strh.w       r3, [sp, #0x39]
100b8e5e: strb.w       r3, [sp, #0x3b]
100b8e62: movw         r3, #0x60d4
100b8e66: movt         r3, #0x1024
100b8e6a: movw         r2, #0x7694
100b8e6e: movt         r2, #0x102d
100b8e72: movs         r1, #0x14
100b8e74: ldr          r3, [r3]
100b8e76: add          r0, sp, #0x28
100b8e78: blx          r3
100b8e7a: ldr          r3, [r6, #0xc]
100b8e7c: mvn          r5, #0x106
100b8e80: cbz          r3, #0x100b8ec6
100b8e82: mov          r0, r3
100b8e84: ldr          r3, [r3]
100b8e86: ldr          r3, [r3, #4]
100b8e88: blx          r3
100b8e8a: cbz          r0, #0x100b8ec6
100b8e8c: ldr          r3, [r6, #0xc]
100b8e8e: mov          r0, r3
100b8e90: ldr          r3, [r3]
100b8e92: ldr          r3, [r3, #4]
100b8e94: blx          r3
100b8e96: ldr          r4, [r0, #4]
100b8e98: cbz          r4, #0x100b8ec6
100b8e9a: add          r3, sp, #0x28
100b8e9c: str          r3, [sp, #8]
100b8e9e: movw         r3, #0x780c
100b8ea2: movt         r3, #0x102d
100b8ea6: str          r3, [sp]
100b8ea8: mov.w        r3, #0x18c
100b8eac: mov          r0, r4
100b8eae: ldr          r4, [r4]
100b8eb0: movw         r2, #0x76d0
100b8eb4: movt         r2, #0x102d
100b8eb8: movw         r1, #0x76e8
100b8ebc: movt         r1, #0x102d
100b8ec0: ldr          r4, [r4, #0xc]
100b8ec2: str          r5, [sp, #4]
100b8ec4: blx          r4
100b8ec6: ldr          r1, [sp, #0x18]
100b8ec8: cbz          r1, #0x100b8eec
100b8eca: movw         r3, #0x7800
100b8ece: movt         r3, #0x102d
100b8ed2: mov          r0, r1
100b8ed4: ldr          r1, [r1]
100b8ed6: ldr          r2, [sp, #0x20]
100b8ed8: str          r3, [sp]
100b8eda: ldr          r3, [sp, #0x1c]
100b8edc: ldr          r1, [r1, #0x2c]
100b8ede: blx          r1
100b8ee0: mov          r0, r5
100b8ee2: add          sp, #0x40
100b8ee4: bl           #0x10036120
100b8ee8: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b8eec: mov          r0, r5
100b8eee: add          sp, #0x40
100b8ef0: bl           #0x10036120
100b8ef4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
