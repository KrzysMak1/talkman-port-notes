004b6084: push.w       {r3, r4, fp, lr}
004b6088: add.w        fp, sp, #8
004b608c: cmp          r1, #1
004b608e: bne          #0x4b60f6
004b6090: ldr          r2, [r0, #0x10]
004b6092: vldr         s1, [pc, #0x80]
004b6096: ldrsh.w      r1, [r0, #0x26]
004b609a: vldr         s0, [r2, #0x14]
004b609e: vcmpe.f32    s0, s1
004b60a2: vmrs         apsr_nzcv, fpscr
004b60a6: blt          #0x4b60b8
004b60a8: vldr         s1, [pc, #0x64]
004b60ac: vcmpe.f32    s0, s1
004b60b0: vmrs         apsr_nzcv, fpscr
004b60b4: bls          #0x4b60bc
004b60b6: b            #0x4b60c0
004b60b8: vmov.f32     s0, s1
004b60bc: vmov.f32     s1, s0
004b60c0: ldrd         r4, r3, [r2, #4]
004b60c4: str          r1, [r2, #0xc]
004b60c6: vmov         s0, r3
004b60ca: vcvt.f32.u32 s0, s0
004b60ce: vmul.f32     s0, s0, s1
004b60d2: vcvt.s32.f32 s0, s0
004b60d6: vmov         r3, s0
004b60da: add          r3, r1
004b60dc: cmp          r3, #0
004b60de: mov          r1, r3
004b60e0: it           lt
004b60e2: movlt        r1, #0
004b60e4: cmp          r1, r4
004b60e6: str          r3, [r2, #0x10]
004b60e8: bgt          #0x4b60f2
004b60ea: cmp          r3, #0
004b60ec: bge          #0x4b60f4
004b60ee: movs         r3, #0
004b60f0: b            #0x4b60f4
004b60f2: mov          r3, r4
004b60f4: str          r3, [r2, #0x10]
004b60f6: ldr          r3, [r0, #0x10]
004b60f8: ldr          r3, [r3, #0x10]
004b60fa: str          r3, [r0, #0x34]
004b60fc: movs         r3, #0
004b60fe: str          r3, [r0, #0x38]
004b6100: movs         r3, #0x14
004b6102: str          r3, [r0, #0x30]
004b6104: movs         r3, #1
004b6106: strb.w       r3, [r0, #0x40]
004b610a: pop.w        {r3, r4, fp, pc}
