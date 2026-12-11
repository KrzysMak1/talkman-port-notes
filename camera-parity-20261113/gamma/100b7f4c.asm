100b7f4c: push.w       {r4, r5, fp, lr}
100b7f50: add.w        fp, sp, #8
100b7f54: bl           #0x10036108
100b7f58: sub          sp, #0x24
100b7f5a: mov          r4, r0
100b7f5c: ldr          r3, [r4, #8]
100b7f5e: cmp          r3, #0
100b7f60: bne          #0x100b7fec
100b7f62: movs         r3, #0
100b7f64: strb.w       r3, [sp, #0x10]
100b7f68: str.w        r3, [sp, #0x11]
100b7f6c: str.w        r3, [sp, #0x15]
100b7f70: str.w        r3, [sp, #0x19]
100b7f74: str.w        r3, [sp, #0x1d]
100b7f78: strh.w       r3, [sp, #0x21]
100b7f7c: strb.w       r3, [sp, #0x23]
100b7f80: movw         r3, #0x60d4
100b7f84: movt         r3, #0x1024
100b7f88: movw         r2, #0x7650
100b7f8c: movt         r2, #0x102d
100b7f90: movs         r1, #0x14
100b7f92: ldr          r3, [r3]
100b7f94: add          r0, sp, #0x10
100b7f96: blx          r3
100b7f98: ldr          r3, [r4, #0xc]
100b7f9a: ldr          r5, [pc, #0xe4] ; 0xfffffefe
100b7f9c: cbz          r3, #0x100b7fe0
100b7f9e: mov          r0, r3
100b7fa0: ldr          r3, [r3]
100b7fa2: ldr          r3, [r3, #4]
100b7fa4: blx          r3
100b7fa6: cbz          r0, #0x100b7fe0
100b7fa8: ldr          r3, [r4, #0xc]
100b7faa: mov          r0, r3
100b7fac: ldr          r3, [r3]
100b7fae: ldr          r3, [r3, #4]
100b7fb0: blx          r3
100b7fb2: ldr          r4, [r0, #4]
100b7fb4: cbz          r4, #0x100b7fe0
100b7fb6: add          r3, sp, #0x10
100b7fb8: mov          r0, r4
100b7fba: ldr          r4, [r4]
100b7fbc: str          r3, [sp, #8]
100b7fbe: movw         r3, #0x7740
100b7fc2: movt         r3, #0x102d
100b7fc6: movw         r2, #0x76d0
100b7fca: movt         r2, #0x102d
100b7fce: movw         r1, #0x76e8
100b7fd2: movt         r1, #0x102d
100b7fd6: ldr          r4, [r4, #0xc]
100b7fd8: str          r3, [sp]
100b7fda: movs         r3, #0xe4
100b7fdc: str          r5, [sp, #4]
100b7fde: blx          r4
100b7fe0: mov          r0, r5
100b7fe2: add          sp, #0x24
100b7fe4: bl           #0x10036120
100b7fe8: pop.w        {r4, r5, fp, pc}
100b7fec: mov          r0, r3
100b7fee: ldr          r3, [r3]
100b7ff0: ldr          r3, [r3, #0x10]
100b7ff2: blx          r3
100b7ff4: mov          r5, r0
100b7ff6: cbz          r5, #0x100b8074
100b7ff8: movs         r3, #0
100b7ffa: add          r1, sp, #0x10
100b7ffc: strb.w       r3, [sp, #0x10]
100b8000: str.w        r3, [sp, #0x11]
100b8004: str.w        r3, [sp, #0x15]
100b8008: str.w        r3, [sp, #0x19]
100b800c: str.w        r3, [sp, #0x1d]
100b8010: strh.w       r3, [sp, #0x21]
100b8014: strb.w       r3, [sp, #0x23]
100b8018: bl           #0x100b7898
100b801c: ldr          r3, [r4, #0xc]
100b801e: cmp          r3, #0
100b8020: beq          #0x100b7fe0
100b8022: mov          r0, r3
100b8024: ldr          r3, [r3]
100b8026: ldr          r3, [r3, #4]
100b8028: blx          r3
100b802a: cmp          r0, #0
100b802c: beq          #0x100b7fe0
100b802e: ldr          r3, [r4, #0xc]
100b8030: mov          r0, r3
100b8032: ldr          r3, [r3]
100b8034: ldr          r3, [r3, #4]
100b8036: blx          r3
100b8038: ldr          r4, [r0, #4]
100b803a: cmp          r4, #0
100b803c: beq          #0x100b7fe0
100b803e: add          r3, sp, #0x10
100b8040: mov          r0, r4
100b8042: ldr          r4, [r4]
100b8044: str          r3, [sp, #8]
100b8046: movw         r3, #0x7740
100b804a: movt         r3, #0x102d
100b804e: movw         r2, #0x76d0
100b8052: movt         r2, #0x102d
100b8056: movw         r1, #0x76e8
100b805a: movt         r1, #0x102d
100b805e: ldr          r4, [r4, #0xc]
100b8060: str          r3, [sp]
100b8062: movs         r3, #0xe9
100b8064: str          r5, [sp, #4]
100b8066: blx          r4
100b8068: mov          r0, r5
100b806a: add          sp, #0x24
100b806c: bl           #0x10036120
100b8070: pop.w        {r4, r5, fp, pc}
100b8074: movs         r0, #0
100b8076: add          sp, #0x24
100b8078: bl           #0x10036120
100b807c: pop.w        {r4, r5, fp, pc}
