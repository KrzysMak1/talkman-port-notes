00001dd4: push.w       {r4, r5, r6, r7, r8, lr}
00001dd8: sub          sp, #0x10
00001dda: mov          r6, r0
00001ddc: mov          r5, r1
00001dde: cmp          r6, #0
00001de0: beq          #0x1ed2
00001de2: cmp          r5, #0
00001de4: beq          #0x1ed2
00001de6: add.w        r8, r6, #0x10
00001dea: mov          r0, r8
00001dec: blx          #0xce8
00001df0: movw         r0, #0x312c
00001df4: ldr          r6, [r6, r0]
00001df6: cmp          r6, #0
00001df8: beq          #0x1ef2
00001dfa: movw         r0, #0x1e94
00001dfe: mov          r1, r5
00001e00: add          r0, r6
00001e02: mov.w        r2, #0x27c
00001e06: blx          #0xd30
00001e0a: ldrd         r0, r1, [r5, #0xc]
00001e0e: adds         r1, #1
00001e10: subs         r0, r1, r0
00001e12: movw         r1, #0x2118
00001e16: str          r0, [r6, r1]
00001e18: ldrd         r0, r1, [r5, #0x14]
00001e1c: adds         r1, #1
00001e1e: subs         r0, r1, r0
00001e20: movw         r1, #0x211c
00001e24: str          r0, [r6, r1]
00001e26: movs         r0, #0x12
00001e28: movs         r1, #0xe
00001e2a: strd         r0, r1, [r6, #0x150]
00001e2e: ldrd         r0, r1, [r5, #0xc]
00001e32: adds         r1, #1
00001e34: subs         r0, r1, r0
00001e36: lsrs         r0, r0, #2
00001e38: str          r0, [r6, #0x54]
00001e3a: ldrd         r0, r1, [r5, #0x14]
00001e3e: adds         r1, #1
00001e40: subs         r0, r1, r0
00001e42: lsrs         r0, r0, #2
00001e44: str          r0, [r6, #0x58]
00001e46: ldrd         r0, r1, [r5, #0xc]
00001e4a: adds         r1, #1
00001e4c: subs         r0, r1, r0
00001e4e: lsrs         r0, r0, #1
00001e50: str          r0, [r6, #0x5c]
00001e52: ldrd         r0, r1, [r5, #0x14]
00001e56: adds         r1, #1
00001e58: subs         r0, r1, r0
00001e5a: lsrs         r0, r0, #1
00001e5c: str          r0, [r6, #0x60]
00001e5e: ldm.w        r6, {r0, r1, ip}
00001e62: ldrd         r3, r5, [r6, #0xc]
00001e66: ldrd         r4, r7, [r6, #0x14]
00001e6a: ldr          r2, [r6, #0x1c]
00001e6c: strd         r0, r1, [r6]
00001e70: movw         r0, #0x79c
00001e74: movt         r0, #0x31
00001e78: movw         r1, #0x864
00001e7c: bfi          r5, r0, #0, #0x19
00001e80: and          r0, r2, #0x80008000
00001e84: movt         r1, #0x7381
00001e88: orrs         r0, r1
00001e8a: movw         r1, #0x864
00001e8e: str          r5, [r6, #0x10]
00001e90: str          r0, [r6, #0x1c]
00001e92: and          r0, r7, #0x80008000
00001e96: movt         r1, #0xf81
00001e9a: orrs         r0, r1
00001e9c: str          r0, [r6, #0x18]
00001e9e: movw         r0, #0x8000
00001ea2: movt         r0, #0xe0e0
00001ea6: movw         r1, #0x739c
00001eaa: ands         r0, r4
00001eac: movt         r1, #0x201
00001eb0: orrs         r0, r1
00001eb2: str          r0, [r6, #0x14]
00001eb4: and          r0, r3, #0xc000c000
00001eb8: orr          r0, r0, #0x1e001e
00001ebc: str          r0, [r6, #0xc]
00001ebe: and          r0, ip, #0xc000c000
00001ec2: orr          r0, r0, #0x1e001e
00001ec6: str          r0, [r6, #8]
00001ec8: mov          r0, r8
00001eca: blx          #0xcf4
00001ece: movs         r5, #1
00001ed0: b            #0x1f14
00001ed2: ldr          r1, [pc, #0x48] ; 0x1aa0
00001ed4: movw         r0, #0x32f
00001ed8: ldr          r2, [pc, #0x44] ; 0x1b1f
00001eda: ldr          r3, [pc, #0x48] ; 0x1f13
00001edc: add          r1, pc
00001ede: add          r2, pc
00001ee0: strd         r0, r6, [sp]
00001ee4: add          r3, pc
00001ee6: movs         r0, #6
00001ee8: str          r5, [sp, #8]
00001eea: blx          #0xc1c
00001eee: movs         r5, #0
00001ef0: b            #0x1f14
00001ef2: ldr          r1, [pc, #0x34] ; 0x1a7e
00001ef4: movs         r5, #0
00001ef6: ldr          r2, [pc, #0x34] ; 0x1ca1
00001ef8: movw         r0, #0x339
00001efc: ldr          r3, [pc, #0x30] ; 0x1ef1
00001efe: add          r1, pc
00001f00: add          r2, pc
00001f02: strd         r0, r5, [sp]
00001f06: add          r3, pc
00001f08: movs         r0, #6
00001f0a: blx          #0xc1c
00001f0e: mov          r0, r8
00001f10: blx          #0xcf4
00001f14: mov          r0, r5
00001f16: add          sp, #0x10
00001f18: pop.w        {r4, r5, r6, r7, r8, pc}
00001f1c: subs         r0, r4, r2
00001f1e: movs         r0, r0
00001f20: subs         r7, r3, r4
00001f22: movs         r0, r0
00001f24: subs         r3, r2, #4
00001f26: movs         r0, r0
00001f28: subs         r6, r7, r1
00001f2a: movs         r0, r0
00001f2c: adds         r1, r4, #2
00001f2e: movs         r0, r0
00001f30: subs         r1, r6, #3
00001f32: movs         r0, r0
