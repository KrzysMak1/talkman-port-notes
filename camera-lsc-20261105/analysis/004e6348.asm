004e6348: push.w       {r4, r5, r6, r7, fp, lr}
004e634c: add.w        fp, sp, #0x10
004e6350: vpush        {d8}
004e6354: ldrb         r3, [r1]
004e6356: mov          r4, r0
004e6358: cbz          r3, #0x4e63c0
004e635a: ldr          r0, [r4, #0x1c]
004e635c: ldr          r3, [r0, #0xc]
004e635e: cbnz         r3, #0x4e6362
004e6360: ldr          r3, [r0, #4]
004e6362: subs         r3, r3, #1
004e6364: str          r3, [r0, #0xc]
004e6366: ldrd         r2, r3, [r0, #4]
004e636a: adds         r3, r3, #1
004e636c: str          r3, [r0, #8]
004e636e: cmp          r3, r2
004e6370: bls          #0x4e6374
004e6372: str          r2, [r0, #8]
004e6374: ldrd         r2, r3, [r0, #0xc]
004e6378: add.w        r2, r3, r2, lsl #2
004e637c: ldr          r3, [r1, #0xc]
004e637e: str          r3, [r2]
004e6380: ldr          r7, [r4, #0x1c]
004e6382: ldr          r3, [r7]
004e6384: mov          r0, r7
004e6386: ldr          r3, [r3]
004e6388: blx          r3
004e638a: mov          r6, r0
004e638c: cbnz         r6, #0x4e6390
004e638e: udf          #0xfc
004e6390: vldr         s16, [pc, #0xb8]
004e6394: movs         r5, #0
004e6396: cbz          r6, #0x4e63b0
004e6398: ldr          r3, [r7]
004e639a: mov          r1, r5
004e639c: mov          r0, r7
004e639e: ldr          r3, [r3, #8]
004e63a0: blx          r3
004e63a2: adds         r5, r5, #1
004e63a4: vldr         s0, [r0]
004e63a8: cmp          r5, r6
004e63aa: vadd.f32     s16, s16, s0
004e63ae: blo          #0x4e6398
004e63b0: vmov         s0, r6
004e63b4: vcvt.f32.u32 s0, s0
004e63b8: vdiv.f32     s0, s16, s0
004e63bc: vstr         s0, [r4, #0x14]
004e63c0: vldr         s0, [r4, #0x14]
004e63c4: vldr         s1, [pc, #0x80]
004e63c8: vcmpe.f32    s0, s1
004e63cc: vmrs         apsr_nzcv, fpscr
004e63d0: blt          #0x4e63e2
004e63d2: vldr         s1, [pc, #0x70]
004e63d6: vcmpe.f32    s0, s1
004e63da: vmrs         apsr_nzcv, fpscr
004e63de: bls          #0x4e63e6
004e63e0: b            #0x4e63ea
004e63e2: vmov.f32     s0, s1
004e63e6: vmov.f32     s1, s0
004e63ea: ldr          r3, [r4, #8]
004e63ec: vmov         s0, r3
004e63f0: vcvt.f32.u32 s0, s0
004e63f4: vmul.f32     s0, s0, s1
004e63f8: vcvt.s32.f32 s0, s0
004e63fc: vmov         r3, s0
004e6400: rsbs         r2, r3, #0
004e6402: ldr          r3, [r4, #0xc]
004e6404: str          r2, [r4, #0x18]
004e6406: subs         r1, r3, r2
004e6408: ldr          r3, [r4, #0x10]
004e640a: subs         r2, r3, r1
004e640c: eor.w        r3, r2, r2, asr #31
004e6410: sub.w        r3, r3, r2, asr #31
004e6414: cmp          r3, #2
004e6416: blt          #0x4e641a
004e6418: str          r1, [r4, #0x10]
004e641a: ldr          r3, [r4, #0x10]
004e641c: ldr          r1, [r4, #4]
004e641e: cmp          r3, #0
004e6420: mov          r2, r3
004e6422: it           lt
004e6424: movlt        r2, #0
004e6426: cmp          r2, r1
004e6428: bgt          #0x4e643a
004e642a: cmp          r3, #0
004e642c: it           lt
004e642e: movlt        r3, #0
004e6430: str          r3, [r4, #0x10]
004e6432: vpop         {d8}
004e6436: pop.w        {r4, r5, r6, r7, fp, pc}
004e643a: str          r1, [r4, #0x10]
004e643c: vpop         {d8}
004e6440: pop.w        {r4, r5, r6, r7, fp, pc}
