00004ebc: push         {r4, r5, r6, r7, lr}
00004ebe: sub          sp, #0xc
00004ec0: mov          r4, r0
00004ec2: mov          r5, r1
00004ec4: cbz          r4, #0x4f0c
00004ec6: cbz          r5, #0x4f0c
00004ec8: movw         r0, #0x312c
00004ecc: ldr          r7, [r4, r0]
00004ece: cbz          r7, #0x4f2a
00004ed0: add.w        r6, r4, #0x10
00004ed4: mov          r0, r6
00004ed6: blx          #0x1794
00004eda: ldrd         r1, r2, [r5]
00004ede: movw         r0, #0x2c64
00004ee2: str          r2, [r7, r0]
00004ee4: movw         r0, #0x2c60
00004ee8: movw         r2, #0x9848
00004eec: str          r1, [r7, r0]
00004eee: movw         r0, #0x2c68
00004ef2: add          r0, r7
00004ef4: ldr          r1, [r5]
00004ef6: blx          #0x1818
00004efa: movw         r0, #0xc4b0
00004efe: movs         r5, #1
00004f00: str          r5, [r7, r0]
00004f02: mov          r0, r6
00004f04: str          r5, [r4, #0x48]
00004f06: blx          #0x17a0
00004f0a: b            #0x4f46
00004f0c: ldr          r1, [pc, #0x3c]
00004f0e: movw         r0, #0xcda
00004f12: ldr          r2, [pc, #0x3c]
00004f14: ldr          r3, [pc, #0x3c]
00004f16: add          r1, pc
00004f18: add          r2, pc
00004f1a: stm.w        sp, {r0, r4, r5}
00004f1e: add          r3, pc
00004f20: movs         r0, #6
00004f22: blx          #0x1614
00004f26: movs         r5, #0
00004f28: b            #0x4f46
00004f2a: ldr          r1, [pc, #0x2c]
00004f2c: movs         r5, #0
00004f2e: ldr          r2, [pc, #0x2c]
00004f30: movw         r0, #0xce2
00004f34: ldr          r3, [pc, #0x28]
00004f36: add          r1, pc
00004f38: add          r2, pc
00004f3a: strd         r0, r5, [sp]
00004f3e: add          r3, pc
00004f40: movs         r0, #6
00004f42: blx          #0x1614
00004f46: mov          r0, r5
00004f48: add          sp, #0xc
00004f4a: pop          {r4, r5, r6, r7, pc}
00004f4c: cmp          r6, #0xc2
00004f4e: movs         r0, r0
00004f50: cmp          r7, #0xb2
00004f52: movs         r0, r0
00004f54: adds         r7, #0x15
00004f56: movs         r0, r0
00004f58: cmp          r6, #0xa2
00004f5a: movs         r0, r0
00004f5c: adds         r3, #0xac
00004f5e: movs         r0, r0
00004f60: adds         r6, #0xf5
00004f62: movs         r0, r0
