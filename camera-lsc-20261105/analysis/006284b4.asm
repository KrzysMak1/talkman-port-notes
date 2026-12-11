006284b4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
006284b8: add.w        fp, sp, #0x1c
006284bc: bl           #0x4018dc
006284c0: sub          sp, #0x20
006284c2: movw         r6, #0x1d4c
006284c6: str          r6, [sp, #4]
006284c8: ldr          r6, [sp, #0x50]
006284ca: movw         r7, #0xb22
006284ce: movw         lr, #0x1004
006284d2: movw         r8, #0x1054
006284d6: movw         sb, #0x8fc
006284da: movw         sl, #0x1388
006284de: movw         r5, #0x1964
006284e2: mov          r4, sp
006284e4: str          r5, [sp]
006284e6: strd         r7, lr, [sp, #8]
006284ea: strd         r8, sb, [sp, #0x10]
006284ee: str.w        sl, [sp, #0x18]
006284f2: ldr.w        r5, [r4, r6, lsl #2]
006284f6: mov          r4, sp
006284f8: vmov         s0, r2
006284fc: vmov         s1, r5
00628500: ldr          r5, [sp, #0x4c]
00628502: vldr         s3, [pc, #0x7c]
00628506: vcvt.f32.u32 s0, s0
0062850a: ldr.w        r4, [r4, r5, lsl #2]
0062850e: vcvt.f32.u32 s1, s1
00628512: vdiv.f32     s4, s3, s0
00628516: vmov         s2, r4
0062851a: vdiv.f32     s1, s3, s1
0062851e: vcvt.f32.u32 s0, s2
00628522: ldr          r4, [sp, #0x48]
00628524: add.w        r2, r3, r5, lsl #2
00628528: vsub.f32     s5, s4, s1
0062852c: vdiv.f32     s1, s3, s0
00628530: add.w        r3, r3, r6, lsl #2
00628534: vldr         s0, [r2]
00628538: add.w        r2, r4, r5, lsl #2
0062853c: vmul.f32     s2, s0, s5
00628540: vsub.f32     s4, s1, s4
00628544: vldr         s0, [r3]
00628548: add.w        r3, r4, r6, lsl #2
0062854c: vmla.f32     s2, s0, s4
00628550: vadd.f32     s3, s5, s4
00628554: vdiv.f32     s0, s2, s3
00628558: vstr         s0, [r0]
0062855c: vldr         s0, [r2]
00628560: vldr         s1, [r3]
00628564: vmul.f32     s0, s0, s5
00628568: vmla.f32     s0, s1, s4
0062856c: vdiv.f32     s0, s0, s3
00628570: vstr         s0, [r1]
00628574: add          sp, #0x20
00628576: bl           #0x4018f4
0062857a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
