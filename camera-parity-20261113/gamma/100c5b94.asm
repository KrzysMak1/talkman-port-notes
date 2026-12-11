100c5b94: push.w       {r4, r5, r6, fp, lr}
100c5b98: add.w        fp, sp, #0xc
100c5b9c: bl           #0x10036108
100c5ba0: sub          sp, #0x30
100c5ba2: mov          r4, r0
100c5ba4: ldr          r3, [r4, #4]
100c5ba6: mov          r5, r2
100c5ba8: mov          r6, r1
100c5baa: cmp          r3, #0
100c5bac: bne          #0x100c5c3a
100c5bae: movs         r3, #0
100c5bb0: strb.w       r3, [sp, #0x18]
100c5bb4: str.w        r3, [sp, #0x19]
100c5bb8: str.w        r3, [sp, #0x1d]
100c5bbc: str.w        r3, [sp, #0x21]
100c5bc0: str.w        r3, [sp, #0x25]
100c5bc4: strh.w       r3, [sp, #0x29]
100c5bc8: strb.w       r3, [sp, #0x2b]
100c5bcc: movw         r3, #0x60d4
100c5bd0: movt         r3, #0x1024
100c5bd4: movw         r2, #0x7650
100c5bd8: movt         r2, #0x102d
100c5bdc: movs         r1, #0x14
100c5bde: ldr          r3, [r3]
100c5be0: add          r0, sp, #0x18
100c5be2: blx          r3
100c5be4: ldr          r3, [r4, #0x14]
100c5be6: ldr          r5, [pc, #0x94] ; 0xfffffefe
100c5be8: cbz          r3, #0x100c5c2e
100c5bea: mov          r0, r3
100c5bec: ldr          r3, [r3]
100c5bee: ldr          r3, [r3, #4]
100c5bf0: blx          r3
100c5bf2: cbz          r0, #0x100c5c2e
100c5bf4: ldr          r3, [r4, #0x14]
100c5bf6: mov          r0, r3
100c5bf8: ldr          r3, [r3]
100c5bfa: ldr          r3, [r3, #4]
100c5bfc: blx          r3
100c5bfe: ldr          r4, [r0, #4]
100c5c00: cbz          r4, #0x100c5c2e
100c5c02: add          r3, sp, #0x18
100c5c04: mov          r0, r4
100c5c06: ldr          r4, [r4]
100c5c08: str          r3, [sp, #8]
100c5c0a: movw         r3, #0x87f8
100c5c0e: movt         r3, #0x102d
100c5c12: movw         r2, #0x8744
100c5c16: movt         r2, #0x102d
100c5c1a: movw         r1, #0x76e8
100c5c1e: movt         r1, #0x102d
100c5c22: ldr          r4, [r4, #0xc]
100c5c24: str          r3, [sp]
100c5c26: mov.w        r3, #0x18a
100c5c2a: str          r5, [sp, #4]
100c5c2c: blx          r4
100c5c2e: mov          r0, r5
100c5c30: add          sp, #0x30
100c5c32: bl           #0x10036120
100c5c36: pop.w        {r4, r5, r6, fp, pc}
100c5c3a: mov          r0, r3
100c5c3c: ldr          r3, [r3]
100c5c3e: mov          r1, r6
100c5c40: ldr          r3, [r3, #0x18]
100c5c42: blx          r3
100c5c44: cbnz         r0, #0x100c5c54
100c5c46: mvn          r0, #0x106
100c5c4a: add          sp, #0x30
100c5c4c: bl           #0x10036120
100c5c50: pop.w        {r4, r5, r6, fp, pc}
100c5c54: cbnz         r5, #0x100c5c62
100c5c56: movs         r0, #0
100c5c58: add          sp, #0x30
100c5c5a: bl           #0x10036120
100c5c5e: pop.w        {r4, r5, r6, fp, pc}
100c5c62: movs         r3, #0
100c5c64: add          r2, sp, #0x10
100c5c66: mov          r1, r6
100c5c68: mov          r0, r4
100c5c6a: str          r3, [sp, #0x10]
100c5c6c: bl           #0x100c5c80
100c5c70: add          sp, #0x30
100c5c72: bl           #0x10036120
100c5c76: pop.w        {r4, r5, r6, fp, pc}
