00511e38: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00511e3c: add.w        fp, sp, #0x28
00511e40: mov          r5, r0
00511e42: ldrd         r7, r0, [r5, #0x24]
00511e46: movs         r1, #0
00511e48: movs         r4, #0
00511e4a: mov          sb, r3
00511e4c: mov          r6, r2
00511e4e: add.w        r8, r2, r3
00511e52: cbz          r0, #0x511e56
00511e54: ldr          r1, [r0, #4]
00511e56: ldr          r0, [r5, #0x2c]
00511e58: cbz          r0, #0x511e5c
00511e5a: ldr          r4, [r0, #4]
00511e5c: cbnz         r1, #0x511e64
00511e5e: cbnz         r4, #0x511e64
00511e60: movs         r0, #1
00511e62: b            #0x511f3a
00511e64: ldr          r3, [sp, #0x30]
00511e66: cmp          r3, #1
00511e68: bne          #0x511f0c
00511e6a: cmp          r1, #0
00511e6c: beq          #0x511f00
00511e6e: cmp          r4, #0
00511e70: beq          #0x511f00
00511e72: mov          r0, r5
00511e74: movs         r6, #4
00511e76: mov.w        r8, #-0x1000000
00511e7a: mov.w        lr, #0x3f0
00511e7e: ldr          r3, [r4], #4
00511e82: bic.w        r2, r3, r8
00511e86: ldr          r3, [r1], #4
00511e8a: bic.w        r3, r3, r8
00511e8e: add          r3, r2
00511e90: str          r3, [r0, #0x30]
00511e92: add          r0, lr
00511e94: subs         r6, r6, #1
00511e96: bne          #0x511e7e
00511e98: mov          r0, r5
00511e9a: movs         r6, #4
00511e9c: mov.w        sl, #0
00511ea0: mov.w        sb, #0x7e0
00511ea4: ldr          r2, [r1], #4
00511ea8: ldr          r3, [r4], #4
00511eac: str.w        sl, [r0, #0xff4]
00511eb0: add          r3, r2
00511eb2: str.w        r3, [r0, #0xff0]
00511eb6: add          r0, sb
00511eb8: subs         r6, r6, #1
00511eba: bne          #0x511ea4
00511ebc: mov          r0, r5
00511ebe: movs         r6, #4
00511ec0: movw         r7, #0x4ef0
00511ec4: ldr          r2, [r1], #4
00511ec8: ldrh         r3, [r4], #4
00511ecc: subs         r6, r6, #1
00511ece: uxtah        r3, r3, r2
00511ed2: str          r3, [r0, r7]
00511ed4: add          r0, lr
00511ed6: bne          #0x511ec4
00511ed8: movw         r6, #0x2f70
00511edc: movs         r0, #4
00511ede: adds         r7, r6, #4
00511ee0: ldr          r3, [r4], #4
00511ee4: bic.w        r2, r3, r8
00511ee8: ldr          r3, [r1], #4
00511eec: str.w        sl, [r5, r7]
00511ef0: bic.w        r3, r3, r8
00511ef4: add          r3, r2
00511ef6: str          r3, [r5, r6]
00511ef8: add          r5, sb
00511efa: subs         r0, r0, #1
00511efc: bne          #0x511ee0
00511efe: b            #0x511f38
00511f00: ldr          r1, [pc, #0x40] ; literal 0x58603c ***!!! ERROR stats buffer = NULL in BF MULTI_ADD case!!!***
00511f02: ldr          r0, [pc, #0x3c] ; literal 0x5ed3b4
00511f04: bl           #0x426700
00511f08: movs         r0, #0xe
00511f0a: b            #0x511f3a
00511f0c: cbz          r1, #0x511f20
00511f0e: movs         r3, #0
00511f10: mov          r2, r7
00511f12: mov          r0, r5
00511f14: str.w        r8, [sp, #4]
00511f18: str          r6, [sp]
00511f1a: bl           #0x511f48
00511f1e: cbnz         r0, #0x511f3a
00511f20: cbz          r4, #0x511f38
00511f22: mov          r3, r6
00511f24: mov          r2, r7
00511f26: mov          r1, r4
00511f28: mov          r0, r5
00511f2a: str.w        r8, [sp, #4]
00511f2e: str.w        sb, [sp]
00511f32: bl           #0x511f48
00511f36: cbnz         r0, #0x511f3a
00511f38: movs         r0, #0
00511f3a: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
