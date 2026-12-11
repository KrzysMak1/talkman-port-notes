00478d5c: push.w       {r4, r5, fp, lr}
00478d60: add.w        fp, sp, #8
00478d64: bl           #0x4018dc
00478d68: sub          sp, #0x24
00478d6a: mov          r0, r1
00478d6c: ldr          r3, [r0, #4]
00478d6e: ldr          r2, [pc, #0x148] ; literal 0x10500011
00478d70: ldr          r1, [pc, #0x140] ; literal 0x1040001c
00478d72: orr          r3, r3, #1
00478d76: str          r3, [r0, #4]
00478d78: mov.w        r3, #0x120
00478d7c: bl           #0x46bcb4
00478d80: mov          r5, r0
00478d82: cbnz         r5, #0x478d92
00478d84: mvn          r0, #0x106
00478d88: add          sp, #0x24
00478d8a: bl           #0x4018f4
00478d8e: pop.w        {r4, r5, fp, pc}
00478d92: mov.w        r3, #0x100
00478d96: movw         r4, #0xfff
00478d9a: mov          r1, sp
00478d9c: movs         r2, #0x10
00478d9e: mov          r0, r5
00478da0: strh.w       r3, [sp]
00478da4: strh.w       r4, [sp, #2]
00478da8: strh.w       r4, [sp, #4]
00478dac: strh.w       r4, [sp, #6]
00478db0: strh.w       r4, [sp, #8]
00478db4: strh.w       r4, [sp, #0xa]
00478db8: strh.w       r4, [sp, #0xc]
00478dbc: strh.w       r4, [sp, #0xe]
00478dc0: bl           #0x4010e0
00478dc4: movs         r3, #0
00478dc6: mov          r1, sp
00478dc8: movs         r2, #0x12
00478dca: add.w        r0, r5, #0x10
00478dce: strh.w       r3, [sp]
00478dd2: strh.w       r3, [sp, #2]
00478dd6: strh.w       r4, [sp, #4]
00478dda: strh.w       r4, [sp, #6]
00478dde: strh.w       r4, [sp, #8]
00478de2: strh.w       r4, [sp, #0xa]
00478de6: strh.w       r4, [sp, #0xc]
00478dea: strh.w       r4, [sp, #0xe]
00478dee: strh.w       r4, [sp, #0x10]
00478df2: bl           #0x4010e0
00478df6: vldr         s1, [pc, #0xb8]
00478dfa: vldr         s0, [pc, #0xb0]
00478dfe: movs         r2, #0x24
00478e00: mov          r1, sp
00478e02: adds         r0, r5, r2
00478e04: vstr         s1, [sp]
00478e08: vstr         s0, [sp, #4]
00478e0c: vstr         s1, [sp, #8]
00478e10: vstr         s1, [sp, #0xc]
00478e14: vstr         s1, [sp, #0x10]
00478e18: vstr         s1, [sp, #0x14]
00478e1c: vstr         s1, [sp, #0x18]
00478e20: vstr         s1, [sp, #0x1c]
00478e24: vstr         s1, [sp, #0x20]
00478e28: bl           #0x4010e0
00478e2c: add.w        r0, r5, #0x48
00478e30: movs         r2, #0x10
00478e32: mov          r1, r5
00478e34: bl           #0x4010e0
00478e38: add.w        r0, r5, #0x90
00478e3c: movs         r2, #0x10
00478e3e: mov          r1, r5
00478e40: bl           #0x4010e0
00478e44: add.w        r0, r5, #0xd8
00478e48: movs         r2, #0x10
00478e4a: mov          r1, r5
00478e4c: bl           #0x4010e0
00478e50: add.w        r0, r5, #0x58
00478e54: movs         r2, #0x12
00478e56: add.w        r1, r5, #0x10
00478e5a: bl           #0x4010e0
00478e5e: add.w        r0, r5, #0xa0
00478e62: movs         r2, #0x12
00478e64: add.w        r1, r5, #0x10
00478e68: bl           #0x4010e0
00478e6c: add.w        r0, r5, #0xe8
00478e70: movs         r2, #0x12
00478e72: add.w        r1, r5, #0x10
00478e76: bl           #0x4010e0
00478e7a: movs         r2, #0x24
00478e7c: adds         r1, r5, r2
00478e7e: add.w        r0, r5, #0x6c
00478e82: bl           #0x4010e0
00478e86: movs         r2, #0x24
00478e88: adds         r1, r5, r2
00478e8a: add.w        r0, r5, #0xb4
00478e8e: bl           #0x4010e0
00478e92: movs         r2, #0x24
00478e94: adds         r1, r5, r2
00478e96: add.w        r0, r5, #0xfc
00478e9a: bl           #0x4010e0
00478e9e: movs         r0, #0
00478ea0: add          sp, #0x24
00478ea2: bl           #0x4018f4
00478ea6: pop.w        {r4, r5, fp, pc}
