004af17c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004af180: add.w        fp, sp, #0x1c
004af184: vpush        {d8, d9, d10}
004af188: sub          sp, #0x2c
004af18a: ldr.w        r8, [sp, #0x74]
004af18e: strd         r1, r3, [sp, #0x24]
004af192: mov          r4, r0
004af194: ldrsh.w      r1, [r8, #4]
004af198: ldr          r0, [sp, #0x6c]
004af19a: mov          r7, r2
004af19c: bl           #0x4aecc8
004af1a0: ldr.w        sb, [sp, #0x78]
004af1a4: vldr         s18, [pc, #0x1f8]
004af1a8: ldrb.w       sl, [sp, #0x70]
004af1ac: ldr.w        r5, [sb, #0x10]
004af1b0: add          r3, sp, #0x20
004af1b2: add          r2, sp, #0x10
004af1b4: add          r1, sp, #0x14
004af1b6: str          r5, [sp]
004af1b8: vmov.f32     s19, s0
004af1bc: vstr         s18, [sp, #0x14]
004af1c0: vstr         s18, [sp, #0x10]
004af1c4: vstr         s18, [sp, #0x20]
004af1c8: str.w        r8, [sp, #8]
004af1cc: str.w        sl, [sp, #4]
004af1d0: bl           #0x4aee0c
004af1d4: ldr.w        r6, [sb, #0x34]
004af1d8: cmp.w        sl, #0
004af1dc: beq          #0x4af1e2
004af1de: ldr.w        r6, [r4, #0x5d4]
004af1e2: vmov         s1, r6
004af1e6: ldr.w        sl, [sp, #0x68]
004af1ea: vldr         s0, [sp, #0x10]
004af1ee: ldrb.w       r2, [sp, #0x70]
004af1f2: vcvt.f32.s32 s1, s1
004af1f6: add          r1, sp, #0x1c
004af1f8: add          r0, sp, #0x18
004af1fa: mov          r3, sl
004af1fc: vstr         s18, [sp, #0x18]
004af200: vstr         s18, [sp, #0x1c]
004af204: str          r7, [sp, #4]
004af206: str.w        sb, [sp]
004af20a: bl           #0x4aef58
004af20e: vldr         s2, [sl, #0x80]
004af212: vldr         s0, [sl]
004af216: vldr         s3, [sp, #0x18]
004af21a: vldr         s1, [sp, #0x1c]
004af21e: ldr.w        r3, [r8, #8]
004af222: ldrh.w       r0, [sb, #0x38]
004af226: vadd.f32     s8, s2, s0
004af22a: vadd.f32     s21, s1, s3
004af22e: cmp          r0, r3
004af230: it           gt
004af232: movgt        r0, r3
004af234: vdiv.f32     s9, s8, s21
004af238: cmp          r5, #2
004af23a: beq          #0x4af244
004af23c: cmp          r5, #3
004af23e: bne          #0x4af246
004af240: movs         r0, #1
004af242: b            #0x4af246
004af244: adds         r0, #0xa
004af246: mov          r2, sl
004af248: mov          r1, r6
004af24a: bl           #0x4afaf0
004af24e: vldr         s6, [sl, #0x18]
004af252: vldr         s4, [sp, #0x20]
004af256: vmul.f32     s5, s0, s9
004af25a: vmov.f32     s20, s0
004af25e: vmul.f32     s4, s6, s4
004af262: add          r2, sp, #0x20
004af264: add          r1, sp, #0x10
004af266: vmul.f32     s4, s5, s4
004af26a: add          r0, sp, #0x14
004af26c: mov          r3, sl
004af26e: vdiv.f32     s4, s4, s8
004af272: vmov.f32     s0, s19
004af276: str.w        r8, [sp]
004af27a: vstr         s4, [sp, #0x20]
004af27e: bl           #0x4af018
004af282: vldr         s2, [sp, #0x20]
004af286: vldr         s16, [sp, #0x14]
004af28a: vcmpe.f32    s2, s16
004af28e: vmrs         apsr_nzcv, fpscr
004af292: blt          #0x4af29a
004af294: vmov.f32     s4, s2
004af298: b            #0x4af29e
004af29a: vmov.f32     s4, s16
004af29e: vldr         s17, [sp, #0x10]
004af2a2: vcmpe.f32    s4, s17
004af2a6: vmrs         apsr_nzcv, fpscr
004af2aa: bhi          #0x4af2bc
004af2ac: vcmpe.f32    s2, s16
004af2b0: vmrs         apsr_nzcv, fpscr
004af2b4: bge          #0x4af2c0
004af2b6: vmov.f32     s2, s16
004af2ba: b            #0x4af2c0
004af2bc: vmov.f32     s2, s17
004af2c0: ldrb.w       r3, [r4, #0x2f]
004af2c4: ldrb.w       r2, [r4, #0x28]
004af2c8: vldr         s1, [sb, #0x2c]
004af2cc: cbnz         r3, #0x4af2fe
004af2ce: ldr          r5, [sp, #0x24]
004af2d0: movs         r3, #1
004af2d2: vcmpe.f32    s1, #0
004af2d6: strb         r3, [r5]
004af2d8: vmrs         apsr_nzcv, fpscr
004af2dc: blo          #0x4af2f2
004af2de: cbz          r2, #0x4af2ee
004af2e0: vmov.f32     s0, s2
004af2e4: bl           #0x4b41ec
004af2e8: movs         r3, #0
004af2ea: strb         r3, [r5]
004af2ec: b            #0x4af2fa
004af2ee: vmov.f32     s1, s18
004af2f2: vmov.f32     s0, s2
004af2f6: bl           #0x4b41ec
004af2fa: vmov.f32     s2, s0
004af2fe: vldr         s0, [pc, #0x9c]
004af302: vcmpe.f32    s2, s0
004af306: vmrs         apsr_nzcv, fpscr
004af30a: bge          #0x4af310
004af30c: vmov.f32     s2, s0
004af310: vldr         s1, [pc, #0x84]
004af314: vcvt.s32.f32 s0, s21
004af318: vmov         r2, s0
004af31c: vmul.f32     s0, s20, s1
004af320: str.w        r2, [r4, #0x71c]
004af324: vcvt.s32.f32 s0, s0
004af328: vmov         r1, s0
004af32c: vcvt.s32.f32 s0, s2
004af330: str.w        r1, [r4, #0x720]
004af334: vmov         r3, s0
004af338: vcvt.s32.f32 s0, s16
004af33c: str.w        r3, [r4, #0x728]
004af340: vmov         r3, s0
004af344: vcvt.s32.f32 s0, s17
004af348: str.w        r3, [r4, #0x72c]
004af34c: vmov         r3, s0
004af350: vmul.f32     s0, s19, s1
004af354: str.w        r3, [r4, #0x730]
004af358: vcvt.s32.f32 s0, s0
004af35c: vmov         r3, s0
004af360: str.w        r3, [r4, #0x734]
004af364: ldrb.w       r3, [sb, #0x23]
004af368: cbnz         r3, #0x4af382
004af36a: ldrb.w       r3, [sp, #0x70]
004af36e: cbnz         r3, #0x4af382
004af370: strd         r1, r2, [r7, #0xa8]
004af374: vmov.f32     s0, s2
004af378: add          sp, #0x2c
004af37a: vpop         {d8, d9, d10}
004af37e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004af382: ldr          r3, [sp, #0x28]
004af384: vmov.f32     s0, s2
004af388: strd         r1, r2, [r3, #0xa8]
004af38c: add          sp, #0x2c
004af38e: vpop         {d8, d9, d10}
004af392: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
