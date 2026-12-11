004e62a0: ldr      r3, [r3]
004e62a2: mov      r6, r0
004e62a4: movs     r1, #0x20
004e62a6: mov.w    r0, #0x200
004e62aa: blx      r3
004e62ac: mov      r4, r0
004e62ae: cmp      r4, #0
004e62b0: beq      #0x4e6336
004e62b2: movw     r3, #0xb118
004e62b6: movt     r3, #0x5e ; =005eb118 '5bN'
004e62ba: vldr     s16, [pc, #0x88]
004e62be: strd     r3, r6, [r4]
004e62c2: movs     r3, #0
004e62c4: strd     r3, r3, [r4, #0xc]
004e62c8: vstr     s16, [r0, #0x14]
004e62cc: movs     r0, #4
004e62ce: strd     r3, r3, [r4, #0x18]
004e62d2: str      r5, [r4, #8]
004e62d4: bl       #0x48afe0
004e62d8: str      r0, [r4, #0x1c]
004e62da: cbz      r0, #0x4e6312
004e62dc: ldr      r1, [r0, #4]
004e62de: cbz      r1, #0x4e6308
004e62e0: ldr      r3, [r0, #0xc]
004e62e2: cbnz     r3, #0x4e62e6
004e62e4: ldr      r3, [r0, #4]
004e62e6: subs     r3, r3, #1
004e62e8: str      r3, [r0, #0xc]
004e62ea: ldrd     r2, r3, [r0, #4]
004e62ee: adds     r3, r3, #1
004e62f0: str      r3, [r0, #8]
004e62f2: cmp      r3, r2
004e62f4: bls      #0x4e62f8
004e62f6: str      r2, [r0, #8]
004e62f8: ldrd     r2, r3, [r0, #0xc]
004e62fc: subs     r1, r1, #1
004e62fe: add.w    r3, r3, r2, lsl #2
004e6302: vstr     s16, [r3]
004e6306: bne      #0x4e62e0
004e6308: mov      r0, r4
004e630a: vpop     {d8}
004e630e: pop.w    {r3, r4, r5, r6, fp, pc}
004e6312: ldr      r3, [r4]
004e6314: movs     r1, #0
004e6316: mov      r0, r4
004e6318: ldr      r3, [r3]
004e631a: blx      r3
004e631c: movw     r3, #0x2148
004e6320: movt     r3, #0x5a ; =005a2148 .rdata:005a2148
004e6324: ldr      r1, [pc, #0x18] ; =7370694e 
004e6326: mov      r0, r4
004e6328: ldr      r3, [r3]
004e632a: blx      r3
004e632c: movs     r0, #0
004e632e: vpop     {d8}
004e6332: pop.w    {r3, r4, r5, r6, fp, pc}
004e6336: movs     r0, #0
004e6338: vpop     {d8}
004e633c: pop.w    {r3, r4, r5, r6, fp, pc}
004e6340: ldr      r6, [r1, #0x14]
004e6342: strb     r0, [r6, #0xd]
004e6344: movs     r0, r0
004e6346: movs     r0, r0
004e6348: push.w   {r4, r5, r6, r7, fp, lr}
004e634c: add.w    fp, sp, #0x10
004e6350: vpush    {d8}
004e6354: ldrb     r3, [r1]
004e6356: mov      r4, r0
004e6358: cbz      r3, #0x4e63c0
004e635a: ldr      r0, [r4, #0x1c]
004e635c: ldr      r3, [r0, #0xc]
004e635e: cbnz     r3, #0x4e6362
004e6360: ldr      r3, [r0, #4]
004e6362: subs     r3, r3, #1
004e6364: str      r3, [r0, #0xc]
004e6366: ldrd     r2, r3, [r0, #4]
004e636a: adds     r3, r3, #1
004e636c: str      r3, [r0, #8]
004e636e: cmp      r3, r2
004e6370: bls      #0x4e6374
004e6372: str      r2, [r0, #8]
004e6374: ldrd     r2, r3, [r0, #0xc]
004e6378: add.w    r2, r3, r2, lsl #2
004e637c: ldr      r3, [r1, #0xc]
004e637e: str      r3, [r2]
004e6380: ldr      r7, [r4, #0x1c]
004e6382: ldr      r3, [r7]
004e6384: mov      r0, r7
004e6386: ldr      r3, [r3]
004e6388: blx      r3
004e638a: mov      r6, r0
004e638c: cbnz     r6, #0x4e6390
004e638e: udf      #0xfc
004e6390: vldr     s16, [pc, #0xb8]
004e6394: movs     r5, #0
004e6396: cbz      r6, #0x4e63b0
004e6398: ldr      r3, [r7]
004e639a: mov      r1, r5
004e639c: mov      r0, r7
004e639e: ldr      r3, [r3, #8]
004e63a0: blx      r3
004e63a2: adds     r5, r5, #1
004e63a4: vldr     s0, [r0]
004e63a8: cmp      r5, r6
004e63aa: vadd.f32 s16, s16, s0
004e63ae: blo      #0x4e6398
004e63b0: vmov     s0, r6
004e63b4: vcvt.f32.u32 s0, s0
004e63b8: vdiv.f32 s0, s16, s0
004e63bc: vstr     s0, [r4, #0x14]
004e63c0: vldr     s0, [r4, #0x14]
004e63c4: vldr     s1, [pc, #0x80]
004e63c8: vcmpe.f32 s0, s1
004e63cc: vmrs     apsr_nzcv, fpscr
004e63d0: blt      #0x4e63e2
004e63d2: vldr     s1, [pc, #0x70]
004e63d6: vcmpe.f32 s0, s1
004e63da: vmrs     apsr_nzcv, fpscr
004e63de: bls      #0x4e63e6
004e63e0: b        #0x4e63ea
004e63e2: vmov.f32 s0, s1
004e63e6: vmov.f32 s1, s0
004e63ea: ldr      r3, [r4, #8]
004e63ec: vmov     s0, r3
004e63f0: vcvt.f32.u32 s0, s0
004e63f4: vmul.f32 s0, s0, s1
004e63f8: vcvt.s32.f32 s0, s0
004e63fc: vmov     r3, s0
004e6400: rsbs     r2, r3, #0
004e6402: ldr      r3, [r4, #0xc]
004e6404: str      r2, [r4, #0x18]
004e6406: subs     r1, r3, r2
004e6408: ldr      r3, [r4, #0x10]
004e640a: subs     r2, r3, r1
004e640c: eor.w    r3, r2, r2, asr #31
004e6410: sub.w    r3, r3, r2, asr #31
004e6414: cmp      r3, #2
004e6416: blt      #0x4e641a
004e6418: str      r1, [r4, #0x10]
004e641a: ldr      r3, [r4, #0x10]
004e641c: ldr      r1, [r4, #4]
004e641e: cmp      r3, #0
004e6420: mov      r2, r3
004e6422: it       lt
004e6424: movlt    r2, #0
004e6426: cmp      r2, r1
004e6428: bgt      #0x4e643a
004e642a: cmp      r3, #0
004e642c: it       lt
004e642e: movlt    r3, #0
004e6430: str      r3, [r4, #0x10]
004e6432: vpop     {d8}
004e6436: pop.w    {r4, r5, r6, r7, fp, pc}
004e643a: str      r1, [r4, #0x10]
004e643c: vpop     {d8}
004e6440: pop.w    {r4, r5, r6, r7, fp, pc}
004e6444: movs     r0, r0
004e6446: subs     r7, #0x80
004e6448: movs     r0, r0
004e644a: hint     #8
004e644c: movs     r0, r0
004e644e: movs     r0, r0
004e6450: push.w   {r3, r4, fp, lr}
004e6454: add.w    fp, sp, #8
004e6458: vldr     s1, [pc, #0x80]
004e645c: vldr     s0, [r0, #0x14]
004e6460: mov      r4, r2
004e6462: vcmpe.f32 s0, s1
004e6466: vmrs     apsr_nzcv, fpscr
004e646a: blt      #0x4e647c
004e646c: vldr     s1, [pc, #0x68]
004e6470: vcmpe.f32 s0, s1
004e6474: vmrs     apsr_nzcv, fpscr
004e6478: bls      #0x4e6480
004e647a: b        #0x4e6484
004e647c: vmov.f32 s0, s1
004e6480: vmov.f32 s1, s0
004e6484: ldr      r3, [r0, #8]
004e6486: vmov     s0, r3
004e648a: vcvt.f32.u32 s0, s0
004e648e: vmul.f32 s0, s0, s1
004e6492: vcvt.s32.f32 s0, s0
004e6496: vmov     r3, s0
004e649a: rsb.w    r2, r3, #0
004e649e: cbnz     r4, #0x4e64a6
004e64a0: adds     r3, r2, r1
004e64a2: str      r3, [r0, #0xc]
004e64a4: b        #0x4e64b0
004e64a6: cmp      r4, #1
004e64a8: bne      #0x4e64ae
004e64aa: str      r1, [r0, #0xc]
004e64ac: b        #0x4e64b0
004e64ae: udf      #0xfc
004e64b0: ldr      r3, [r0, #0xc]
004e64b2: ldr      r1, [r0, #4]
004e64b4: subs     r3, r3, r2
004e64b6: cmp      r3, #0
004e64b8: mov      r2, r3
004e64ba: it       lt
004e64bc: movlt    r2, #0
004e64be: cmp      r2, r1
004e64c0: str      r3, [r0, #0x10]
004e64c2: bgt      #0x4e64d0
004e64c4: cmp      r3, #0
004e64c6: it       lt
004e64c8: movlt    r3, #0
004e64ca: str      r3, [r0, #0x10]
004e64cc: pop.w    {r3, r4, fp, pc}
004e64d0: str      r1, [r0, #0x10]
004e64d2: pop.w    {r3, r4, fp, pc}
004e64d6: trap     
004e64d8: movs     r0, r0
004e64da: subs     r7, #0x80
004e64dc: movs     r0, r0
004e64de: hint     #8
004e64e0: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
