004e4ea8: push.w       {r4, r5, r6, r7, fp, lr}
004e4eac: add.w        fp, sp, #0x10
004e4eb0: mov          r7, r2
004e4eb2: mov          r4, r0
004e4eb4: ldrh         r5, [r4, #0x10]
004e4eb6: cmp          r7, #1
004e4eb8: mov          r6, r1
004e4eba: bne          #0x4e4ebe
004e4ebc: ldrh         r5, [r4, #0x16]
004e4ebe: ldr          r3, [r4, #8]
004e4ec0: mov          r0, r3
004e4ec2: ldr          r3, [r3]
004e4ec4: ldr          r3, [r3]
004e4ec6: blx          r3
004e4ec8: cbz          r0, #0x4e4f30
004e4eca: ldr          r0, [r4, #8]
004e4ecc: movs         r1, #0
004e4ece: ldr          r3, [r0]
004e4ed0: ldr          r3, [r3, #8]
004e4ed2: blx          r3
004e4ed4: vmov         s0, r6
004e4ed8: vmov         s1, r5
004e4edc: vcvt.f32.s32 s2, s0
004e4ee0: vcvt.f32.s32 s1, s1
004e4ee4: vldr         s0, [r0]
004e4ee8: vsub.f32     s0, s0, s2
004e4eec: vabs.f32     s0, s0
004e4ef0: vcmpe.f32    s0, s1
004e4ef4: vmrs         apsr_nzcv, fpscr
004e4ef8: blt          #0x4e4f5e
004e4efa: ldr          r1, [r4, #8]
004e4efc: ldr          r3, [r1, #0xc]
004e4efe: cbnz         r3, #0x4e4f02
004e4f00: ldr          r3, [r1, #4]
004e4f02: subs         r3, r3, #1
004e4f04: str          r3, [r1, #0xc]
004e4f06: ldrd         r2, r3, [r1, #4]
004e4f0a: adds         r3, r3, #1
004e4f0c: str          r3, [r1, #8]
004e4f0e: cmp          r3, r2
004e4f10: bls          #0x4e4f14
004e4f12: str          r2, [r1, #8]
004e4f14: ldrd         r2, r3, [r1, #0xc]
004e4f18: mov          r0, r4
004e4f1a: add.w        r3, r3, r2, lsl #2
004e4f1e: mov          r2, r7
004e4f20: vstr         s2, [r3]
004e4f24: ldr          r1, [r4, #8]
004e4f26: bl           #0x4e4f70
004e4f2a: str          r0, [r4, #4]
004e4f2c: pop.w        {r4, r5, r6, r7, fp, pc}
004e4f30: ldr          r1, [r4, #8]
004e4f32: vmov         s0, r6
004e4f36: ldr          r3, [r1, #0xc]
004e4f38: vcvt.f32.s32 s0, s0
004e4f3c: cbnz         r3, #0x4e4f40
004e4f3e: ldr          r3, [r1, #4]
004e4f40: subs         r3, r3, #1
004e4f42: str          r3, [r1, #0xc]
004e4f44: ldrd         r2, r3, [r1, #4]
004e4f48: adds         r3, r3, #1
004e4f4a: str          r3, [r1, #8]
004e4f4c: cmp          r3, r2
004e4f4e: bls          #0x4e4f52
004e4f50: str          r2, [r1, #8]
004e4f52: ldrd         r2, r3, [r1, #0xc]
004e4f56: add.w        r3, r3, r2, lsl #2
004e4f5a: vstr         s0, [r3]
004e4f5e: ldr          r1, [r4, #8]
004e4f60: mov          r2, r7
004e4f62: mov          r0, r4
004e4f64: bl           #0x4e4f70
004e4f68: str          r0, [r4, #4]
004e4f6a: pop.w        {r4, r5, r6, r7, fp, pc}
