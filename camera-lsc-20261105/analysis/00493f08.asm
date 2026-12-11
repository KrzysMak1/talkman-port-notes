00493f08: push.w       {r3, r4, r5, r6, fp, lr}
00493f0c: add.w        fp, sp, #0x10
00493f10: mov          r6, r0
00493f12: ldr          r1, [r6, #8]
00493f14: ldr          r0, [r6, #0x28]
00493f16: mov.w        r2, #0x400
00493f1a: bl           #0x4010e0
00493f1e: ldr          r1, [r6, #0xc]
00493f20: ldr          r0, [r6, #0x2c]
00493f22: mov.w        r2, #0x400
00493f26: bl           #0x4010e0
00493f2a: ldr          r1, [r6, #0x10]
00493f2c: ldr          r0, [r6, #0x30]
00493f2e: mov.w        r2, #0x400
00493f32: bl           #0x4010e0
00493f36: ldr.w        r1, [r6, #0xd0]
00493f3a: ldr.w        r0, [r6, #0xf0]
00493f3e: mov.w        r2, #0x400
00493f42: bl           #0x4010e0
00493f46: ldr.w        r1, [r6, #0xd4]
00493f4a: ldr.w        r0, [r6, #0xf4]
00493f4e: mov.w        r2, #0x400
00493f52: bl           #0x4010e0
00493f56: ldr.w        r1, [r6, #0xd8]
00493f5a: ldr.w        r0, [r6, #0xf8]
00493f5e: mov.w        r2, #0x400
00493f62: bl           #0x4010e0
00493f66: add.w        r4, r6, #0x48
00493f6a: ldm          r4!, {r0, r1, r2, r3}
00493f6c: add.w        r5, r6, #0x7c
00493f70: stm          r5!, {r0, r1, r2, r3}
00493f72: ldm          r4!, {r0, r1, r2, r3}
00493f74: stm          r5!, {r0, r1, r2, r3}
00493f76: ldm.w        r4, {r0, r1, r2, r3}
00493f7a: stm.w        r5, {r0, r1, r2, r3}
00493f7e: ldr          r3, [r4, #0x10]
00493f80: ldrsh.w      r4, [r6, #0x160]
00493f84: ldr.w        r1, [r6, #0x110]
00493f88: str          r3, [r5, #0x10]
00493f8a: ldr.w        r3, [r6, #0xb0]
00493f8e: ldrsh.w      r5, [r6, #0x15e]
00493f92: ldr.w        r0, [r6, #0x178]
00493f96: str.w        r3, [r6, #0xc0]
00493f9a: ldr.w        r3, [r6, #0xb4]
00493f9e: mul          r2, r4, r5
00493fa2: str.w        r3, [r6, #0xc4]
00493fa6: ldr.w        r3, [r6, #0xb8]
00493faa: str.w        r3, [r6, #0xc8]
00493fae: bl           #0x4010e0
00493fb2: ldr.w        r1, [r6, #0x114]
00493fb6: ldr.w        r0, [r6, #0x17c]
00493fba: mul          r2, r4, r5
00493fbe: bl           #0x4010e0
00493fc2: ldr.w        r1, [r6, #0x118]
00493fc6: ldr.w        r0, [r6, #0x180]
00493fca: mul          r2, r4, r5
00493fce: bl           #0x4010e0
00493fd2: ldr.w        r1, [r6, #0x138]
00493fd6: ldr.w        r0, [r6, #0x1a0]
00493fda: mul          r2, r4, r5
00493fde: bl           #0x4010e0
00493fe2: ldrb.w       r3, [r6, #0x128]
00493fe6: strb.w       r3, [r6, #0x190]
00493fea: cbz          r3, #0x49401c
00493fec: ldr.w        r1, [r6, #0x11c]
00493ff0: ldr.w        r0, [r6, #0x184]
00493ff4: mul          r2, r4, r5
00493ff8: bl           #0x4010e0
00493ffc: ldr.w        r1, [r6, #0x120]
00494000: ldr.w        r0, [r6, #0x188]
00494004: mul          r2, r4, r5
00494008: bl           #0x4010e0
0049400c: ldr.w        r1, [r6, #0x124]
00494010: ldr.w        r0, [r6, #0x18c]
00494014: mul          r2, r4, r5
00494018: bl           #0x4010e0
0049401c: ldr.w        r1, [r6, #0x12c]
00494020: ldr.w        r0, [r6, #0x194]
00494024: mul          r2, r4, r5
00494028: bl           #0x4010e0
0049402c: ldr.w        r1, [r6, #0x130]
00494030: ldr.w        r0, [r6, #0x198]
00494034: mul          r2, r4, r5
00494038: bl           #0x4010e0
0049403c: ldr.w        r1, [r6, #0x134]
00494040: ldr.w        r0, [r6, #0x19c]
00494044: mul          r2, r4, r5
00494048: bl           #0x4010e0
0049404c: ldrb.w       r3, [r6, #0x144]
00494050: strb.w       r3, [r6, #0x1ac]
00494054: cbz          r3, #0x494066
00494056: ldr.w        r1, [r6, #0x140]
0049405a: ldr.w        r0, [r6, #0x1a8]
0049405e: mul          r2, r4, r5
00494062: bl           #0x4010e0
00494066: ldrb.w       r3, [r6, #0x14c]
0049406a: strb.w       r3, [r6, #0x1b4]
0049406e: cbz          r3, #0x494080
00494070: ldr.w        r1, [r6, #0x148]
00494074: ldr.w        r0, [r6, #0x1b0]
00494078: mul          r2, r4, r5
0049407c: bl           #0x4010e0
00494080: ldrb.w       r3, [r6, #0x154]
00494084: strb.w       r3, [r6, #0x1bc]
00494088: cbz          r3, #0x49409a
0049408a: ldr.w        r1, [r6, #0x150]
0049408e: ldr.w        r0, [r6, #0x1b8]
00494092: mul          r2, r4, r5
00494096: bl           #0x4010e0
0049409a: ldrb.w       r3, [r6, #0x15c]
0049409e: strb.w       r3, [r6, #0x1c4]
004940a2: cbz          r3, #0x4940b4
004940a4: ldr.w        r1, [r6, #0x158]
004940a8: ldr.w        r0, [r6, #0x1c0]
004940ac: mul          r2, r4, r5
004940b0: bl           #0x4010e0
004940b4: ldrb.w       r3, [r6, #0x162]
004940b8: add.w        r4, r6, #0x7c
004940bc: add.w        r5, r6, #0x214
004940c0: strb.w       r3, [r6, #0x1ca]
004940c4: ldrh.w       r3, [r6, #0x15e]
004940c8: strh.w       r3, [r6, #0x1c6]
004940cc: ldrh.w       r3, [r6, #0x160]
004940d0: strh.w       r3, [r6, #0x1c8]
004940d4: ldm          r4!, {r0, r1, r2, r3}
004940d6: stm          r5!, {r0, r1, r2, r3}
004940d8: ldm          r4!, {r0, r1, r2, r3}
004940da: stm          r5!, {r0, r1, r2, r3}
004940dc: ldm.w        r4, {r0, r1, r2, r3}
004940e0: stm.w        r5, {r0, r1, r2, r3}
004940e4: ldr          r3, [r4, #0x10]
004940e6: str          r3, [r5, #0x10]
004940e8: ldr.w        r3, [r6, #0x248]
004940ec: str.w        r3, [r6, #0x258]
004940f0: ldr.w        r3, [r6, #0x24c]
004940f4: str.w        r3, [r6, #0x25c]
004940f8: ldr.w        r3, [r6, #0x250]
004940fc: str.w        r3, [r6, #0x260]
00494100: pop.w        {r3, r4, r5, r6, fp, pc}
