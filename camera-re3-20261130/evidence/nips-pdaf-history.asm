004f1ec8: push.w   {r4, r5, fp, lr}
004f1ecc: add.w    fp, sp, #8
004f1ed0: mov      r5, r0
004f1ed2: ldrb     r3, [r5, #0x10]
004f1ed4: cmp      r3, #0
004f1ed6: ldr      r3, [r5, #0x14]
004f1ed8: beq      #0x4f1f46
004f1eda: mov      r0, r3
004f1edc: ldr      r3, [r3]
004f1ede: ldr      r3, [r3, #0x10]
004f1ee0: blx      r3
004f1ee2: ldr      r3, [r5, #0x14]
004f1ee4: ldr      r0, [r0]
004f1ee6: movs     r4, #0
004f1ee8: strd     r4, r4, [r3, #8]
004f1eec: ldr      r1, [r5, #0x14]
004f1eee: ldr      r3, [r1, #0xc]
004f1ef0: cbnz     r3, #0x4f1ef4
004f1ef2: ldr      r3, [r1, #4]
004f1ef4: subs     r3, r3, #1
004f1ef6: str      r3, [r1, #0xc]
004f1ef8: ldrd     r2, r3, [r1, #4]
004f1efc: adds     r3, r3, #1
004f1efe: str      r3, [r1, #8]
004f1f00: cmp      r3, r2
004f1f02: bls      #0x4f1f06
004f1f04: str      r2, [r1, #8]
004f1f06: ldrd     r2, r3, [r1, #0xc]
004f1f0a: str.w    r0, [r3, r2, lsl #2]
004f1f0e: ldr      r3, [r5, #0x18]
004f1f10: mov      r0, r3
004f1f12: ldr      r3, [r3]
004f1f14: ldr      r3, [r3, #0x10]
004f1f16: blx      r3
004f1f18: ldr      r3, [r5, #0x18]
004f1f1a: ldr      r0, [r0]
004f1f1c: strd     r4, r4, [r3, #8]
004f1f20: ldr      r1, [r5, #0x18]
004f1f22: ldr      r3, [r1, #0xc]
004f1f24: cbnz     r3, #0x4f1f28
004f1f26: ldr      r3, [r1, #4]
004f1f28: subs     r3, r3, #1
004f1f2a: str      r3, [r1, #0xc]
004f1f2c: ldrd     r2, r3, [r1, #4]
004f1f30: adds     r3, r3, #1
004f1f32: str      r3, [r1, #8]
004f1f34: cmp      r3, r2
004f1f36: bls      #0x4f1f3a
004f1f38: str      r2, [r1, #8]
004f1f3a: ldrd     r2, r3, [r1, #0xc]
004f1f3e: str.w    r0, [r3, r2, lsl #2]
004f1f42: pop.w    {r4, r5, fp, pc}
004f1f46: movs     r4, #0
004f1f48: strd     r4, r4, [r3, #8]
004f1f4c: ldr      r3, [r5, #0x18]
004f1f4e: strd     r4, r4, [r3, #8]
004f1f52: pop.w    {r4, r5, fp, pc}
004f1f56: movs     r0, r0
004f1f58: push.w   {r3, r4, r5, r6, fp, lr}
004f1f5c: add.w    fp, sp, #0x10
004f1f60: movw     r3, #0x2030
004f1f64: movt     r3, #0x5a ; =005a2030 .rdata:005a2030
004f1f68: ldr      r2, [pc, #0x80] ; =7370694e 
004f1f6a: movs     r1, #0x14
004f1f6c: ldr      r3, [r3]
004f1f6e: mov.w    r0, #0x200
004f1f72: blx      r3
004f1f74: mov      r4, r0
004f1f76: cbz      r4, #0x4f1fe6
004f1f78: movw     r3, #0xa0a8
004f1f7c: movt     r3, #0x5e ; =005ea0a8 .rdata:005ea0a8
004f1f80: movs     r2, #0
004f1f82: strd     r2, r2, [r4, #8]
004f1f86: str      r3, [r4]
004f1f88: movs     r3, #3
004f1f8a: str      r3, [r4, #4]
004f1f8c: str      r2, [r4, #0x10]
004f1f8e: cbnz     r3, #0x4f1f92
004f1f90: udf      #0xfc
004f1f92: ldr      r6, [r4, #4]
004f1f94: cbnz     r6, #0x4f1f9a
004f1f96: str      r2, [r4, #0x10]
004f1f98: b        #0x4f1fc0
004f1f9a: adds     r3, r6, #1
004f1f9c: lsls     r1, r3, #2
004f1f9e: mov.w    r5, #0
004f1fa2: beq      #0x4f1fbc
004f1fa4: movw     r3, #0x2030
004f1fa8: movt     r3, #0x5a ; =005a2030 .rdata:005a2030
004f1fac: ldr      r2, [pc, #0x3c] ; =7370694e 
004f1fae: mov.w    r0, #0x200
004f1fb2: ldr      r3, [r3]
004f1fb4: blx      r3
004f1fb6: cbz      r0, #0x4f1fbc
004f1fb8: str      r6, [r0]
004f1fba: adds     r5, r0, #4
004f1fbc: str      r5, [r4, #0x10]
004f1fbe: cbnz     r5, #0x4f1fe0
004f1fc0: ldr      r3, [r4]
004f1fc2: movs     r1, #0
004f1fc4: mov      r0, r4
004f1fc6: ldr      r3, [r3, #0x18]
004f1fc8: blx      r3
004f1fca: movw     r3, #0x2148
004f1fce: movt     r3, #0x5a ; =005a2148 .rdata:005a2148
004f1fd2: ldr      r1, [pc, #0x18] ; =7370694e 
004f1fd4: mov      r0, r4
004f1fd6: ldr      r3, [r3]
004f1fd8: blx      r3
004f1fda: movs     r0, #0
004f1fdc: pop.w    {r3, r4, r5, r6, fp, pc}
004f1fe0: mov      r0, r4
004f1fe2: pop.w    {r3, r4, r5, r6, fp, pc}
004f1fe6: movs     r0, #0
004f1fe8: pop.w    {r3, r4, r5, r6, fp, pc}
004f1fec: ldr      r6, [r1, #0x14]
004f1fee: strb     r0, [r6, #0xd]
004f1ff0: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
004f1ff4: add.w    fp, sp, #0x18
004f1ff8: ldr      r6, [r1]
004f1ffa: mov      r7, r0
004f1ffc: cmp      r6, #0
004f1ffe: bgt      #0x4f2002
004f2000: udf      #0xfc
004f2002: ldr      r3, [r7]
004f2004: mov      r0, r7
004f2006: ldr      r3, [r3]
004f2008: blx      r3
004f200a: cmp      r6, r0
004f200c: bls      #0x4f2018
004f200e: ldr      r3, [r7]
004f2010: mov      r0, r7
004f2012: ldr      r3, [r3]
004f2014: blx      r3
004f2016: mov      r6, r0
004f2018: movs     r5, #0
004f201a: movs     r4, #0
004f201c: mov.w    r8, #0
004f2020: cbz      r6, #0x4f204a
004f2022: ldr      r3, [r7]
004f2024: mov      r1, r4
004f2026: mov      r0, r7
004f2028: ldr      r2, [r3, #8]
004f202a: blx      r2
004f202c: ldr      r3, [r0]
004f202e: ldr      r2, [r7]
004f2030: mov      r1, r4
004f2032: add      r8, r3
004f2034: ldr      r3, [r2, #8]
004f2036: mov      r0, r7
004f2038: blx      r3
004f203a: ldr      r3, [r0]
004f203c: cmp      r3, #0
004f203e: it       ne
004f2040: addne    r5, r5, #1
004f2042: adds     r4, r4, #1
004f2044: cmp      r4, r6
004f2046: blo      #0x4f2022
004f2048: cbnz     r5, #0x4f204c
004f204a: movs     r5, #1
004f204c: mov      r1, r8
004f204e: mov      r0, r5
004f2050: cbnz     r0, #0x4f2054
