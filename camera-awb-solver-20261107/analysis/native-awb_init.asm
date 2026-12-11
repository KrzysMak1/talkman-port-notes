00029acc: push         {r4, r5, r6, r7, lr}
00029ace: sub          sp, #0x24
00029ad0: mov          r5, r0
00029ad2: ldr          r0, [pc, #0x144]
00029ad4: ldr          r1, [pc, #0x144]
00029ad6: add          r0, pc
00029ad8: ldr          r2, [pc, #0x144]
00029ada: ldr          r3, [pc, #0x148]
00029adc: add          r1, pc
00029ade: ldr          r0, [r0]
00029ae0: add          r2, pc
00029ae2: add          r3, pc
00029ae4: ldr          r0, [r0]
00029ae6: str          r0, [sp, #0x20]
00029ae8: movs         r0, #3
00029aea: blx          #0x6d98
00029aee: movw         r0, #0xfb10
00029af2: movt         r0, #0x1e
00029af6: blx          #0x6d5c
00029afa: mov          r4, r0
00029afc: cmp          r4, #0
00029afe: beq          #0x29bc8
00029b00: movw         r1, #0xfb10
00029b04: mov          r0, r4
00029b06: movt         r1, #0x1e
00029b0a: blx          #0x6d68
00029b0e: movs         r0, #1
00029b10: cmp          r5, #0
00029b12: str          r0, [r4]
00029b14: beq          #0x29b2e
00029b16: ldr          r1, [pc, #0x110]
00029b18: ldr          r2, [pc, #0x110]
00029b1a: add          r1, pc
00029b1c: ldr          r3, [pc, #0x110]
00029b1e: add          r2, pc
00029b20: add          r3, pc
00029b22: ldr          r1, [r1]
00029b24: ldr          r2, [r2]
00029b26: ldr          r3, [r3]
00029b28: strd         r3, r1, [r5]
00029b2c: str          r2, [r5, #8]
00029b2e: movw         r2, #0xdee4
00029b32: ldr          r1, [pc, #0x100]
00029b34: movt         r2, #0x1e
00029b38: str          r0, [r4, r2]
00029b3a: movw         r0, #0xdf48
00029b3e: movt         r0, #0x1e
00029b42: movs         r2, #0xc
00029b44: add          r1, pc
00029b46: str          r2, [r4, r0]
00029b48: movw         r0, #0xde10
00029b4c: movt         r0, #0x1e
00029b50: movs         r2, #0
00029b52: str          r2, [r4, r0]
00029b54: ldr          r0, [r1]
00029b56: movw         r1, #0xddb8
00029b5a: movt         r1, #0x1e
00029b5e: str          r2, [r4, r1]
00029b60: ldr          r0, [r0]
00029b62: cbnz         r0, #0x29bcc
00029b64: ldr          r0, [pc, #0xd0]
00029b66: add          r0, pc
00029b68: ldr          r0, [r0]
00029b6a: ldr          r0, [r0]
00029b6c: cbnz         r0, #0x29bcc
00029b6e: ldr          r0, [pc, #0xe0]
00029b70: movs         r1, #0
00029b72: strd         r1, r1, [sp, #4]
00029b76: movw         r6, #0xdf60
00029b7a: add          r0, pc
00029b7c: movt         r6, #0x1e
00029b80: adds         r5, r4, r6
00029b82: ldr          r0, [r0]
00029b84: strd         r1, r0, [sp, #0xc]
00029b88: add          r0, sp, #4
00029b8a: str          r1, [sp, #0x14]
00029b8c: str          r5, [sp, #0x18]
00029b8e: blx          #0x7a1c
00029b92: ldr          r0, [pc, #0xc0]
00029b94: ldr          r1, [pc, #0xc0]
00029b96: add          r0, pc
00029b98: ldr          r2, [pc, #0xc0]
00029b9a: ldr          r3, [pc, #0xc4]
00029b9c: add          r1, pc
00029b9e: ldr          r0, [r0]
00029ba0: add          r2, pc
00029ba2: ldr          r6, [r4, r6]
00029ba4: add          r3, pc
00029ba6: ldrb.w       r7, [sp, #0x1c]
00029baa: str          r6, [r0]
00029bac: movs         r0, #3
00029bae: blx          #0x6d98
00029bb2: ldr          r0, [pc, #0xb0]
00029bb4: cmp          r7, #0
00029bb6: add          r0, pc
00029bb8: ldr          r0, [r0]
00029bba: ldr          r1, [r0]
00029bbc: add.w        r1, r1, #1
00029bc0: str          r1, [r0]
00029bc2: bne          #0x29c00
00029bc4: ldr          r0, [r5]
00029bc6: b            #0x29bfc
00029bc8: movs         r4, #0
00029bca: b            #0x29c00
00029bcc: ldr          r1, [pc, #0x6c]
00029bce: movs         r0, #3
00029bd0: ldr          r2, [pc, #0x6c]
00029bd2: ldr          r3, [pc, #0x70]
00029bd4: add          r1, pc
00029bd6: add          r2, pc
00029bd8: add          r3, pc
00029bda: blx          #0x6d98
00029bde: ldr          r0, [pc, #0x68]
00029be0: movw         r2, #0xdf60
00029be4: ldr          r1, [pc, #0x64]
00029be6: movt         r2, #0x1e
00029bea: add          r0, pc
00029bec: add          r1, pc
00029bee: ldr          r0, [r0]
00029bf0: ldr          r1, [r1]
00029bf2: ldr          r0, [r0]
00029bf4: str          r0, [r4, r2]
00029bf6: ldr          r2, [r1]
00029bf8: adds         r2, #1
00029bfa: str          r2, [r1]
00029bfc: bl           #0x29874
00029c00: ldr          r0, [pc, #0x64]
00029c02: ldr          r1, [sp, #0x20]
00029c04: add          r0, pc
00029c06: ldr          r0, [r0]
00029c08: ldr          r0, [r0]
00029c0a: subs         r0, r0, r1
00029c0c: ittt         eq
00029c0e: moveq        r0, r4
00029c10: addeq        sp, #0x24
00029c12: popeq        {r4, r5, r6, r7, pc}
00029c14: blx          #0x6e34
00029c18: ldrsh        r6, [r1, r6]
00029c1a: movs         r1, r0
00029c1c: str          r0, [r4, #0x1c]
00029c1e: movs         r0, r0
00029c20: movs         r1, #0xf9
00029c22: movs         r1, r0
00029c24: movs         r2, #0x49
00029c26: movs         r1, r0
00029c28: ldrsh        r2, [r3, r7]
00029c2a: movs         r1, r0
00029c2c: ldrsh        r2, [r3, r7]
00029c2e: movs         r1, r0
00029c30: ldrsh        r4, [r3, r7]
00029c32: movs         r1, r0
00029c34: ldrsh        r0, [r5, r5]
00029c36: movs         r1, r0
00029c38: ldrsh        r2, [r6, r5]
00029c3a: movs         r1, r0
00029c3c: str          r0, [r5, #0xc]
00029c3e: movs         r0, r0
00029c40: movs         r1, #0x73
00029c42: movs         r1, r0
00029c44: movs         r1, #0x53
00029c46: movs         r1, r0
00029c48: ldrsh        r2, [r0, r3]
00029c4a: movs         r1, r0
00029c4c: ldrsh        r4, [r5, r3]
00029c4e: movs         r1, r0
00029c50: ldrsh        r6, [r5, r4]
00029c52: movs         r1, r0
00029c54: ldrsh        r6, [r2, r4]
00029c56: movs         r1, r0
00029c58: str          r0, [r4, #0x10]
00029c5a: movs         r0, r0
00029c5c: movs         r1, #0x94
00029c5e: movs         r1, r0
00029c60: movs         r1, #0x87
00029c62: movs         r1, r0
00029c64: ldrsh        r2, [r4, r4]
00029c66: movs         r1, r0
00029c68: ldrsh        r0, [r4, r1]
00029c6a: movs         r1, r0