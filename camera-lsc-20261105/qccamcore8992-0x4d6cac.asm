004d6cac: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004d6cb0: add.w        fp, sp, #0x1c
004d6cb4: sub          sp, #0x1c
004d6cb6: mov          r6, r2
004d6cb8: mov          sb, r3
004d6cba: mov          r7, r1
004d6cbc: cbz          r6, #0x4d6cc2
004d6cbe: ldr          r1, [r6, #0x14]
004d6cc0: b            #0x4d6cc4
004d6cc2: movs         r1, #0
004d6cc4: ldr          r5, [sp, #0x40]
004d6cc6: cbz          r5, #0x4d6ccc
004d6cc8: ldr          r2, [r5, #0x14]
004d6cca: b            #0x4d6cce
004d6ccc: movs         r2, #0
004d6cce: ldr          r4, [sp, #0x48]
004d6cd0: ldr.w        r8, [sp, #0x44]
004d6cd4: str          r7, [sp, #0x10]
004d6cd6: ldr          r3, [r4, #0x10]
004d6cd8: str.w        r8, [sp, #0xc]
004d6cdc: str.w        sb, [sp, #8]
004d6ce0: str          r3, [sp, #4]
004d6ce2: ldr          r3, [r4, #0xc]
004d6ce4: str          r3, [sp]
004d6ce6: ldr          r3, [r4, #0x30]
004d6ce8: bl           #0x4d6e78
004d6cec: mov          sl, r0
004d6cee: cbz          r6, #0x4d6cf4
004d6cf0: ldr          r1, [r6, #0x18]
004d6cf2: b            #0x4d6cf6
004d6cf4: movs         r1, #0
004d6cf6: cbz          r5, #0x4d6cfc
004d6cf8: ldr          r2, [r5, #0x18]
004d6cfa: b            #0x4d6cfe
004d6cfc: movs         r2, #0
004d6cfe: ldr          r3, [r4, #0x10]
004d6d00: str          r7, [sp, #0x10]
004d6d02: str.w        r8, [sp, #0xc]
004d6d06: str          r3, [sp, #4]
004d6d08: ldr          r3, [r4, #0xc]
004d6d0a: str.w        sb, [sp, #8]
004d6d0e: str          r3, [sp]
004d6d10: ldr          r3, [r4, #0x2c]
004d6d12: bl           #0x4d6e78
004d6d16: orr.w        sl, sl, r0
004d6d1a: cbz          r6, #0x4d6d20
004d6d1c: ldr          r1, [r6, #0x1c]
004d6d1e: b            #0x4d6d22
004d6d20: movs         r1, #0
004d6d22: cbz          r5, #0x4d6d28
004d6d24: ldr          r2, [r5, #0x1c]
004d6d26: b            #0x4d6d2a
004d6d28: movs         r2, #0
004d6d2a: ldr          r3, [r4, #0x10]
004d6d2c: str          r7, [sp, #0x10]
004d6d2e: str.w        r8, [sp, #0xc]
004d6d32: str          r3, [sp, #4]
004d6d34: ldr          r3, [r4, #0xc]
004d6d36: str.w        sb, [sp, #8]
004d6d3a: str          r3, [sp]
004d6d3c: ldr          r3, [r4, #0x34]
004d6d3e: bl           #0x4d6e78
004d6d42: orr.w        sl, sl, r0
004d6d46: cbz          r6, #0x4d6d4c
004d6d48: ldr          r1, [r6, #0x20]
004d6d4a: b            #0x4d6d4e
004d6d4c: movs         r1, #0
004d6d4e: cbz          r5, #0x4d6d54
004d6d50: ldr          r2, [r5, #0x20]
004d6d52: b            #0x4d6d56
004d6d54: movs         r2, #0
004d6d56: ldr          r3, [r4, #0x10]
004d6d58: str          r7, [sp, #0x10]
004d6d5a: str.w        r8, [sp, #0xc]
004d6d5e: str          r3, [sp, #4]
004d6d60: ldr          r3, [r4, #0xc]
004d6d62: str.w        sb, [sp, #8]
004d6d66: str          r3, [sp]
004d6d68: ldr          r3, [r4, #0x38]
004d6d6a: bl           #0x4d6e78
004d6d6e: orrs.w       r0, r0, sl
004d6d72: bne          #0x4d6dde
004d6d74: movs         r3, #1
004d6d76: strb         r3, [r4, #0x14]
004d6d78: strd         sb, r8, [r4, #0x20]
004d6d7c: cmp          r7, sb
004d6d7e: bgt          #0x4d6d86
004d6d80: vldr         s0, [pc, #0x68]
004d6d84: b            #0x4d6dac
004d6d86: cmp          r7, r8
004d6d88: blt          #0x4d6d90
004d6d8a: vldr         s0, [pc, #0x5c]
004d6d8e: b            #0x4d6dac
004d6d90: sub.w        r3, r8, r7
004d6d94: sub.w        r2, r8, sb
004d6d98: vmov         s0, r3
004d6d9c: vmov         s1, r2
004d6da0: vcvt.f32.s32 s2, s0
004d6da4: vcvt.f32.s32 s0, s1
004d6da8: vdiv.f32     s0, s2, s0
004d6dac: vstr         s0, [r4, #0x1c]
004d6db0: cbz          r6, #0x4d6dc0
004d6db2: ldrh         r3, [r6]
004d6db4: str          r3, [r4, #0xc]
004d6db6: ldrh         r3, [r6, #2]
004d6db8: str          r3, [r4, #0x10]
004d6dba: add          sp, #0x1c
004d6dbc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d6dc0: cbz          r5, #0x4d6dd0
004d6dc2: ldrh         r3, [r5]
004d6dc4: str          r3, [r4, #0xc]
004d6dc6: ldrh         r3, [r5, #2]
004d6dc8: str          r3, [r4, #0x10]
004d6dca: add          sp, #0x1c
004d6dcc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d6dd0: mvn          r0, #0x104
004d6dd4: movs         r3, #0
004d6dd6: strb         r3, [r4, #0x14]
004d6dd8: add          sp, #0x1c
004d6dda: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d6dde: movs         r3, #0
004d6de0: strb         r3, [r4, #0x14]
004d6de2: add          sp, #0x1c
004d6de4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
