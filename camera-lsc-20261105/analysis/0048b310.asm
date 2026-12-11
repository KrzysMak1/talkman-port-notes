0048b310: push.w       {r4, r5, r6, r7, r8, fp, lr}
0048b314: add.w        fp, sp, #0x14
0048b318: sub          sp, #0x1c
0048b31a: ldrsh.w      r3, [r0, #0x6e]
0048b31e: ldrh.w       r5, [r0, #0x5a]
0048b322: ldrsh.w      r6, [r0, #0x70]
0048b326: strh.w       r3, [sp, #0xa]
0048b32a: subs         r2, r3, r5
0048b32c: ldrb         r3, [r0, #0x14]
0048b32e: ldr          r4, [pc, #0xe8] ; literal 0x51eb851f
0048b330: ldrh.w       r7, [r0, #0x62]
0048b334: mul          r1, r2, r3
0048b338: mov          r8, r0
0048b33a: smull        r3, r2, r1, r4
0048b33e: strh.w       r6, [sp, #0xc]
0048b342: asrs         r3, r2, #5
0048b344: add.w        r3, r3, r3, lsr #31
0048b348: add          r3, r5
0048b34a: strh.w       r3, [sp, #8]
0048b34e: ldrb         r3, [r0, #0x15]
0048b350: subs         r2, r7, r6
0048b352: mul          r2, r2, r3
0048b356: smull        r3, r1, r2, r4
0048b35a: asrs         r3, r1, #5
0048b35c: add.w        r3, r3, r3, lsr #31
0048b360: subs         r3, r7, r3
0048b362: strh.w       r3, [sp, #0xe]
0048b366: ldr          r3, [r0, #0x2c]
0048b368: ldrh.w       r2, [r0, #0x60]
0048b36c: str          r3, [sp, #0x10]
0048b36e: ldrh.w       r3, [r0, #0x5e]
0048b372: subs         r3, r2, r3
0048b374: add.w        r2, r0, #0x10
0048b378: vmov         s0, r3
0048b37c: ldrb         r3, [r0, #0x13]
0048b37e: vcvt.f32.u32 s2, s0
0048b382: vmov         s0, r3
0048b386: vcvt.f32.s32 s1, s0
0048b38a: vldr         s0, [pc, #0x88]
0048b38e: vdiv.f32     s0, s1, s0
0048b392: vmul.f32     s0, s2, s0
0048b396: vcvt.u32.f32 s0, s0
0048b39a: vmov         r1, s0
0048b39e: str          r1, [r0, #0x78]
0048b3a0: add          r0, sp, #8
0048b3a2: bl           #0x4b57a4
0048b3a6: str.w        r0, [r8, #4]
0048b3aa: cbnz         r0, #0x48b3b6
0048b3ac: mvn          r0, #0x102
0048b3b0: add          sp, #0x1c
0048b3b2: pop.w        {r4, r5, r6, r7, r8, fp, pc}
0048b3b6: bl           #0x4b6678
0048b3ba: str.w        r0, [r8, #0xc]
0048b3be: cmp          r0, #0
0048b3c0: beq          #0x48b3ac
0048b3c2: bl           #0x4b6140
0048b3c6: str.w        r0, [r8, #8]
0048b3ca: cmp          r0, #0
0048b3cc: beq          #0x48b3ac
0048b3ce: ldr.w        r3, [r8, #4]
0048b3d2: add          r5, sp, #8
0048b3d4: vldr         s0, [pc, #0x38]
0048b3d8: add.w        r4, r3, #0x30
0048b3dc: ldm.w        r4, {r0, r1, r2, r3}
0048b3e0: stm.w        r5, {r0, r1, r2, r3}
0048b3e4: ldr          r3, [r4, #0x10]
0048b3e6: add          r1, sp, #8
0048b3e8: add.w        r0, r8, #0x7c
0048b3ec: ldrsh.w      r2, [r8, #0x6c]
0048b3f0: str          r3, [r5, #0x10]
0048b3f2: ldrh.w       r3, [r8, #0x16]
0048b3f6: str.w        r3, [r8, #0x88]
0048b3fa: ldr.w        r3, [r8, #0x78]
0048b3fe: str          r3, [sp]
0048b400: ldrsh.w      r3, [r8, #0x72]
0048b404: bl           #0x48b18c
0048b408: movs         r0, #0
0048b40a: add          sp, #0x1c
0048b40c: pop.w        {r4, r5, r6, r7, r8, fp, pc}
