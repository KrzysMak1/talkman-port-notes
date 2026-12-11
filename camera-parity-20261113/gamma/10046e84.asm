10046e84: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
10046e88: add.w        fp, sp, #0x18
10046e8c: ldr          r0, [r1, #4]
10046e8e: movs         r4, #1
10046e90: mov          r6, r3
10046e92: mov          r7, r2
10046e94: mov          r8, r1
10046e96: cbnz         r0, #0x10046ea6
10046e98: movw         r0, #0x2d0
10046e9c: movt         r0, #0x102d
10046ea0: movs         r1, #0
10046ea2: bl           #0x1003fda0
10046ea6: ldr          r0, [r7, #4]
10046ea8: cbnz         r0, #0x10046eb8
10046eaa: movw         r0, #0x320
10046eae: movt         r0, #0x102d
10046eb2: movs         r1, #0
10046eb4: bl           #0x1003fda0
10046eb8: ldr          r0, [r6, #4]
10046eba: cbnz         r0, #0x10046eca
10046ebc: movw         r0, #0x370
10046ec0: movt         r0, #0x102d
10046ec4: movs         r1, #0
10046ec6: bl           #0x1003fda0
10046eca: ldr          r5, [sp, #0x20]
10046ecc: ldr          r3, [r5, #4]
10046ece: cbnz         r3, #0x10046ede
10046ed0: movw         r0, #0x3c0
10046ed4: movt         r0, #0x102d
10046ed8: movs         r1, #0
10046eda: bl           #0x1003fda0
10046ede: ldr          r1, [sp, #0x24]
10046ee0: ldrd         r2, r3, [r1, #4]
10046ee4: cmp          r2, r3
10046ee6: ldrh         r2, [r1, #0xe]
10046ee8: ldrh         r3, [r1, #0xc]
10046eea: ldr          r1, [sp, #0x28]
10046eec: it           hi
10046eee: movhi        r4, #0
10046ef0: cmp          r3, r2
10046ef2: ldrd         r2, r3, [r1, #4]
10046ef6: it           hi
10046ef8: movhi        r4, #0
10046efa: cmp          r2, r3
10046efc: ldrh         r2, [r1, #0xe]
10046efe: ldrh         r3, [r1, #0xc]
10046f00: ldr          r1, [sp, #0x2c]
10046f02: it           hi
10046f04: movhi        r4, #0
10046f06: cmp          r3, r2
10046f08: ldrd         r2, r3, [r1, #4]
10046f0c: it           hi
10046f0e: movhi        r4, #0
10046f10: cmp          r2, r3
10046f12: ldrh         r2, [r1, #0xe]
10046f14: ldrh         r3, [r1, #0xc]
10046f16: it           hi
10046f18: movhi        r4, #0
10046f1a: cmp          r3, r2
10046f1c: ldr          r2, [sp, #0x30]
10046f1e: it           hi
10046f20: movhi        r4, #0
10046f22: ldrsh.w      r3, [r2, #6]
10046f26: cmn.w        r3, #1
10046f2a: blt          #0x10046f4a
10046f2c: ldrsh.w      r3, [r2, #4]
10046f30: cmn.w        r3, #1
10046f34: blt          #0x10046f4a
10046f36: ldrsh.w      r3, [r2, #8]
10046f3a: cmn.w        r3, #1
10046f3e: blt          #0x10046f4a
10046f40: ldrsh.w      r3, [r2, #0xa]
10046f44: cmn.w        r3, #1
10046f48: bge          #0x10046f4c
10046f4a: movs         r4, #0
10046f4c: ldr          r2, [sp, #0x34]
10046f4e: ldrb         r3, [r2, #6]
10046f50: cmp          r3, #1
10046f52: ldrb         r3, [r2, #7]
10046f54: it           lo
10046f56: movlo        r4, #0
10046f58: cmp          r3, #1
10046f5a: ldrb         r3, [r2, #4]
10046f5c: it           lo
10046f5e: movlo        r4, #0
10046f60: cmp          r3, #1
10046f62: ldrh         r3, [r2, #8]
10046f64: it           lo
10046f66: movlo        r4, #0
10046f68: cmp          r3, #1
10046f6a: ldrh         r3, [r2, #0xa]
10046f6c: it           lo
10046f6e: movlo        r4, #0
10046f70: cmp          r3, #1
10046f72: ldrh         r3, [r2, #0xc]
10046f74: it           lo
10046f76: movlo        r4, #0
10046f78: cmp          r3, #1
10046f7a: ldrh         r3, [r2, #0xe]
10046f7c: it           lo
10046f7e: movlo        r4, #0
10046f80: cmp          r3, #1
10046f82: movw         r3, #0xcc40
10046f86: movt         r3, #0x1024
10046f8a: it           lo
10046f8c: movlo        r4, #0
10046f8e: mov          r0, r4
10046f90: str.w        r3, [r8]
10046f94: str          r3, [r7]
10046f96: str          r3, [r6]
10046f98: str          r3, [r5]
10046f9a: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
