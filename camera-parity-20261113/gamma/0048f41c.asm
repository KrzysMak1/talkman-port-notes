0048f41c: push.w       {r4, r5, r6, r7, fp, lr}
0048f420: add.w        fp, sp, #0x10
0048f424: mov          r0, r1
0048f426: ldrd         r3, r4, [r0, #8]
0048f42a: mov          r5, r2
0048f42c: movs         r2, #1
0048f42e: lsl.w        r3, r2, r3
0048f432: subs         r3, r3, #1
0048f434: ldr.w        lr, [r1, #4]
0048f438: vmov         s0, r3
0048f43c: cmp          r4, #0
0048f43e: vcvt.f32.s32 s1, s0
0048f442: vldr         s0, [pc, #0x130]
0048f446: vdiv.f32     s5, s0, s1
0048f44a: beq          #0x48f4dc
0048f44c: ldrb.w       r3, [r5, #0x7c]
0048f450: cmp          r3, #0
0048f452: bne          #0x48f4dc
0048f454: vldr         s0, [pc, #0x118]
0048f458: and          r7, lr, #3
0048f45c: addw         r5, r5, #0x27e
0048f460: lsrs.w       lr, lr, #2
0048f464: vmul.f32     s0, s5, s0
0048f468: vcvt.u32.f32 s0, s0
0048f46c: vmov         r6, s0
0048f470: beq          #0x48f4c0
0048f472: ldrb         r3, [r4], #4
0048f476: mul          r2, r3, r6
0048f47a: add.w        r1, r2, #0x80
0048f47e: lsrs         r0, r1, #8
0048f480: strh         r0, [r5], #8
0048f484: ldrb         r3, [r4, #-0x3]
0048f488: mul          r2, r3, r6
0048f48c: add.w        r1, r2, #0x80
0048f490: lsrs         r0, r1, #8
0048f492: strh         r0, [r5, #-0x6]
0048f496: ldrb         r3, [r4, #-0x2]
0048f49a: mul          r2, r3, r6
0048f49e: add.w        r1, r2, #0x80
0048f4a2: lsrs         r0, r1, #8
0048f4a4: strh         r0, [r5, #-0x4]
0048f4a8: ldrb         r3, [r4, #-0x1]
0048f4ac: mul          r2, r3, r6
0048f4b0: add.w        r1, r2, #0x80
0048f4b4: lsrs         r0, r1, #8
0048f4b6: strh         r0, [r5, #-0x2]
0048f4ba: subs.w       lr, lr, #1
0048f4be: bne          #0x48f472
0048f4c0: cmp          r7, #0
0048f4c2: beq          #0x48f566
0048f4c4: ldrb         r3, [r4], #1
0048f4c8: mul          r3, r3, r6
0048f4cc: adds         r3, #0x80
0048f4ce: lsrs         r3, r3, #8
0048f4d0: strh         r3, [r5], #2
0048f4d4: subs         r7, r7, #1
0048f4d6: bne          #0x48f4c4
0048f4d8: pop.w        {r4, r5, r6, r7, fp, pc}
0048f4dc: ldrb.w       r3, [r5, #0x7c]
0048f4e0: cmp          r3, #0
0048f4e2: beq          #0x48f566
0048f4e4: ldr          r3, [r0, #0x10]
0048f4e6: cbz          r3, #0x48f566
0048f4e8: ldr          r3, [r0, #0x14]
0048f4ea: cbz          r3, #0x48f566
0048f4ec: ldr          r3, [r0, #0x18]
0048f4ee: cbz          r3, #0x48f566
0048f4f0: movs         r4, #0
0048f4f2: cmp.w        lr, #0
0048f4f6: beq          #0x48f566
0048f4f8: vldr         s6, [pc, #0x70]
0048f4fc: ldr          r3, [r0, #0x10]
0048f4fe: vmov.f32     s2, s6
0048f502: vmov.f32     s3, s6
0048f506: ldrb         r3, [r3, r4]
0048f508: vmov.f32     s4, s6
0048f50c: vmov         s0, r3
0048f510: vcvt.f32.s32 s1, s0
0048f514: vmla.f32     s2, s1, s5
0048f518: vcvt.u32.f32 s2, s2
0048f51c: vmov         r3, s2
0048f520: strh.w       r3, [r5, #0x7e]
0048f524: ldr          r2, [r0, #0x14]
0048f526: ldrb         r1, [r2, r4]
0048f528: vmov         s0, r1
0048f52c: vcvt.f32.s32 s1, s0
0048f530: vmla.f32     s3, s1, s5
0048f534: vcvt.u32.f32 s2, s3
0048f538: vmov         r3, s2
0048f53c: strh.w       r3, [r5, #0x27e]
0048f540: ldr          r2, [r0, #0x18]
0048f542: ldrb         r1, [r2, r4]
0048f544: adds         r4, r4, #1
0048f546: cmp          r4, lr
0048f548: vmov         s0, r1
0048f54c: vcvt.f32.s32 s1, s0
0048f550: vmla.f32     s4, s1, s5
0048f554: vcvt.u32.f32 s2, s4
0048f558: vmov         r3, s2
0048f55c: strh.w       r3, [r5, #0x47e]
0048f560: add.w        r5, r5, #2
0048f564: blo          #0x48f4fc
0048f566: pop.w        {r4, r5, r6, r7, fp, pc}
