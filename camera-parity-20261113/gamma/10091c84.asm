10091c84: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10091c88: add.w        fp, sp, #0x1c
10091c8c: sub          sp, #0x74
10091c8e: mov          r7, r0
10091c90: ldr          r5, [r7, #8]
10091c92: movs         r6, #0
10091c94: mov          r8, r3
10091c96: mov          sb, r2
10091c98: mov          sl, r1
10091c9a: cbz          r5, #0x10091cb4
10091c9c: movs         r1, #5
10091c9e: mov          r0, r5
10091ca0: bl           #0x100a7ef8
10091ca4: cbz          r0, #0x10091cb4
10091ca6: ldrb.w       r4, [r5, #0x28]
10091caa: mov          r6, r5
10091cac: cbz          r4, #0x10091cb4
10091cae: ldr          r4, [r5, #0x10]
10091cb0: adds         r4, r4, #1
10091cb2: str          r4, [r5, #0x10]
10091cb4: ldr          r0, [r7, #8]
10091cb6: ldr          r2, [sp, #0xb0]
10091cb8: ldr          r1, [sp, #0xac]
10091cba: ldr.w        lr, [sp, #0xa8]
10091cbe: ldr          r5, [sp, #0x98]
10091cc0: movs         r4, #0
10091cc2: cbz          r0, #0x10091d1c
10091cc4: ldrb.w       r3, [r0, #0x28]
10091cc8: cbz          r3, #0x10091d1c
10091cca: ldr          r3, [sp, #0xa4]
10091ccc: str          r2, [sp, #0x4c]
10091cce: movs         r2, #2
10091cd0: str          r3, [sp, #0x34]
10091cd2: ldr          r3, [sp, #0xa0]
10091cd4: str          r2, [sp, #0x48]
10091cd6: str          r2, [sp, #0x40]
10091cd8: str          r3, [sp, #0x2c]
10091cda: ldr          r3, [sp, #0x9c]
10091cdc: str          r2, [sp, #0x38]
10091cde: str          r2, [sp, #0x30]
10091ce0: str          r3, [sp, #0x24]
10091ce2: movs         r3, #0x11
10091ce4: str          r3, [sp, #0x18]
10091ce6: movs         r3, #0x10
10091ce8: str          r3, [sp, #0x10]
10091cea: movs         r3, #0xf
10091cec: str          r3, [sp, #8]
10091cee: movs         r3, #0xe
10091cf0: str          r3, [sp]
10091cf2: str          r2, [sp, #0x28]
10091cf4: str          r2, [sp, #0x20]
10091cf6: movs         r3, #0xa
10091cf8: str          r1, [sp, #0x44]
10091cfa: movs         r2, #1
10091cfc: movs         r1, #5
10091cfe: str.w        lr, [sp, #0x3c]
10091d02: str          r5, [sp, #0x1c]
10091d04: str.w        r8, [sp, #0x14]
10091d08: str.w        sb, [sp, #0xc]
10091d0c: str.w        sl, [sp, #4]
10091d10: bl           #0x100a6ed8
10091d14: ldr.w        lr, [sp, #0xa8]
10091d18: ldr          r2, [sp, #0xb0]
10091d1a: ldr          r1, [sp, #0xac]
10091d1c: movw         r3, #0xd0
10091d20: movt         r3, #0x102d
10091d24: str          r2, [sp, #0x14]
10091d26: str          r1, [sp, #0x10]
10091d28: str          r3, [sp, #0x68]
10091d2a: ldr          r3, [r5, #4]
10091d2c: add          r2, sp, #0x50
10091d2e: add          r1, sp, #0x58
10091d30: str          r3, [sp, #0x6c]
10091d32: ldr          r3, [r5, #8]
10091d34: add          r0, sp, #0x60
10091d36: str.w        lr, [sp, #0xc]
10091d3a: str          r3, [sp, #0x70]
10091d3c: movw         r3, #0xf8
10091d40: movt         r3, #0x102d
10091d44: str          r3, [sp, #0x50]
10091d46: ldr.w        r3, [r8, #4]
10091d4a: str          r3, [sp, #0x54]
10091d4c: movw         r3, #0xe4
10091d50: movt         r3, #0x102d
10091d54: str          r3, [sp, #0x58]
10091d56: ldr.w        r3, [sb, #4]
10091d5a: str          r3, [sp, #0x5c]
10091d5c: movw         r3, #0x10c
10091d60: movt         r3, #0x102d
10091d64: str          r3, [sp, #0x60]
10091d66: ldr.w        r3, [sl, #4]
10091d6a: str          r3, [sp, #0x64]
10091d6c: ldr          r3, [sp, #0xa4]
10091d6e: str          r3, [sp, #8]
10091d70: ldr          r3, [sp, #0xa0]
10091d72: str          r3, [sp, #4]
10091d74: ldr          r3, [sp, #0x9c]
10091d76: str          r3, [sp]
10091d78: add          r3, sp, #0x68
10091d7a: bl           #0x100922ec
10091d7e: str          r0, [r7, #4]
10091d80: cbnz         r0, #0x10091d86
10091d82: mvn          r4, #0x102
10091d86: cbz          r6, #0x10091d94
10091d88: ldrb.w       r3, [r6, #0x28]
10091d8c: cbz          r3, #0x10091d94
10091d8e: ldr          r3, [r6, #0x10]
10091d90: subs         r3, r3, #1
10091d92: str          r3, [r6, #0x10]
10091d94: movw         r3, #0xcc40
10091d98: movt         r3, #0x1024
10091d9c: mov          r0, r4
10091d9e: str.w        r3, [sl]
10091da2: str.w        r3, [sb]
10091da6: str.w        r3, [r8]
10091daa: str          r3, [r5]
10091dac: add          sp, #0x74
10091dae: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
