0048eca8: push.w       {fp, lr}
0048ecac: mov          fp, sp
0048ecae: ldr          r3, [r0, #0x6c]
0048ecb0: add.w        r2, r0, #0x1880
0048ecb4: str          r3, [r2]
0048ecb6: ldr          r3, [r0, #0x70]
0048ecb8: str          r3, [r2, #4]
0048ecba: ldr          r3, [r0, #0x74]
0048ecbc: str          r3, [r2, #8]
0048ecbe: ldr.w        r3, [r0, #0x6f0]
0048ecc2: str          r3, [r2, #0xc]
0048ecc4: ldr.w        r3, [r0, #0x6f4]
0048ecc8: str          r3, [r2, #0x10]
0048ecca: ldr.w        r3, [r0, #0x6f8]
0048ecce: str          r3, [r2, #0x14]
0048ecd0: ldr.w        r3, [r0, #0x6fc]
0048ecd4: str          r3, [r2, #0x18]
0048ecd6: ldr.w        r3, [r0, #0x700]
0048ecda: str          r3, [r2, #0x1c]
0048ecdc: ldr.w        r3, [r0, #0x704]
0048ece0: str          r3, [r2, #0x20]
0048ece2: ldr.w        r3, [r0, #0x6e0]
0048ece6: str          r3, [r2, #0x2c]
0048ece8: ldr.w        r3, [r0, #0x6dc]
0048ecec: str          r3, [r2, #0x28]
0048ecee: ldr.w        r3, [r0, #0x6d8]
0048ecf2: str          r3, [r2, #0x24]
0048ecf4: ldr.w        r3, [r0, #0xba4]
0048ecf8: str          r3, [r2, #0x40]
0048ecfa: ldr.w        r3, [r0, #0xb4c]
0048ecfe: cmp          r3, #4
0048ed00: it           eq
0048ed02: moveq        r2, #1
0048ed04: it           ne
0048ed06: movne        r2, #0
0048ed08: movw         r3, #0x18c4
0048ed0c: strb         r2, [r0, r3]
0048ed0e: adds         r3, r3, #4
0048ed10: adds         r2, r0, r3
0048ed12: ldr.w        r3, [r0, #0x68c]
0048ed16: str          r3, [r2, #4]
0048ed18: ldr.w        r3, [r0, #0x690]
0048ed1c: str          r3, [r2, #8]
0048ed1e: ldr.w        r3, [r0, #0x694]
0048ed22: str          r3, [r2, #0xc]
0048ed24: ldr.w        r3, [r0, #0x698]
0048ed28: str          r3, [r2, #0x10]
0048ed2a: ldr.w        r3, [r0, #0x69c]
0048ed2e: str          r3, [r2, #0x14]
0048ed30: ldr.w        r3, [r0, #0x6a0]
0048ed34: str          r3, [r2, #0x18]
0048ed36: ldr.w        r3, [r0, #0x6a4]
0048ed3a: str          r3, [r2, #0x1c]
0048ed3c: ldr.w        r3, [r0, #0x6a8]
0048ed40: str          r3, [r2, #0x20]
0048ed42: ldr.w        r3, [r0, #0x6ac]
0048ed46: str          r3, [r2, #0x24]
0048ed48: movw         r3, #0x18f0
0048ed4c: adds         r2, r0, r3
0048ed4e: ldr.w        r3, [r0, #0x6b4]
0048ed52: str          r3, [r2, #4]
0048ed54: ldr.w        r3, [r0, #0x6b8]
0048ed58: str          r3, [r2, #8]
0048ed5a: ldr.w        r3, [r0, #0x6bc]
0048ed5e: str          r3, [r2, #0xc]
0048ed60: ldr.w        r3, [r0, #0x6c0]
0048ed64: str          r3, [r2, #0x10]
0048ed66: ldr.w        r3, [r0, #0x6c4]
0048ed6a: str          r3, [r2, #0x14]
0048ed6c: ldr.w        r3, [r0, #0x6c8]
0048ed70: str          r3, [r2, #0x18]
0048ed72: ldr.w        r3, [r0, #0x6cc]
0048ed76: str          r3, [r2, #0x1c]
0048ed78: ldr.w        r3, [r0, #0x6d0]
0048ed7c: str          r3, [r2, #0x20]
0048ed7e: ldr.w        r3, [r0, #0x6d4]
0048ed82: add.w        r0, r0, #0x1880
0048ed86: str          r3, [r2, #0x24]
0048ed88: pop.w        {fp, pc}
