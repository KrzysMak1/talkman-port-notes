004aec08: push.w       {r3, r4, r5, r6, fp, lr}
004aec0c: add.w        fp, sp, #0x10
004aec10: movs         r6, #0
004aec12: movs         r4, #1
004aec14: cmp          r1, #1
004aec16: blo          #0x4aec2e
004aec18: adds         r5, r0, #4
004aec1a: ldr          r0, [r5], #4
004aec1e: ldr          r3, [r5, #-0x8]
004aec22: subs         r3, r0, r3
004aec24: mla          r6, r3, r4, r6
004aec28: adds         r4, r4, #1
004aec2a: cmp          r4, r1
004aec2c: bls          #0x4aec1a
004aec2e: cmp          r2, #1
004aec30: it           ls
004aec32: movls        r2, #1
004aec34: vmov         s0, r6
004aec38: vmov         s1, r2
004aec3c: vcvt.f32.u32 s2, s0
004aec40: vcvt.f32.u32 s0, s1
004aec44: vdiv.f32     s0, s2, s0
004aec48: pop.w        {r3, r4, r5, r6, fp, pc}
