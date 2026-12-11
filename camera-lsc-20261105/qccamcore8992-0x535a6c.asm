00535a6c: push.w       {r4, r5, r6, r7, fp, lr}
00535a70: add.w        fp, sp, #0x10
00535a74: sub          sp, #0x18
00535a76: movs         r3, #0
00535a78: mov          r7, r1
00535a7a: str          r3, [sp, #0x10]
00535a7c: ldr          r3, [r7]
00535a7e: mov          r4, r0
00535a80: add          r2, sp, #0x10
00535a82: ldr          r3, [r3]
00535a84: mov.w        r1, #0x4000
00535a88: mov          r0, r7
00535a8a: blx          r3
00535a8c: mov          r5, r0
00535a8e: cmp          r5, #0x14
00535a90: movw         r6, #0x765c
00535a94: bne          #0x535ab8
00535a96: ldr          r3, [r7]
00535a98: add          r2, sp, #0x10
00535a9a: mov.w        r1, #0x2000
00535a9e: ldr          r3, [r3]
00535aa0: mov          r0, r7
00535aa2: blx          r3
00535aa4: mov          r5, r0
00535aa6: cmp          r5, #0x14
00535aa8: bne          #0x535ab8
00535aaa: ldr          r3, [r4, r6]
00535aac: ldr          r1, [pc, #0x14c]
00535aae: ldr          r0, [pc, #0x148]
00535ab0: adds         r2, r3, #1
00535ab2: str          r2, [r4, r6]
00535ab4: bl           #0x426700
00535ab8: cmp          r5, #0
00535aba: bne.w        #0x535bd0
00535abe: ldr          r3, [sp, #0x10]
00535ac0: add.w        r1, r4, #0x64
00535ac4: mov          r0, r3
00535ac6: ldr          r3, [r3]
00535ac8: ldr          r3, [r3, #0xc]
00535aca: blx          r3
00535acc: mov          r5, r0
00535ace: cmp          r5, #0
00535ad0: bne          #0x535bd0
00535ad2: ldrd         r2, r3, [r4, #0x64]
00535ad6: ldr          r1, [pc, #0x11c]
00535ad8: ldr          r0, [pc, #0x114]
00535ada: bl           #0x426700
00535ade: ldr          r2, [r4, #0x68]
00535ae0: cbz          r2, #0x535aea
00535ae2: ldr          r3, [r4, #0x64]
00535ae4: subs         r3, r3, r2
00535ae6: cmp          r3, #1
00535ae8: blt          #0x535bd0
00535aea: ldr          r1, [pc, #0x100]
00535aec: ldr          r0, [pc, #0xf8]
00535aee: bl           #0x426700
00535af2: ldrd         r3, r1, [r4, #0x64]
00535af6: movw         r5, #0x7660
00535afa: subs         r2, r3, r1
00535afc: cmp          r2, #3
00535afe: ble          #0x535b16
00535b00: str          r3, [sp, #8]
00535b02: ldr          r3, [r4, r5]
00535b04: movs         r0, #1
00535b06: str          r0, [sp, #0xc]
00535b08: ldr          r0, [pc, #0xd8]
00535b0a: str          r3, [sp]
00535b0c: ldr          r3, [r4, r6]
00535b0e: str          r1, [sp, #4]
00535b10: ldr          r1, [pc, #0xcc]
00535b12: bl           #0x426700
00535b16: movs         r3, #0
00535b18: str          r3, [r4, r6]
00535b1a: str          r3, [r4, r5]
00535b1c: ldr          r3, [sp, #0x10]
00535b1e: add.w        r2, r4, #0x14
00535b22: movs         r1, #0
00535b24: mov          r0, r3
00535b26: ldr          r3, [r3]
00535b28: ldr          r3, [r3, #0x20]
00535b2a: blx          r3
00535b2c: mov          r5, r0
00535b2e: cmp          r5, #0
00535b30: bne          #0x535bd0
00535b32: ldr          r3, [sp, #0x10]
00535b34: add.w        r2, r4, #0x3c
00535b38: movs         r1, #2
00535b3a: mov          r0, r3
00535b3c: ldr          r3, [r3]
00535b3e: ldr          r3, [r3, #0x20]
00535b40: blx          r3
00535b42: mov          r5, r0
00535b44: cmp          r5, #0
00535b46: bne          #0x535bd0
00535b48: ldr          r3, [sp, #0x10]
00535b4a: add.w        r2, r4, #0x50
00535b4e: movs         r1, #3
00535b50: mov          r0, r3
00535b52: ldr          r3, [r3]
00535b54: ldr          r3, [r3, #0x20]
00535b56: blx          r3
00535b58: mov          r5, r0
00535b5a: cbnz         r5, #0x535bd0
00535b5c: ldr          r3, [sp, #0x10]
00535b5e: add.w        r2, r4, #0x28
00535b62: movs         r1, #1
00535b64: mov          r0, r3
00535b66: ldr          r3, [r3]
00535b68: ldr          r3, [r3, #0x20]
00535b6a: blx          r3
00535b6c: ldr          r1, [pc, #0x6c]
00535b6e: mov          r5, r0
00535b70: ldr          r0, [pc, #0x64]
00535b72: bl           #0x426700
00535b76: cbnz         r5, #0x535bd0
00535b78: movw         r3, #0x7668
00535b7c: adds         r2, r4, r3
00535b7e: movw         r3, #0x7664
00535b82: adds         r1, r4, r3
00535b84: ldr          r3, [sp, #0x10]
00535b86: mov          r0, r3
00535b88: ldr          r3, [r3]
00535b8a: ldr          r3, [r3, #0x10]
00535b8c: blx          r3
00535b8e: movw         r3, #0x7670
00535b92: adds         r2, r4, r3
00535b94: movw         r3, #0x766c
00535b98: adds         r1, r4, r3
00535b9a: ldr          r3, [sp, #0x10]
00535b9c: mov          r0, r3
00535b9e: ldr          r3, [r3]
00535ba0: ldr          r3, [r3, #0x18]
00535ba2: blx          r3
00535ba4: movw         r3, #0x7678
00535ba8: adds         r2, r4, r3
00535baa: movw         r3, #0x7674
00535bae: adds         r1, r4, r3
00535bb0: ldr          r3, [sp, #0x10]
00535bb2: mov          r0, r3
00535bb4: ldr          r3, [r3]
00535bb6: ldr          r3, [r3, #0x1c]
00535bb8: blx          r3
00535bba: movw         r3, #0x767c
00535bbe: adds         r1, r4, r3
00535bc0: ldr          r3, [sp, #0x10]
00535bc2: add.w        r2, r4, #0x7680
00535bc6: mov          r0, r3
00535bc8: ldr          r3, [r3]
00535bca: ldr          r3, [r3, #0x14]
00535bcc: blx          r3
00535bce: mov          r5, r0
00535bd0: mov          r0, r5
00535bd2: add          sp, #0x18
00535bd4: pop.w        {r4, r5, r6, r7, fp, pc}
