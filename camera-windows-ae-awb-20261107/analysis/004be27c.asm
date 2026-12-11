004be27c: push.w       {r4, r5, r6, r7, fp, lr}
004be280: add.w        fp, sp, #0x10
004be284: vldr         s5, [pc, #0x8c]
004be288: mov          r6, r0
004be28a: mov          r7, r2
004be28c: vmov.f32     s6, s1
004be290: vstr         s5, [r0]
004be294: vmov.f32     s4, s0
004be298: cmp          r1, #0
004be29a: ble          #0x4be304
004be29c: vcmpe.f32    s0, #0
004be2a0: vmrs         apsr_nzcv, fpscr
004be2a4: bgt          #0x4be2aa
004be2a6: vldr         s4, [pc, #0x68]
004be2aa: vmov         s0, r1
004be2ae: vldr         s2, [pc, #0x5c]
004be2b2: vldr         s3, [pc, #0x54]
004be2b6: vmul.f32     s1, s4, s4
004be2ba: vcvt.f32.s32 s0, s0
004be2be: movw         r4, #0x1768
004be2c2: adds         r5, r4, #4
004be2c4: vdiv.f32     s2, s0, s2
004be2c8: vmul.f32     s1, s1, s6
004be2cc: vmul.f32     s0, s2, s3
004be2d0: adds         r1, r5, #4
004be2d2: adds         r0, r1, #4
004be2d4: adds         r3, r0, #4
004be2d6: vdiv.f32     s0, s1, s0
004be2da: adds         r2, r3, #4
004be2dc: add          r4, r7
004be2de: add          r5, r7
004be2e0: add          r1, r7
004be2e2: add          r0, r7
004be2e4: add          r3, r7
004be2e6: add          r2, r7
004be2e8: vstr         s0, [r6]
004be2ec: vstr         s3, [r4]
004be2f0: vstr         s2, [r5]
004be2f4: vstr         s4, [r1]
004be2f8: vstr         s6, [r0]
004be2fc: vstr         s5, [r3]
004be300: vstr         s5, [r2]
004be304: pop.w        {r4, r5, r6, r7, fp, pc}
004be308: movs         r0, r0
004be30a: asrs         r0, r0
004be30c: movs         r4, #0
004be30e: ldr          r1, [pc, #0x1d0] ; 0x4907035a
004be310: ldm          r4!, {r0, r2, r3, r6, r7}
004be312: ands         r4, r1
004be314: movs         r0, r0
004be316: hint         #8
004be318: push.w       {r4, r5, fp, lr}
004be31c: add.w        fp, sp, #8
004be320: movw         r3, #0x2030
004be324: movt         r3, #0x5a
004be328: ldr          r2, [pc, #0x6c] ; 0x7370694e
004be32a: movs         r1, #0x10
004be32c: ldr          r3, [r3]
004be32e: mov.w        r0, #0x200
004be332: blx          r3
004be334: mov          r4, r0
004be336: cbz          r4, #0x4be392
004be338: movw         r3, #0xaa48
004be33c: movt         r3, #0x5e
004be340: ldr          r2, [pc, #0x54] ; 0x7370694e
004be342: movs         r1, #0x44
004be344: str          r3, [r4]
004be346: movs         r3, #0
004be348: strd         r3, r3, [r4, #4]
004be34c: str          r3, [r4, #0xc]
004be34e: movw         r3, #0x2030
004be352: movt         r3, #0x5a
004be356: mov.w        r0, #0x200
004be35a: movs         r5, #0
004be35c: ldr          r3, [r3]
004be35e: blx          r3
004be360: movs         r3, #8
004be362: cbz          r0, #0x4be368
004be364: str          r3, [r0]
004be366: adds         r5, r0, #4
004be368: str          r5, [r4, #0xc]
004be36a: mov          r0, r4
004be36c: cbz          r5, #0x4be374
004be36e: str          r3, [r4, #4]
004be370: pop.w        {r4, r5, fp, pc}
004be374: ldr          r3, [r4]
004be376: movs         r1, #0
004be378: ldr          r3, [r3, #0x18]
004be37a: blx          r3
004be37c: movw         r3, #0x2148
004be380: movt         r3, #0x5a
004be384: ldr          r1, [pc, #0x10] ; 0x7370694e
004be386: mov          r0, r4
004be388: ldr          r3, [r3]
004be38a: blx          r3
004be38c: movs         r0, #0
004be38e: pop.w        {r4, r5, fp, pc}
004be392: movs         r0, #0
004be394: pop.w        {r4, r5, fp, pc}
004be398: ldr          r6, [r1, #0x14]
004be39a: strb         r0, [r6, #0xd]
004be39c: push.w       {fp, lr}
004be3a0: mov          fp, sp
004be3a2: ldr          r3, [r0, #8]
004be3a4: cmp          r1, r3
004be3a6: blo          #0x4be3aa
004be3a8: udf          #0xfc
004be3aa: ldr          r3, [r0, #0xc]
004be3ac: add.w        r0, r3, r1, lsl #3
004be3b0: pop.w        {fp, pc}
004be3b4: push.w       {r3, r4, r5, r6, fp, lr}
004be3b8: add.w        fp, sp, #0x10
004be3bc: mov          r4, r0
004be3be: ldr          r3, [r4, #4]
004be3c0: mov          r5, r1
004be3c2: cmp          r5, r3
004be3c4: bls          #0x4be428
004be3c6: cbz          r5, #0x4be42e
004be3c8: lsls         r3, r5, #3
004be3ca: adds         r1, r3, #4
004be3cc: mov.w        r6, #0
004be3d0: beq          #0x4be3ea
004be3d2: movw         r3, #0x2030
004be3d6: movt         r3, #0x5a
004be3da: ldr          r2, [pc, #0x5c] ; 0x7370694e
004be3dc: mov.w        r0, #0x200
004be3e0: ldr          r3, [r3]
004be3e2: blx          r3
004be3e4: cbz          r0, #0x4be3ea
004be3e6: str          r5, [r0]
004be3e8: adds         r6, r0, #4
004be3ea: cbz          r6, #0x4be42e
004be3ec: ldr          r3, [r4, #8]
004be3ee: movs         r0, #0
004be3f0: str          r5, [r4, #4]
004be3f2: cbz          r3, #0x4be40e
004be3f4: ldr          r3, [r4, #0xc]
004be3f6: add.w        r2, r6, r0, lsl #3
004be3fa: add.w        r3, r3, r0, lsl #3
004be3fe: adds         r0, r0, #1
004be400: vldr         d0, [r3]
004be404: vstr         d0, [r2]
004be408: ldr          r3, [r4, #8]
004be40a: cmp          r0, r3
004be40c: blo          #0x4be3f4
004be40e: ldr          r3, [r4, #0xc]
004be410: cbz          r3, #0x4be426
004be412: subs         r0, r3, #4
004be414: movw         r3, #0x2148
004be418: movt         r3, #0x5a
004be41c: ldr          r1, [pc, #0x18] ; 0x7370694e
004be41e: ldr          r3, [r3]
004be420: blx          r3
004be422: movs         r3, #0
004be424: str          r3, [r4, #0xc]
004be426: str          r6, [r4, #0xc]
004be428: movs         r0, #0
004be42a: pop.w        {r3, r4, r5, r6, fp, pc}
004be42e: mvn          r0, #0x102
004be432: pop.w        {r3, r4, r5, r6, fp, pc}
004be436: trap         
004be438: ldr          r6, [r1, #0x14]
004be43a: strb         r0, [r6, #0xd]
004be43c: push.w       {r3, r4, fp, lr}
004be440: add.w        fp, sp, #8
004be444: vpush        {d8}
004be448: mov          r4, r0
004be44a: ldrd         r2, r3, [r4, #4]
004be44e: vmov.f64     d8, d0
004be452: cmp          r3, r2
004be454: bne          #0x4be46c
004be456: ldr          r3, [r4]
004be458: lsls         r1, r2, #1
004be45a: ldr          r3, [r3, #0x30]
004be45c: blx          r3
004be45e: cbz          r0, #0x4be46c
004be460: mvn          r0, #0x102
004be464: vpop         {d8}
004be468: pop.w        {r3, r4, fp, pc}
004be46c: ldrd         r2, r3, [r4, #8]
004be470: add.w        r3, r3, r2, lsl #3
004be474: vstr         d8, [r3]
004be478: ldr          r3, [r4, #8]
004be47a: adds         r3, r3, #1
004be47c: str          r3, [r4, #8]
004be47e: movs         r0, #0
004be480: vpop         {d8}
004be484: pop.w        {r3, r4, fp, pc}
004be488: push.w       {r4, r5, r6, r7, fp, lr}
004be48c: add.w        fp, sp, #0x10
004be490: mov          r5, r1
004be492: mov          r4, r0
004be494: cbnz         r5, #0x4be498
004be496: udf          #0xfc
004be498: ldr          r3, [r4, #4]
004be49a: cmp          r5, r3
004be49c: bne          #0x4be4ac
004be49e: ldr          r3, [r4]
004be4a0: mov          r0, r4
004be4a2: ldr          r3, [r3, #0x40]
004be4a4: blx          r3
004be4a6: movs         r0, #0
004be4a8: pop.w        {r4, r5, r6, r7, fp, pc}
