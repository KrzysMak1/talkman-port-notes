004aef58: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
004aef5c: add.w        fp, sp, #0x18
004aef60: mov          r7, r2
004aef62: vldr         s2, [pc, #0xb0]
004aef66: mov          r6, r3
004aef68: vmov.f32     s12, s1
004aef6c: vmov.f32     s13, s0
004aef70: mov          r8, r1
004aef72: mov          r3, r0
004aef74: cbz          r7, #0x4aef7a
004aef76: vldr         s2, [pc, #0x98]
004aef7a: vldr         s4, [r6, #0x18]
004aef7e: vldr         s0, [r6, #0x80]
004aef82: vldr         s1, [pc, #0x88]
004aef86: mov          r0, r7
004aef88: vmov.f32     s3, s12
004aef8c: bl           #0x4af7bc
004aef90: ldr          r5, [sp, #0x20]
004aef92: vstr         s0, [r3]
004aef96: vldr         s4, [pc, #0x70]
004aef9a: ldrh         r4, [r5, #0x3a]
004aef9c: vmov         s0, r4
004aefa0: vcvt.f32.s32 s3, s0
004aefa4: vcmpe.f32    s3, s4
004aefa8: vmrs         apsr_nzcv, fpscr
004aefac: bls          #0x4aefb2
004aefae: vmov.f32     s3, s4
004aefb2: ldrb         r3, [r5, #0x1f]
004aefb4: cbz          r3, #0x4aefcc
004aefb6: vldr         s0, [pc, #0x4c]
004aefba: vadd.f32     s3, s3, s0
004aefbe: vcmpe.f32    s3, s4
004aefc2: vmrs         apsr_nzcv, fpscr
004aefc6: bls          #0x4aefcc
004aefc8: vmov.f32     s3, s4
004aefcc: ldr          r3, [r5, #0x10]
004aefce: cmp          r3, #3
004aefd0: bne          #0x4aefd6
004aefd2: vmov.f32     s3, s4
004aefd6: vldr         s2, [r6, #0x50]
004aefda: vldr         s1, [r6, #0x28]
004aefde: vmov.f32     s0, s3
004aefe2: bl           #0x4af478
004aefe6: ldr          r1, [sp, #0x24]
004aefe8: vmov.f32     s2, s0
004aefec: vmov.f32     s0, s13
004aeff0: mov          r2, r6
004aeff2: mov          r0, r7
004aeff4: vmov.f32     s1, s12
004aeff8: bl           #0x4af8e0
004aeffc: vstr         s0, [r8]
004af000: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
