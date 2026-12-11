004b5f98: push.w       {r3, r4, r5, r6, fp, lr}
004b5f9c: add.w        fp, sp, #0x10
004b5fa0: ldrsh.w      r4, [r0, #0x26]
004b5fa4: cmp          r1, #3
004b5fa6: bhi          #0x4b5ffc
004b5fa8: tbb          [pc, r1]
004b5fac: movs         r6, #2
004b5fae: cmp          r0, #0x28
004b5fb0: ldr          r4, [r0, #0x14]
004b5fb2: cmp.w        r2, #0x3e8
004b5fb6: ldrsh.w      r3, [r4, #0xe]
004b5fba: bhi          #0x4b5ff0
004b5fbc: ldr          r1, [r4, #4]
004b5fbe: ldrsh.w      r3, [r4, #0xc]
004b5fc2: adds         r6, r3, r1
004b5fc4: ldrsh.w      r3, [r4, #0x12]
004b5fc8: subs         r3, r3, r1
004b5fca: subs         r5, r3, r6
004b5fcc: cmp          r5, #0
004b5fce: bgt          #0x4b5fdc
004b5fd0: mvn          r3, #0
004b5fd4: str          r3, [r4, #8]
004b5fd6: ldr          r3, [r0, #0x14]
004b5fd8: ldr          r4, [r3, #8]
004b5fda: b            #0x4b5ffc
004b5fdc: ldr          r3, [pc, #0xa0] ; literal 0x10624dd3
004b5fde: mul          r1, r5, r2
004b5fe2: smull        r3, r2, r1, r3
004b5fe6: asrs         r3, r2, #6
004b5fe8: add.w        r3, r3, r3, lsr #31
004b5fec: subs         r3, r5, r3
004b5fee: add          r3, r6
004b5ff0: str          r3, [r4, #8]
004b5ff2: ldr          r3, [r0, #0x14]
004b5ff4: ldr          r4, [r3, #8]
004b5ff6: b            #0x4b5ffc
004b5ff8: ldrsh.w      r4, [r0, #0x28]
004b5ffc: ldr          r1, [r0, #0x10]
004b5ffe: vldr         s1, [pc, #0x7c]
004b6002: vldr         s0, [r1, #0x14]
004b6006: vcmpe.f32    s0, s1
004b600a: vmrs         apsr_nzcv, fpscr
004b600e: blt          #0x4b6020
004b6010: vldr         s1, [pc, #0x64]
004b6014: vcmpe.f32    s0, s1
004b6018: vmrs         apsr_nzcv, fpscr
004b601c: bls          #0x4b6024
004b601e: b            #0x4b6028
004b6020: vmov.f32     s0, s1
004b6024: vmov.f32     s1, s0
004b6028: ldr          r3, [r1, #8]
004b602a: str          r4, [r1, #0xc]
004b602c: vmov         s0, r3
004b6030: vcvt.f32.u32 s0, s0
004b6034: vmul.f32     s0, s0, s1
004b6038: vcvt.s32.f32 s0, s0
004b603c: vmov         r3, s0
004b6040: add          r3, r4
004b6042: ldr          r4, [r1, #4]
004b6044: cmp          r3, #0
004b6046: mov          r2, r3
004b6048: it           lt
004b604a: movlt        r2, #0
004b604c: cmp          r2, r4
004b604e: str          r3, [r1, #0x10]
004b6050: bgt          #0x4b605a
004b6052: cmp          r3, #0
004b6054: bge          #0x4b605c
004b6056: movs         r3, #0
004b6058: b            #0x4b605c
004b605a: mov          r3, r4
004b605c: str          r3, [r1, #0x10]
004b605e: ldr          r3, [r0, #0x10]
004b6060: ldr          r3, [r3, #0x10]
004b6062: str          r3, [r0, #0x34]
004b6064: movs         r3, #0
004b6066: str          r3, [r0, #0x38]
004b6068: movs         r3, #0x14
004b606a: str          r3, [r0, #0x30]
004b606c: movs         r3, #1
004b606e: strb.w       r3, [r0, #0x40]
004b6072: pop.w        {r3, r4, r5, r6, fp, pc}
