0048bab8: push.w       {r4, r5, fp, lr}
0048babc: add.w        fp, sp, #8
0048bac0: movw         r3, #0x2030
0048bac4: movt         r3, #0x5a
0048bac8: ldr          r2, [pc, #0x80] ; literal 0x7370694e
0048baca: mov          r5, r0
0048bacc: ldr          r3, [r3]
0048bace: movs         r1, #0x2c
0048bad0: mov.w        r0, #0x200
0048bad4: blx          r3
0048bad6: mov          r4, r0
0048bad8: cbz          r4, #0x48bb36
0048bada: movw         r3, #0xa0e8
0048bade: movt         r3, #0x5e
0048bae2: vldr         s0, [pc, #0x6c]
0048bae6: str          r3, [r4]
0048bae8: mvn          r3, #0
0048baec: str          r3, [r4, #4]
0048baee: movs         r3, #0
0048baf0: vstr         s0, [r0, #8]
0048baf4: strd         r3, r3, [r4, #0xc]
0048baf8: ldrb         r3, [r5, #0x1c]
0048bafa: strb         r3, [r4, #0x14]
0048bafc: ldr          r3, [r5, #0x20]
0048bafe: str          r3, [r4, #0x18]
0048bb00: ldr          r3, [r5, #0x64]
0048bb02: str          r3, [r4, #0x1c]
0048bb04: ldrb.w       r3, [r5, #0x4c]
0048bb08: strb.w       r3, [r0, #0x20]
0048bb0c: ldr          r3, [r5, #0x50]
0048bb0e: str          r3, [r4, #0x24]
0048bb10: ldr          r3, [r5, #0x68]
0048bb12: str          r3, [r4, #0x28]
0048bb14: bl           #0x4b6930
0048bb18: str          r0, [r4, #0xc]
0048bb1a: cbnz         r0, #0x48bb38
0048bb1c: ldr          r3, [r4]
0048bb1e: movs         r1, #0
0048bb20: mov          r0, r4
0048bb22: ldr          r3, [r3]
0048bb24: blx          r3
0048bb26: movw         r3, #0x2148
0048bb2a: movt         r3, #0x5a
0048bb2e: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
0048bb30: mov          r0, r4
0048bb32: ldr          r3, [r3]
0048bb34: blx          r3
0048bb36: movs         r4, #0
0048bb38: movw         r0, #0xe600
0048bb3c: movt         r0, #0x57
0048bb40: mov          r1, r4
0048bb42: bl           #0x442b80
0048bb46: mov          r0, r4
0048bb48: pop.w        {r4, r5, fp, pc}
