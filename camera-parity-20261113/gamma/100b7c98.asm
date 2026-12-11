100b7c98: push.w       {r4, r5, fp, lr}
100b7c9c: add.w        fp, sp, #8
100b7ca0: bl           #0x10036108
100b7ca4: sub          sp, #0x2c
100b7ca6: mov          r4, r0
100b7ca8: ldr          r3, [r4, #8]
100b7caa: mov          r5, r1
100b7cac: cmp          r3, #0
100b7cae: bne          #0x100b7d3a
100b7cb0: movs         r3, #0
100b7cb2: strb.w       r3, [sp, #0x18]
100b7cb6: str.w        r3, [sp, #0x19]
100b7cba: str.w        r3, [sp, #0x1d]
100b7cbe: str.w        r3, [sp, #0x21]
100b7cc2: str.w        r3, [sp, #0x25]
100b7cc6: strh.w       r3, [sp, #0x29]
100b7cca: strb.w       r3, [sp, #0x2b]
100b7cce: movw         r3, #0x60d4
100b7cd2: movt         r3, #0x1024
100b7cd6: movw         r2, #0x7650
100b7cda: movt         r2, #0x102d
100b7cde: movs         r1, #0x14
100b7ce0: ldr          r3, [r3]
100b7ce2: add          r0, sp, #0x18
100b7ce4: blx          r3
100b7ce6: ldr          r3, [r4, #0xc]
100b7ce8: ldr          r5, [pc, #0x11c] ; 0xfffffefe
100b7cea: cbz          r3, #0x100b7d2e
100b7cec: mov          r0, r3
100b7cee: ldr          r3, [r3]
100b7cf0: ldr          r3, [r3, #4]
100b7cf2: blx          r3
100b7cf4: cbz          r0, #0x100b7d2e
100b7cf6: ldr          r3, [r4, #0xc]
100b7cf8: mov          r0, r3
100b7cfa: ldr          r3, [r3]
100b7cfc: ldr          r3, [r3, #4]
100b7cfe: blx          r3
100b7d00: ldr          r4, [r0, #4]
100b7d02: cbz          r4, #0x100b7d2e
100b7d04: add          r3, sp, #0x18
100b7d06: mov          r0, r4
100b7d08: ldr          r4, [r4]
100b7d0a: str          r3, [sp, #8]
100b7d0c: movw         r3, #0x76b8
100b7d10: movt         r3, #0x102d
100b7d14: movw         r2, #0x76d0
100b7d18: movt         r2, #0x102d
100b7d1c: movw         r1, #0x76e8
100b7d20: movt         r1, #0x102d
100b7d24: ldr          r4, [r4, #0xc]
100b7d26: str          r3, [sp]
100b7d28: movs         r3, #0xb4
100b7d2a: str          r5, [sp, #4]
100b7d2c: blx          r4
100b7d2e: mov          r0, r5
100b7d30: add          sp, #0x2c
100b7d32: bl           #0x10036120
100b7d36: pop.w        {r4, r5, fp, pc}
100b7d3a: movs         r3, #0
100b7d3c: str          r3, [sp, #0x10]
100b7d3e: cbz          r5, #0x100b7d6e
100b7d40: str          r3, [sp, #0x14]
100b7d42: ldr          r3, [r5]
100b7d44: movw         r1, #0x7704
100b7d48: movt         r1, #0x102d
100b7d4c: add          r2, sp, #0x14
100b7d4e: ldr          r3, [r3, #0x10]
100b7d50: mov          r0, r5
100b7d52: blx          r3
100b7d54: cbnz         r0, #0x100b7d6c
100b7d56: ldr          r3, [sp, #0x14]
100b7d58: movw         r1, #0x7710
100b7d5c: movt         r1, #0x102d
100b7d60: add          r2, sp, #0x10
100b7d62: mov          r0, r3
100b7d64: ldr          r3, [r3]
100b7d66: ldr.w        r3, [r3, #0x94]
100b7d6a: blx          r3
100b7d6c: ldr          r3, [sp, #0x10]
100b7d6e: str          r3, [r4, #4]
100b7d70: ldr          r3, [r4, #8]
100b7d72: mov          r1, r5
100b7d74: mov          r0, r3
100b7d76: ldr          r3, [r3]
100b7d78: ldr          r3, [r3, #4]
100b7d7a: blx          r3
100b7d7c: mov          r5, r0
100b7d7e: cbz          r5, #0x100b7dfc
100b7d80: movs         r3, #0
100b7d82: add          r1, sp, #0x18
100b7d84: strb.w       r3, [sp, #0x18]
100b7d88: str.w        r3, [sp, #0x19]
100b7d8c: str.w        r3, [sp, #0x1d]
100b7d90: str.w        r3, [sp, #0x21]
100b7d94: str.w        r3, [sp, #0x25]
100b7d98: strh.w       r3, [sp, #0x29]
100b7d9c: strb.w       r3, [sp, #0x2b]
100b7da0: bl           #0x100b7898
100b7da4: ldr          r3, [r4, #0xc]
100b7da6: cmp          r3, #0
100b7da8: beq          #0x100b7d2e
100b7daa: mov          r0, r3
100b7dac: ldr          r3, [r3]
100b7dae: ldr          r3, [r3, #4]
100b7db0: blx          r3
100b7db2: cmp          r0, #0
100b7db4: beq          #0x100b7d2e
100b7db6: ldr          r3, [r4, #0xc]
100b7db8: mov          r0, r3
100b7dba: ldr          r3, [r3]
100b7dbc: ldr          r3, [r3, #4]
100b7dbe: blx          r3
100b7dc0: ldr          r4, [r0, #4]
100b7dc2: cmp          r4, #0
100b7dc4: beq          #0x100b7d2e
100b7dc6: add          r3, sp, #0x18
100b7dc8: mov          r0, r4
100b7dca: ldr          r4, [r4]
100b7dcc: str          r3, [sp, #8]
100b7dce: movw         r3, #0x76b8
100b7dd2: movt         r3, #0x102d
100b7dd6: movw         r2, #0x76d0
100b7dda: movt         r2, #0x102d
100b7dde: movw         r1, #0x76e8
100b7de2: movt         r1, #0x102d
100b7de6: ldr          r4, [r4, #0xc]
100b7de8: str          r3, [sp]
100b7dea: movs         r3, #0xc8
100b7dec: str          r5, [sp, #4]
100b7dee: blx          r4
100b7df0: mov          r0, r5
100b7df2: add          sp, #0x2c
100b7df4: bl           #0x10036120
100b7df8: pop.w        {r4, r5, fp, pc}
100b7dfc: movs         r0, #0
100b7dfe: add          sp, #0x2c
100b7e00: bl           #0x10036120
100b7e04: pop.w        {r4, r5, fp, pc}
