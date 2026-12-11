004d6e78: push.w       {r4, r5, r6, r7, fp, lr}
004d6e7c: add.w        fp, sp, #0x10
004d6e80: movw         r0, #0xb90
004d6e84: movt         r0, #0x58
004d6e88: mov          r4, r3
004d6e8a: mov          r6, r2
004d6e8c: mov          r5, r1
004d6e8e: bl           #0x442b80
004d6e92: movs         r0, #0
004d6e94: movs         r7, #0
004d6e96: cmp          r5, #0
004d6e98: it           ne
004d6e9a: movne        r0, #1
004d6e9c: cmp          r6, #0
004d6e9e: it           ne
004d6ea0: movne        r7, #1
004d6ea2: cmp          r4, #0
004d6ea4: beq          #0x4d6f64
004d6ea6: cbnz         r0, #0x4d6eac
004d6ea8: cmp          r7, #0
004d6eaa: beq          #0x4d6f64
004d6eac: ldr          r3, [sp, #0x28]
004d6eae: cmp          r3, #0
004d6eb0: blt          #0x4d6ef2
004d6eb2: ldr          r1, [sp, #0x20]
004d6eb4: ldr          r2, [sp, #0x24]
004d6eb6: cmp          r1, r2
004d6eb8: beq          #0x4d6ef2
004d6eba: cbz          r0, #0x4d6eca
004d6ebc: cmp          r3, r1
004d6ebe: bge          #0x4d6eca
004d6ec0: vldr         s2, [pc, #0xc0]
004d6ec4: vldr         s3, [pc, #0xb8]
004d6ec8: b            #0x4d6f06
004d6eca: cbz          r7, #0x4d6ed0
004d6ecc: cmp          r3, r2
004d6ece: bgt          #0x4d6efe
004d6ed0: subs         r3, r2, r3
004d6ed2: subs         r2, r2, r1
004d6ed4: vmov         s0, r3
004d6ed8: vmov         s1, r2
004d6edc: vcvt.f32.s32 s2, s0
004d6ee0: vcvt.f32.s32 s0, s1
004d6ee4: vldr         s1, [pc, #0x9c]
004d6ee8: vdiv.f32     s2, s2, s0
004d6eec: vsub.f32     s3, s1, s2
004d6ef0: b            #0x4d6f06
004d6ef2: cbz          r0, #0x4d6efe
004d6ef4: vldr         s2, [pc, #0x8c]
004d6ef8: vldr         s3, [pc, #0x84]
004d6efc: b            #0x4d6f06
004d6efe: vldr         s3, [pc, #0x84]
004d6f02: vldr         s2, [pc, #0x7c]
004d6f06: ldr          r2, [sp, #0x1c]
004d6f08: ldr          r3, [sp, #0x18]
004d6f0a: mul          r1, r3, r2
004d6f0e: cbz          r0, #0x4d6f54
004d6f10: cbz          r7, #0x4d6f42
004d6f12: cbz          r5, #0x4d6f54
004d6f14: cbz          r6, #0x4d6f54
004d6f16: cbz          r1, #0x4d6f5e
004d6f18: subs         r0, r6, r4
004d6f1a: subs         r5, r5, r4
004d6f1c: adds         r3, r0, r4
004d6f1e: adds         r2, r5, r4
004d6f20: vldr         s0, [r3]
004d6f24: vldr         s1, [r2]
004d6f28: subs         r1, r1, #1
004d6f2a: vmul.f32     s0, s0, s3
004d6f2e: vmla.f32     s0, s1, s2
004d6f32: vstr         s0, [r4]
004d6f36: add.w        r4, r4, #4
004d6f3a: bne          #0x4d6f1c
004d6f3c: movs         r0, #0
004d6f3e: pop.w        {r4, r5, r6, r7, fp, pc}
004d6f42: cbz          r5, #0x4d6f54
004d6f44: lsls         r2, r1, #2
004d6f46: mov          r1, r5
004d6f48: mov          r0, r4
004d6f4a: bl           #0x4010e0
004d6f4e: movs         r0, #0
004d6f50: pop.w        {r4, r5, r6, r7, fp, pc}
004d6f54: lsls         r2, r1, #2
004d6f56: mov          r1, r6
004d6f58: mov          r0, r4
004d6f5a: bl           #0x4010e0
004d6f5e: movs         r0, #0
004d6f60: pop.w        {r4, r5, r6, r7, fp, pc}
004d6f64: movw         r0, #0xbe8
004d6f68: movt         r0, #0x58
004d6f6c: mov          r3, r6
004d6f6e: mov          r2, r5
004d6f70: mov          r1, r4
004d6f72: bl           #0x442b80
004d6f76: ldr          r0, [pc, #4]
004d6f78: pop.w        {r4, r5, r6, r7, fp, pc}
