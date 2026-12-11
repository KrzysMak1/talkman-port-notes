004aeb80: push.w       {r3, r4, fp, lr}
004aeb84: add.w        fp, sp, #8
004aeb88: vmov.f32     s1, s0
004aeb8c: vmov         s0, r2
004aeb90: cmp          r1, #1
004aeb92: mov          r4, r0
004aeb94: vcvt.f32.u32 s0, s0
004aeb98: it           ls
004aeb9a: movls        r1, #1
004aeb9c: ldr.w        r3, [r4, r1, lsl #2]
004aeba0: vmul.f32     s0, s0, s1
004aeba4: vcvt.u32.f32 s0, s0
004aeba8: vmov         r0, s0
004aebac: cmp          r3, r0
004aebae: blo          #0x4aebc0
004aebb0: add.w        r2, r4, r1, lsl #2
004aebb4: cbz          r1, #0x4aebc0
004aebb6: ldr          r3, [r2, #-0x4]!
004aebba: subs         r1, r1, #1
004aebbc: cmp          r3, r0
004aebbe: bhs          #0x4aebb4
004aebc0: ldr.w        r2, [r4, r1, lsl #2]
004aebc4: vldr         s1, [pc, #0x3c]
004aebc8: add.w        r3, r4, r1, lsl #2
004aebcc: cmp          r0, r2
004aebce: blo          #0x4aebf2
004aebd0: ldr          r4, [r3, #4]
004aebd2: cmp          r0, r4
004aebd4: bhi          #0x4aebf2
004aebd6: cmp          r4, r2
004aebd8: bls          #0x4aebf2
004aebda: subs         r3, r0, r2
004aebdc: subs         r2, r4, r2
004aebde: vmov         s0, r3
004aebe2: vmov         s1, r2
004aebe6: vcvt.f32.u32 s2, s0
004aebea: vcvt.f32.u32 s0, s1
004aebee: vdiv.f32     s1, s2, s0
004aebf2: vmov         s0, r1
004aebf6: vcvt.f32.u32 s0, s0
004aebfa: vadd.f32     s0, s0, s1
004aebfe: pop.w        {r3, r4, fp, pc}
