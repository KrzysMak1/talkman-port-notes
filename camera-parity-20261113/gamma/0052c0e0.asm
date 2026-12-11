0052c0e0: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0052c0e4: add.w        fp, sp, #0x20
0052c0e8: vpush        {d8}
0052c0ec: mov          r4, r1
0052c0ee: mov          r5, r0
0052c0f0: mov          r0, r4
0052c0f2: mov.w        r2, #0x600
0052c0f6: movs         r1, #0
0052c0f8: vmov.f32     s16, s0
0052c0fc: bl           #0x401040
0052c100: vldr         d2, [pc, #0xc8]
0052c104: movw         lr, #0x2b98
0052c108: subs         r4, r4, r5
0052c10a: mov.w        r0, #0x100
0052c10e: movw         r6, #0x2998
0052c112: movw         r7, #0x3598
0052c116: movw         r8, #0x3798
0052c11a: movw         sb, #0x2d98
0052c11e: movw         sl, #0x3998
0052c122: ldrh         r2, [r5, r6]
0052c124: ldrh         r3, [r5, r7]
0052c126: adds         r1, r4, r5
0052c128: subs         r0, r0, #1
0052c12a: sub.w        r3, r3, r2
0052c12e: vmov         s0, r2
0052c132: vmov         s1, r3
0052c136: vcvt.f32.s32 s2, s0
0052c13a: vcvt.f32.s32 s0, s1
0052c13e: vmla.f32     s2, s0, s16
0052c142: vcvt.f64.f32 d0, s2
0052c146: vadd.f64     d0, d0, d2
0052c14a: vcvt.u32.f64 s0, d0
0052c14e: vmov         r3, s0
0052c152: strh         r3, [r4, r5]
0052c154: ldrh.w       r2, [r5, lr]
0052c158: ldrh.w       r3, [r5, r8]
0052c15c: sub.w        r3, r3, r2
0052c160: vmov         s0, r2
0052c164: vmov         s1, r3
0052c168: vcvt.f32.s32 s2, s0
0052c16c: vcvt.f32.s32 s0, s1
0052c170: vmla.f32     s2, s0, s16
0052c174: vcvt.f64.f32 d0, s2
0052c178: vadd.f64     d0, d0, d2
0052c17c: vcvt.u32.f64 s0, d0
0052c180: vmov         r3, s0
0052c184: strh.w       r3, [r1, #0x200]
0052c188: ldrh.w       r2, [r5, sb]
0052c18c: ldrh.w       r3, [r5, sl]
0052c190: add.w        r5, r5, #2
0052c194: sub.w        r3, r3, r2
0052c198: vmov         s0, r2
0052c19c: vmov         s1, r3
0052c1a0: vcvt.f32.s32 s2, s0
0052c1a4: vcvt.f32.s32 s0, s1
0052c1a8: vmla.f32     s2, s0, s16
0052c1ac: vcvt.f64.f32 d0, s2
0052c1b0: vadd.f64     d0, d0, d2
0052c1b4: vcvt.u32.f64 s0, d0
0052c1b8: vmov         r3, s0
0052c1bc: strh.w       r3, [r1, #0x400]
0052c1c0: bne          #0x52c122
0052c1c2: movs         r0, #0
0052c1c4: vpop         {d8}
0052c1c8: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
