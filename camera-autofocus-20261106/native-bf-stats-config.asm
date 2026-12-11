00001b30: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00001b34: sub          sp, #0x24
00001b36: mov          r5, r0
00001b38: mov          r6, r1
00001b3a: cbz          r5, #0x1b80
00001b3c: cbz          r6, #0x1b80
00001b3e: ldr          r0, [r6, #0xc]
00001b40: cmp          r0, #0
00001b42: beq          #0x1c3e
00001b44: ldrb         r0, [r0, #8]
00001b46: tst.w        r0, #1
00001b4a: beq          #0x1c3e
00001b4c: add.w        r8, r5, #0x10
00001b50: mov          r0, r8
00001b52: blx          #0xce8
00001b56: movw         r0, #0x312c
00001b5a: ldr          r7, [r5, r0]
00001b5c: cbz          r7, #0x1b9e
00001b5e: ldr          r4, [r6, #0xc]
00001b60: ldr.w        ip, [r4, #0xc]
00001b64: cmp.w        ip, #0x13
00001b68: bgt          #0x1bbc
00001b6a: movs         r0, #0x14
00001b6c: rsb.w        sl, ip, #0x14
00001b70: str          r0, [r4, #0xc]
00001b72: mov.w        ip, #0x14
00001b76: ldr          r0, [r4, #0x14]
00001b78: sub.w        r0, r0, sl
00001b7c: str          r0, [r4, #0x14]
00001b7e: b            #0x1bc0
00001b80: ldr          r1, [pc, #0xf8] ; 0x1df2
00001b82: mov.w        r0, #0x290
00001b86: ldr          r2, [pc, #0xf8] ; 0x1e71
00001b88: ldr          r3, [pc, #0xf8] ; 0x21f6
00001b8a: add          r1, pc
00001b8c: add          r2, pc
00001b8e: stm.w        sp, {r0, r5, r6}
00001b92: add          r3, pc
00001b94: movs         r0, #6
00001b96: blx          #0xc1c
00001b9a: movs         r6, #0
00001b9c: b            #0x1c72
00001b9e: ldr          r1, [pc, #0xf4] ; 0x1dd2
00001ba0: movs         r6, #0
00001ba2: ldr          r2, [pc, #0xf4] ; 0x1ff5
00001ba4: movw         r0, #0x29e
00001ba8: ldr          r3, [pc, #0xf0] ; 0x21d6
00001baa: add          r1, pc
00001bac: add          r2, pc
00001bae: strd         r0, r6, [sp]
00001bb2: add          r3, pc
00001bb4: movs         r0, #6
00001bb6: blx          #0xc1c
00001bba: b            #0x1c6c
00001bbc: mov.w        sl, #0
00001bc0: ldr          r0, [r4, #0x10]
00001bc2: cmp          r0, #2
00001bc4: bge          #0x1bdc
00001bc6: movs         r1, #2
00001bc8: rsb.w        r3, r0, #2
00001bcc: str          r1, [r4, #0x10]
00001bce: movs         r0, #2
00001bd0: ldr          r1, [r4, #0x18]
00001bd2: sub.w        lr, r1, r3
00001bd6: str.w        lr, [r4, #0x18]
00001bda: b            #0x1be2
00001bdc: ldr.w        lr, [r4, #0x18]
00001be0: movs         r3, #0
00001be2: movw         r1, #0x211c
00001be6: ldr.w        sb, [r4, #0x14]
00001bea: ldr.w        fp, [r7, r1]
00001bee: movw         r2, #0x2118
00001bf2: adds         r1, r7, r2
00001bf4: add.w        r2, lr, r0
00001bf8: cmp          r2, fp
00001bfa: ble          #0x1c02
00001bfc: ldr.w        sl, [r1]
00001c00: b            #0x1c12
00001c02: strd         r3, sl, [sp, #0x1c]
00001c06: ldr.w        sl, [r1]
00001c0a: add.w        r1, sb, ip
00001c0e: cmp          r1, sl
00001c10: ble          #0x1c42
00001c12: ldr          r1, [pc, #0x74] ; 0x1d60
00001c14: mov.w        r4, #0x2b8
00001c18: ldr          r2, [pc, #0x70] ; 0x205c
00001c1a: ldr          r3, [pc, #0x74] ; 0x2160
00001c1c: add          r1, pc
00001c1e: strd         r4, ip, [sp]
00001c22: add.w        ip, sp, #8
00001c26: add          r2, pc
00001c28: add          r3, pc
00001c2a: stm.w        ip, {r0, sb, lr}
00001c2e: movs         r0, #6
00001c30: strd         sl, fp, [sp, #0x14]
00001c34: blx          #0xc1c
00001c38: mov          r0, r8
00001c3a: blx          #0xcf4
00001c3e: movs         r6, #1
00001c40: b            #0x1c72
00001c42: ldr          r1, [r6, #0xc]
00001c44: add.w        r0, r7, #0x48
00001c48: movw         r2, #0x1e4c
00001c4c: blx          #0xd30
00001c50: ldr          r0, [sp, #0x20]
00001c52: cbz          r0, #0x1c5c
00001c54: ldr          r0, [r4, #0xc]
00001c56: str          r0, [r7, #0x54]
00001c58: ldr          r0, [r4, #0x14]
00001c5a: str          r0, [r7, #0x5c]
00001c5c: ldr          r0, [sp, #0x1c]
00001c5e: cbz          r0, #0x1c68
00001c60: ldr          r0, [r4, #0x10]
00001c62: str          r0, [r7, #0x58]
00001c64: ldr          r0, [r4, #0x18]
00001c66: str          r0, [r7, #0x60]
00001c68: movs         r6, #1
00001c6a: str          r6, [r5, #0x48]
00001c6c: mov          r0, r8
00001c6e: blx          #0xcf4
00001c72: mov          r0, r6
00001c74: add          sp, #0x24
00001c76: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00001c7a: nop          
00001c7c: adds         r2, r6, #7
00001c7e: movs         r0, r0
00001c80: subs         r1, r6, #1
00001c82: movs         r0, r0
00001c84: movs         r1, #0xf6
00001c86: movs         r0, r0
00001c88: adds         r0, r4, #5
00001c8a: movs         r0, r0
00001c8c: movs         r0, #0x5c
00001c8e: movs         r0, r0
00001c90: movs         r1, #0x60
00001c92: movs         r0, r0
00001c94: adds         r2, r2, #7
00001c96: movs         r0, r0
00001c98: subs         r5, r6, #7
00001c9a: movs         r0, r0
00001c9c: movs         r1, #0xd6
00001c9e: movs         r0, r0
