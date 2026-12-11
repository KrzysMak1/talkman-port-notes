00439c98: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00439c9c: add.w        fp, sp, #0x20
00439ca0: ldr          r4, [pc, #0x158] ; 0x5e80c4
00439ca2: mov          sl, r3
00439ca4: ldr          r3, [pc, #0x150] ; 0x22900
00439ca6: str          r4, [r0, #4]
00439ca8: ldr          r4, [pc, #0x148] ; 0x5e81a8
00439caa: mov          sb, r0
00439cac: ldr.w        r8, [pc, #0x140] ; 0x295ec
00439cb0: str          r4, [r0, #8]
00439cb2: ldr          r4, [pc, #0x138] ; 0x5e2e28
00439cb4: add.w        r7, sb, #0x1c
00439cb8: str          r4, [r0, #0xc]
00439cba: ldr          r4, [pc, #0x12c] ; 0x5e1210
00439cbc: str          r4, [r0, #0x10]
00439cbe: ldr          r4, [pc, #0x124] ; 0x5e8068
00439cc0: str.w        r1, [sb, #0x18]
00439cc4: str.w        r2, [sb, r8]
00439cc8: str          r4, [r0]
00439cca: ldr          r4, [pc, #0x114] ; 0x5e80f4
00439ccc: movw         r2, #0xe854
00439cd0: movs         r1, #0
00439cd2: str          r4, [r0, #4]
00439cd4: ldr          r4, [pc, #0x104] ; 0x5e822c
00439cd6: str          r4, [r0, #8]
00439cd8: ldr          r4, [pc, #0xfc] ; 0x5e8194
00439cda: str          r4, [r0, #0xc]
00439cdc: ldr          r4, [pc, #0xf4] ; 0x5e8280
00439cde: str          r4, [r0, #0x10]
00439ce0: movs         r0, #0
00439ce2: strb.w       r0, [sb, r3]
00439ce6: ldr          r3, [pc, #0xe8] ; 0x2292c
00439ce8: str.w        r0, [sb, #0x14]
00439cec: str.w        r0, [sb, r3]
00439cf0: mov          r0, r7
00439cf2: bl           #0x401040
00439cf6: ldr          r3, [pc, #0xd4] ; 0x21d28
00439cf8: movw         r2, #0xbc8
00439cfc: movs         r1, #0
00439cfe: add.w        r6, sb, r3
00439d02: mov          r0, r6
00439d04: bl           #0x401040
00439d08: movw         r3, #0xe870
00439d0c: add.w        r5, sb, r3
00439d10: mov          r0, r5
00439d12: movw         r2, #0xac6c
00439d16: movs         r1, #0
00439d18: bl           #0x401040
00439d1c: ldr          r3, [pc, #0xa8] ; 0x194dc
00439d1e: movw         r2, #0x884c
00439d22: movs         r1, #0
00439d24: add.w        r4, sb, r3
00439d28: mov          r0, r4
00439d2a: bl           #0x401040
00439d2e: ldr          r3, [pc, #0x94] ; 0x22930
00439d30: movw         r2, #0x6cbc
00439d34: movs         r1, #0
00439d36: add.w        r0, sb, r3
00439d3a: bl           #0x401040
00439d3e: ldr          r3, [pc, #0x80] ; 0x22904
00439d40: movs         r2, #0x28
00439d42: movs         r1, #0
00439d44: add.w        r0, sb, r3
00439d48: bl           #0x401040
00439d4c: ldr          r3, [pc, #0x6c] ; 0x228f0
00439d4e: str.w        r7, [sb, r3]
00439d52: ldr          r3, [pc, #0x64] ; 0x228f8
00439d54: str.w        r6, [sb, r3]
00439d58: ldr          r3, [pc, #0x58] ; 0x228f4
00439d5a: str.w        r5, [sb, r3]
00439d5e: ldr          r3, [pc, #0x50] ; 0x228fc
00439d60: str.w        r4, [sb, r3]
00439d64: ldr.w        r3, [sb, r8]
00439d68: cbnz         r3, #0x439d6e
00439d6a: ldr          r2, [pc, #0x40] ; 0x57749c Preview-
00439d6c: b            #0x439d74
00439d6e: cmp          r3, #1
00439d70: bne          #0x439d86
00439d72: ldr          r2, [pc, #0x34] ; 0x5774a8 Snapshot-
00439d74: ldr          r3, [pc, #0x2c] ; 0x295f0
00439d76: str.w        r2, [sb, r3]
00439d7a: movs         r3, #0
00439d7c: str.w        r3, [sb, #0x14]
00439d80: str.w        r3, [sl]
00439d84: b            #0x439d94
00439d86: ldr          r1, [pc, #0x18] ; 0x5774d0 Tuning Header type is invalid
00439d88: ldr          r0, [pc, #0x10] ; 0x5e8198
00439d8a: movs         r3, #0xe
00439d8c: str.w        r3, [sl]
00439d90: bl           #0x426700
00439d94: mov          r0, sb
00439d96: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
