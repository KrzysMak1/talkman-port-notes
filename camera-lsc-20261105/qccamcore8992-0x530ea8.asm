00530ea8: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00530eac: add.w        fp, sp, #0x18
00530eb0: movs         r3, #0
00530eb2: mov          r5, r1
00530eb4: strb.w       r3, [sp, #1]
00530eb8: ldr          r3, [r5]
00530eba: mov          r7, r0
00530ebc: add.w        r1, sp, #1
00530ec0: ldr.w        r3, [r3, #0x2ac]
00530ec4: mov          r0, r5
00530ec6: mov          r6, r2
00530ec8: blx          r3
00530eca: mov          r4, r0
00530ecc: cbz          r4, #0x530eda
00530ece: ldr          r1, [pc, #0xac]
00530ed0: ldr          r0, [pc, #0xa4]
00530ed2: mov          r2, r4
00530ed4: bl           #0x426700
00530ed8: b            #0x530f50
00530eda: movs         r3, #0
00530edc: strb.w       r3, [sp]
00530ee0: ldr          r3, [r5]
00530ee2: mov          r1, sp
00530ee4: mov          r0, r5
00530ee6: ldr.w        r3, [r3, #0x27c]
00530eea: blx          r3
00530eec: mov          r4, r0
00530eee: cbz          r4, #0x530ef6
00530ef0: ldr          r1, [pc, #0x80]
00530ef2: ldr          r0, [pc, #0x7c]
00530ef4: b            #0x530ed2
00530ef6: ldrb.w       r3, [sp, #1]
00530efa: cmp          r3, #0
00530efc: ldrb.w       r3, [sp]
00530f00: beq          #0x530f22
00530f02: cbz          r3, #0x530f10
00530f04: ldr          r1, [pc, #0x64]
00530f06: ldr          r0, [pc, #0x60]
00530f08: bl           #0x426700
00530f0c: movs         r4, #0x14
00530f0e: b            #0x530f50
00530f10: movs         r3, #2
00530f12: mov          r0, r7
00530f14: str          r3, [sp, #4]
00530f16: mov          r3, r6
00530f18: mov          r2, r5
00530f1a: add          r1, sp, #4
00530f1c: bl           #0x530fdc
00530f20: b            #0x530f4e
00530f22: mov          r0, r7
00530f24: cbz          r3, #0x530f2a
00530f26: movs         r3, #3
00530f28: b            #0x530f14
00530f2a: movs         r1, #0
00530f2c: ldr          r3, [pc, #0x34]
00530f2e: vldr         d0, [pc, #0x2c]
00530f32: str          r1, [r6, #0x30]
00530f34: ldr          r2, [r7, #4]
00530f36: str          r1, [r2, r3]
00530f38: ldr          r3, [pc, #0x1c]
00530f3a: vstr         d0, [r6, #0x38]
00530f3e: ldr          r2, [r7, #4]
00530f40: mov          r1, r5
00530f42: add          r3, r2
00530f44: mov          r2, r6
00530f46: vstr         d0, [r3]
00530f4a: bl           #0x530f80
00530f4e: mov          r4, r0
00530f50: mov          r0, r4
00530f52: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
