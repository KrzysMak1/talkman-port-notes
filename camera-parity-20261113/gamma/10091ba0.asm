10091ba0: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
10091ba4: add.w        fp, sp, #0x18
10091ba8: sub          sp, #0x48
10091baa: movw         r4, #0x60e0
10091bae: movt         r4, #0x1024
10091bb2: mov          sb, r0
10091bb4: movs         r0, #0xc
10091bb6: ldr          r4, [r4]
10091bb8: mov          r6, r3
10091bba: mov          r7, r2
10091bbc: mov          r8, r1
10091bbe: blx          r4
10091bc0: mov          r5, r0
10091bc2: cmp          r5, #0
10091bc4: beq          #0x10091c58
10091bc6: movw         r4, #0xcea0
10091bca: movt         r4, #0x1024
10091bce: movs         r3, #0
10091bd0: strd         r4, r3, [r5]
10091bd4: ldr          r4, [sp, #0x80]
10091bd6: movw         r3, #0xf8
10091bda: movt         r3, #0x102d
10091bde: add          r2, sp, #0x28
10091be0: str          r4, [r5, #8]
10091be2: str          r3, [sp, #0x20]
10091be4: ldr          r3, [r7, #4]
10091be6: movw         r4, #0xd0
10091bea: movt         r4, #0x102d
10091bee: add          r1, sp, #0x30
10091bf0: str          r3, [sp, #0x24]
10091bf2: movw         r3, #0xe4
10091bf6: movt         r3, #0x102d
10091bfa: str          r4, [sp, #0x38]
10091bfc: ldr          r4, [r6, #4]
10091bfe: str          r3, [sp, #0x28]
10091c00: ldr.w        r3, [r8, #4]
10091c04: str          r4, [sp, #0x3c]
10091c06: ldr          r4, [r6, #8]
10091c08: str          r3, [sp, #0x2c]
10091c0a: movw         r3, #0x10c
10091c0e: movt         r3, #0x102d
10091c12: str          r4, [sp, #0x40]
10091c14: str          r3, [sp, #0x30]
10091c16: ldr.w        r3, [sb, #4]
10091c1a: str          r3, [sp, #0x34]
10091c1c: ldr          r3, [sp, #0x7c]
10091c1e: str          r3, [sp, #0x18]
10091c20: ldr          r3, [sp, #0x78]
10091c22: str          r3, [sp, #0x14]
10091c24: ldr          r3, [sp, #0x74]
10091c26: str          r3, [sp, #0x10]
10091c28: ldr          r3, [sp, #0x70]
10091c2a: str          r3, [sp, #0xc]
10091c2c: ldr          r3, [sp, #0x6c]
10091c2e: str          r3, [sp, #8]
10091c30: ldr          r3, [sp, #0x68]
10091c32: str          r3, [sp, #4]
10091c34: add          r3, sp, #0x38
10091c36: str          r3, [sp]
10091c38: add          r3, sp, #0x20
10091c3a: bl           #0x10091c84
10091c3e: cbz          r0, #0x10091c5a
10091c40: ldr          r3, [r5]
10091c42: movs         r1, #0
10091c44: mov          r0, r5
10091c46: ldr          r3, [r3]
10091c48: blx          r3
10091c4a: movw         r3, #0x6010
10091c4e: movt         r3, #0x1024
10091c52: mov          r0, r5
10091c54: ldr          r3, [r3]
10091c56: blx          r3
10091c58: movs         r5, #0
10091c5a: movw         r0, #0x2d70
10091c5e: movt         r0, #0x102d
10091c62: mov          r1, r5
10091c64: bl           #0x1003fda0
10091c68: movw         r3, #0xcc40
10091c6c: movt         r3, #0x1024
10091c70: mov          r0, r5
10091c72: str.w        r3, [sb]
10091c76: str.w        r3, [r8]
10091c7a: str          r3, [r7]
10091c7c: str          r3, [r6]
10091c7e: add          sp, #0x48
10091c80: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
