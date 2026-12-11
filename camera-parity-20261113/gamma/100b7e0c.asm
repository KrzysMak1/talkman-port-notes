100b7e0c: push.w       {r4, r5, fp, lr}
100b7e10: add.w        fp, sp, #8
100b7e14: bl           #0x10036108
100b7e18: sub          sp, #0x24
100b7e1a: mov          r4, r0
100b7e1c: ldr          r3, [r4, #8]
100b7e1e: cmp          r3, #0
100b7e20: bne          #0x100b7eac
100b7e22: movs         r3, #0
100b7e24: strb.w       r3, [sp, #0x10]
100b7e28: str.w        r3, [sp, #0x11]
100b7e2c: str.w        r3, [sp, #0x15]
100b7e30: str.w        r3, [sp, #0x19]
100b7e34: str.w        r3, [sp, #0x1d]
100b7e38: strh.w       r3, [sp, #0x21]
100b7e3c: strb.w       r3, [sp, #0x23]
100b7e40: movw         r3, #0x60d4
100b7e44: movt         r3, #0x1024
100b7e48: movw         r2, #0x7650
100b7e4c: movt         r2, #0x102d
100b7e50: movs         r1, #0x14
100b7e52: ldr          r3, [r3]
100b7e54: add          r0, sp, #0x10
100b7e56: blx          r3
100b7e58: ldr          r3, [r4, #0xc]
100b7e5a: ldr          r5, [pc, #0xec] ; 0xfffffefe
100b7e5c: cbz          r3, #0x100b7ea0
100b7e5e: mov          r0, r3
100b7e60: ldr          r3, [r3]
100b7e62: ldr          r3, [r3, #4]
100b7e64: blx          r3
100b7e66: cbz          r0, #0x100b7ea0
100b7e68: ldr          r3, [r4, #0xc]
100b7e6a: mov          r0, r3
100b7e6c: ldr          r3, [r3]
100b7e6e: ldr          r3, [r3, #4]
100b7e70: blx          r3
100b7e72: ldr          r4, [r0, #4]
100b7e74: cbz          r4, #0x100b7ea0
100b7e76: add          r3, sp, #0x10
100b7e78: mov          r0, r4
100b7e7a: ldr          r4, [r4]
100b7e7c: str          r3, [sp, #8]
100b7e7e: movw         r3, #0x7720
100b7e82: movt         r3, #0x102d
100b7e86: movw         r2, #0x76d0
100b7e8a: movt         r2, #0x102d
100b7e8e: movw         r1, #0x76e8
100b7e92: movt         r1, #0x102d
100b7e96: ldr          r4, [r4, #0xc]
100b7e98: str          r3, [sp]
100b7e9a: movs         r3, #0xd4
100b7e9c: str          r5, [sp, #4]
100b7e9e: blx          r4
100b7ea0: mov          r0, r5
100b7ea2: add          sp, #0x24
100b7ea4: bl           #0x10036120
100b7ea8: pop.w        {r4, r5, fp, pc}
100b7eac: mov          r0, r3
100b7eae: ldr          r3, [r3]
100b7eb0: ldr          r3, [r3, #0xc]
100b7eb2: blx          r3
100b7eb4: mov          r5, r0
100b7eb6: cmp          r5, #0
100b7eb8: beq          #0x100b7f3c
100b7eba: cmn.w        r0, #0x108
100b7ebe: beq          #0x100b7f3c
100b7ec0: movs         r3, #0
100b7ec2: add          r1, sp, #0x10
100b7ec4: strb.w       r3, [sp, #0x10]
100b7ec8: str.w        r3, [sp, #0x11]
100b7ecc: str.w        r3, [sp, #0x15]
100b7ed0: str.w        r3, [sp, #0x19]
100b7ed4: str.w        r3, [sp, #0x1d]
100b7ed8: strh.w       r3, [sp, #0x21]
100b7edc: strb.w       r3, [sp, #0x23]
100b7ee0: bl           #0x100b7898
100b7ee4: ldr          r3, [r4, #0xc]
100b7ee6: cmp          r3, #0
100b7ee8: beq          #0x100b7ea0
100b7eea: mov          r0, r3
100b7eec: ldr          r3, [r3]
100b7eee: ldr          r3, [r3, #4]
100b7ef0: blx          r3
100b7ef2: cmp          r0, #0
100b7ef4: beq          #0x100b7ea0
100b7ef6: ldr          r3, [r4, #0xc]
100b7ef8: mov          r0, r3
100b7efa: ldr          r3, [r3]
100b7efc: ldr          r3, [r3, #4]
100b7efe: blx          r3
100b7f00: ldr          r4, [r0, #4]
100b7f02: cmp          r4, #0
100b7f04: beq          #0x100b7ea0
100b7f06: add          r3, sp, #0x10
100b7f08: mov          r0, r4
100b7f0a: ldr          r4, [r4]
100b7f0c: str          r3, [sp, #8]
100b7f0e: movw         r3, #0x7720
100b7f12: movt         r3, #0x102d
100b7f16: movw         r2, #0x76d0
100b7f1a: movt         r2, #0x102d
100b7f1e: movw         r1, #0x76e8
100b7f22: movt         r1, #0x102d
100b7f26: ldr          r4, [r4, #0xc]
100b7f28: str          r3, [sp]
100b7f2a: movs         r3, #0xd9
100b7f2c: str          r5, [sp, #4]
100b7f2e: blx          r4
100b7f30: mov          r0, r5
100b7f32: add          sp, #0x24
100b7f34: bl           #0x10036120
100b7f38: pop.w        {r4, r5, fp, pc}
100b7f3c: mov          r0, r5
100b7f3e: add          sp, #0x24
100b7f40: bl           #0x10036120
100b7f44: pop.w        {r4, r5, fp, pc}
