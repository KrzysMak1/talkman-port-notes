100b8ef8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100b8efc: add.w        fp, sp, #0x1c
100b8f00: bl           #0x10036108
100b8f04: sub          sp, #0x38
100b8f06: mov          r6, r0
100b8f08: ldr          r4, [r6, #0xc]
100b8f0a: mov          r5, r1
100b8f0c: mov          sb, r3
100b8f0e: ldr          r3, [r5]
100b8f10: mov          r0, r4
100b8f12: ldr          r4, [r4]
100b8f14: str          r3, [sp, #0x10]
100b8f16: ldr          r3, [r5, #4]
100b8f18: ldr          r4, [r4, #4]
100b8f1a: ldr.w        r8, [sp, #0x60]
100b8f1e: mov          sl, r2
100b8f20: str          r3, [sp, #0x14]
100b8f22: movs         r7, #0
100b8f24: blx          r4
100b8f26: movw         r3, #0x7838
100b8f2a: movt         r3, #0x102d
100b8f2e: cbz          r0, #0x100b8f44
100b8f30: ldr          r4, [r0, #0x14]
100b8f32: cbz          r4, #0x100b8f44
100b8f34: ldr          r1, [r4]
100b8f36: ldr          r2, [sp, #0x10]
100b8f38: str          r3, [sp]
100b8f3a: ldr          r1, [r1, #0x28]
100b8f3c: ldr          r3, [sp, #0x14]
100b8f3e: mov          r0, r4
100b8f40: mov          r7, r4
100b8f42: blx          r1
100b8f44: movs         r3, #0
100b8f46: str          r3, [sp, #0x18]
100b8f48: add          r3, sp, #0x18
100b8f4a: str          r3, [sp]
100b8f4c: mov          r3, sb
100b8f4e: mov          r2, sl
100b8f50: mov          r1, r5
100b8f52: mov          r0, r6
100b8f54: bl           #0x100b9190
100b8f58: mov          r5, r0
100b8f5a: cbz          r5, #0x100b8fd0
100b8f5c: movs         r3, #0
100b8f5e: add          r1, sp, #0x20
100b8f60: strb.w       r3, [sp, #0x20]
100b8f64: str.w        r3, [sp, #0x21]
100b8f68: str.w        r3, [sp, #0x25]
100b8f6c: str.w        r3, [sp, #0x29]
100b8f70: str.w        r3, [sp, #0x2d]
100b8f74: strh.w       r3, [sp, #0x31]
100b8f78: strb.w       r3, [sp, #0x33]
100b8f7c: bl           #0x100b7898
100b8f80: ldr          r3, [r6, #0xc]
100b8f82: cmp          r3, #0
100b8f84: beq          #0x100b9066
100b8f86: mov          r0, r3
100b8f88: ldr          r3, [r3]
100b8f8a: ldr          r3, [r3, #4]
100b8f8c: blx          r3
100b8f8e: cmp          r0, #0
100b8f90: beq          #0x100b9066
100b8f92: ldr          r3, [r6, #0xc]
100b8f94: mov          r0, r3
100b8f96: ldr          r3, [r3]
100b8f98: ldr          r3, [r3, #4]
100b8f9a: blx          r3
100b8f9c: ldr          r4, [r0, #4]
100b8f9e: cmp          r4, #0
100b8fa0: beq          #0x100b9066
100b8fa2: add          r3, sp, #0x20
100b8fa4: mov          r0, r4
100b8fa6: ldr          r4, [r4]
100b8fa8: str          r3, [sp, #8]
100b8faa: movw         r3, #0x7858
100b8fae: movt         r3, #0x102d
100b8fb2: movw         r2, #0x76d0
100b8fb6: movt         r2, #0x102d
100b8fba: movw         r1, #0x76e8
100b8fbe: movt         r1, #0x102d
100b8fc2: ldr          r4, [r4, #0xc]
100b8fc4: str          r3, [sp]
100b8fc6: mov.w        r3, #0x1f2
100b8fca: str          r5, [sp, #4]
100b8fcc: blx          r4
100b8fce: b            #0x100b9066
100b8fd0: movs         r3, #0
100b8fd2: str.w        r3, [r8]
100b8fd6: ldr          r3, [sp, #0x18]
100b8fd8: movw         r1, #0x7878
100b8fdc: movt         r1, #0x102d
100b8fe0: mov          r2, r8
100b8fe2: mov          r0, r3
100b8fe4: ldr          r3, [r3]
100b8fe6: ldr          r3, [r3, #0xc]
100b8fe8: blx          r3
100b8fea: mov          r5, r0
100b8fec: cbz          r5, #0x100b9064
100b8fee: mvn          r3, #0x106
100b8ff2: cmp          r5, r3
100b8ff4: beq          #0x100b9064
100b8ff6: movs         r3, #0
100b8ff8: add          r1, sp, #0x20
100b8ffa: strb.w       r3, [sp, #0x20]
100b8ffe: str.w        r3, [sp, #0x21]
100b9002: str.w        r3, [sp, #0x25]
100b9006: str.w        r3, [sp, #0x29]
100b900a: str.w        r3, [sp, #0x2d]
100b900e: strh.w       r3, [sp, #0x31]
100b9012: strb.w       r3, [sp, #0x33]
100b9016: bl           #0x100b7898
100b901a: ldr          r3, [r6, #0xc]
100b901c: cbz          r3, #0x100b9066
100b901e: mov          r0, r3
100b9020: ldr          r3, [r3]
100b9022: ldr          r3, [r3, #4]
100b9024: blx          r3
100b9026: cbz          r0, #0x100b9066
100b9028: ldr          r3, [r6, #0xc]
100b902a: mov          r0, r3
100b902c: ldr          r3, [r3]
100b902e: ldr          r3, [r3, #4]
100b9030: blx          r3
100b9032: ldr          r4, [r0, #4]
100b9034: cbz          r4, #0x100b9066
100b9036: add          r3, sp, #0x20
100b9038: mov          r0, r4
100b903a: ldr          r4, [r4]
100b903c: str          r3, [sp, #8]
100b903e: movw         r3, #0x7858
100b9042: movt         r3, #0x102d
100b9046: movw         r2, #0x76d0
100b904a: movt         r2, #0x102d
100b904e: movw         r1, #0x76e8
100b9052: movt         r1, #0x102d
100b9056: ldr          r4, [r4, #0xc]
100b9058: str          r3, [sp]
100b905a: mov.w        r3, #0x1fa
100b905e: str          r5, [sp, #4]
100b9060: blx          r4
100b9062: b            #0x100b9066
100b9064: movs         r5, #0
100b9066: cbz          r7, #0x100b908a
100b9068: movw         r3, #0x7838
100b906c: movt         r3, #0x102d
100b9070: ldr          r1, [r7]
100b9072: ldr          r2, [sp, #0x10]
100b9074: str          r3, [sp]
100b9076: ldr          r3, [sp, #0x14]
100b9078: ldr          r1, [r1, #0x2c]
100b907a: mov          r0, r7
100b907c: blx          r1
100b907e: mov          r0, r5
100b9080: add          sp, #0x38
100b9082: bl           #0x10036120
100b9086: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b908a: mov          r0, r5
100b908c: add          sp, #0x38
100b908e: bl           #0x10036120
100b9092: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
