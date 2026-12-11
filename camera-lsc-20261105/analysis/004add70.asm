004add70: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004add74: add.w        fp, sp, #0x1c
004add78: vpush        {d8, d9}
004add7c: sub          sp, #0x24
004add7e: str          r3, [sp, #0x1c]
004add80: mov          r6, r2
004add82: ldr          r0, [sp, #0x5c]
004add84: mov          r8, r1
004add86: ldr          r3, [r0]
004add88: ldrb         r7, [r0, #4]
004add8a: str          r3, [sp, #0x18]
004add8c: cmp          r3, #0
004add8e: beq.w        #0x4adec6
004add92: cmp          r7, #0
004add94: beq.w        #0x4adec6
004add98: ldr          r0, [r6, #0xc]
004add9a: cmp          r0, #0
004add9c: beq.w        #0x4adec6
004adda0: ldr          r0, [r6, #0x10]
004adda2: cmp          r0, #0
004adda4: beq.w        #0x4adec6
004adda8: ldr          r0, [r6, #0x14]
004addaa: cmp          r0, #0
004addac: beq.w        #0x4adec6
004addb0: cmp          r1, #0
004addb2: beq.w        #0x4adec6
004addb6: ldr          r4, [sp, #0x60]
004addb8: movs         r1, #0
004addba: mov          r0, r8
004addbc: adds         r3, r4, #1
004addbe: lsls         r2, r3, #2
004addc0: bl           #0x401040
004addc4: ldrsh.w      r1, [r6, #0x32]
004addc8: ldrsh.w      sl, [r6, #0x34]
004addcc: cmp          r7, #0
004addce: str          r1, [sp, #0x20]
004addd0: beq          #0x4adeac
004addd2: vldr         s16, [pc, #0x104]
004addd6: vldr         d9, [pc, #0xf8]
004addda: sub.w        sb, r1, #1
004addde: sub.w        r5, sl, #1
004adde2: ldr          r2, [sp, #0x18]
004adde4: ldr          r3, [r2], #4
004adde8: str          r2, [sp, #0x18]
004addea: vldr         s0, [r3, #8]
004addee: vldr         s1, [r3]
004addf2: vldr         s8, [r3, #0xc]
004addf6: vldr         s10, [r3, #4]
004addfa: vmul.f32     s0, s0, s16
004addfe: vmul.f32     s1, s1, s16
004ade02: vcvt.f64.f32 d1, s0
004ade06: vcvt.f64.f32 d2, s1
004ade0a: vadd.f64     d3, d1, d9
004ade0e: vmul.f32     s9, s8, s16
004ade12: vadd.f64     d2, d2, d9
004ade16: vcvt.s32.f64 s0, d3
004ade1a: vmul.f32     s2, s10, s16
004ade1e: vcvt.s32.f64 s1, d2
004ade22: vmov         r3, s0
004ade26: vcvt.f64.f32 d2, s9
004ade2a: vmov         r2, s1
004ade2e: vcvt.f64.f32 d3, s2
004ade32: mul          r1, r3, r1
004ade36: mul          r2, r2, sb
004ade3a: vadd.f64     d0, d2, d9
004ade3e: vadd.f64     d1, d3, d9
004ade42: add.w        r3, r1, #0x80
004ade46: lsls         r0, r3, #4
004ade48: adds         r2, #0x80
004ade4a: vcvt.s32.f64 s0, d0
004ade4e: vcvt.s32.f64 s1, d1
004ade52: asrs         r3, r0, #0xc
004ade54: lsl.w        lr, r2, #4
004ade58: add.w        r1, r3, lr, asr #12
004ade5c: vmov         r3, s1
004ade60: subs         r0, r1, #1
004ade62: mul          r3, r5, r3
004ade66: cmp          r0, sb
004ade68: it           gt
004ade6a: movgt        r0, sb
004ade6c: adds         r3, #0x80
004ade6e: vmov         r1, s0
004ade72: lsls         r3, r3, #4
004ade74: asrs         r2, r3, #0xc
004ade76: mul          r3, r1, sl
004ade7a: str          r0, [sp]
004ade7c: mov          r0, r6
004ade7e: adds         r3, #0x80
004ade80: lsls         r3, r3, #4
004ade82: add.w        r3, r2, r3, asr #12
004ade86: subs         r3, r3, #1
004ade88: cmp          r3, r5
004ade8a: it           gt
004ade8c: movgt        r3, r5
004ade8e: movs         r1, #0
004ade90: str          r2, [sp, #4]
004ade92: mov          r2, r4
004ade94: str          r3, [sp, #8]
004ade96: str          r1, [sp, #0x10]
004ade98: ldr          r1, [sp, #0x1c]
004ade9a: asr.w        r3, lr, #0xc
004ade9e: str          r1, [sp, #0xc]
004adea0: mov          r1, r8
004adea2: bl           #0x4aeac8
004adea6: ldr          r1, [sp, #0x20]
004adea8: subs         r7, r7, #1
004adeaa: bne          #0x4adde2
004adeac: cmp          r4, #1
004adeae: blo          #0x4adec6
004adeb0: add.w        r1, r8, #4
004adeb4: ldr          r2, [r1, #-0x4]
004adeb8: ldr          r3, [r1], #4
004adebc: add          r3, r2
004adebe: str          r3, [r1, #-0x4]
004adec2: subs         r4, r4, #1
004adec4: bne          #0x4adeb4
004adec6: add          sp, #0x24
004adec8: vpop         {d8, d9}
004adecc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
