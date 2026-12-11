000022b4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
000022b8: sub          sp, #4
000022ba: cmp          r3, #0
000022bc: ble          #0x2302
000022be: movs         r7, #8
000022c0: add.w        sb, r7, r2, lsl #2
000022c4: add.w        r7, r1, r2, lsl #2
000022c8: add.w        r8, r3, #1
000022cc: add.w        fp, r7, #0xc
000022d0: add.w        lr, r2, #2
000022d4: lsl.w        sl, r2, #2
000022d8: movs         r4, #1
000022da: adds         r7, r2, #1
000022dc: str          r7, [sp]
000022de: mov          r5, r0
000022e0: mov          r6, fp
000022e2: mov          r7, r2
000022e4: cmp          r2, #1
000022e6: blt          #0x22f4
000022e8: ldr          ip, [r5], #4
000022ec: subs         r7, #1
000022ee: str          ip, [r6], #4
000022f2: bne          #0x22e8
000022f4: adds         r4, #1
000022f6: add          r0, sl
000022f8: add          fp, sb
000022fa: cmp          r4, r8
000022fc: bne          #0x22de
000022fe: ldr          r6, [sp]
00002300: b            #0x230c
00002302: adds         r6, r2, #1
00002304: add.w        lr, r2, #2
00002308: add.w        r8, r3, #1
0000230c: add.w        r0, r1, r2, lsl #2
00002310: mul          sb, lr, r3
00002314: vldr         s0, [r0, #0xc]
00002318: add.w        r0, r1, lr, lsl #3
0000231c: mul          sl, r8, lr
00002320: vadd.f32     s0, s0, s0
00002324: vldr         s2, [r0, #8]
00002328: subs         r0, r3, #1
0000232a: add.w        r7, r1, sb, lsl #2
0000232e: mla          r3, lr, r3, r2
00002332: mul          ip, r0, lr
00002336: add.w        r4, r1, sl, lsl #2
0000233a: vsub.f32     s0, s0, s2
0000233e: add.w        r3, r1, r3, lsl #2
00002342: vstr         s0, [r1]
00002346: vldr         s0, [r7, #4]
0000234a: add.w        r7, r1, ip, lsl #2
0000234e: vadd.f32     s0, s0, s0
00002352: vldr         s2, [r7, #8]
00002356: sub.w        r7, r2, #1
0000235a: mla          r0, r0, lr, r7
0000235e: vsub.f32     s0, s0, s2
00002362: add.w        r0, r1, r0, lsl #2
00002366: vstr         s0, [r4]
0000236a: vldr         s0, [r3]
0000236e: vldr         s2, [r0]
00002372: mla          r0, r8, lr, r6
00002376: vadd.f32     s0, s0, s0
0000237a: add.w        r0, r1, r0, lsl #2
0000237e: vsub.f32     s0, s0, s2
00002382: vstr         s0, [r0]
00002386: add.w        r0, lr, r2
0000238a: add.w        r0, r1, r0, lsl #2
0000238e: vldr         s0, [r0]
00002392: add.w        r0, r7, lr, lsl #1
00002396: vadd.f32     s0, s0, s0
0000239a: add.w        r0, r1, r0, lsl #2
0000239e: vldr         s2, [r0]
000023a2: add.w        r0, r1, r6, lsl #2
000023a6: vsub.f32     s0, s0, s2
000023aa: vstr         s0, [r0]
000023ae: blt          #0x23f0
000023b0: lsl.w        r3, lr, #2
000023b4: add.w        r4, r3, r2, lsl #2
000023b8: sub.w        r7, r8, #1
000023bc: mov          r5, r1
000023be: adds         r0, r5, r3
000023c0: add          r5, r4
000023c2: subs         r7, #1
000023c4: vldr         s0, [r0, #4]
000023c8: vldr         s2, [r0, #8]
000023cc: vadd.f32     s0, s0, s0
000023d0: vsub.f32     s0, s0, s2
000023d4: vstr         s0, [r0]
000023d8: vldr         s2, [r5]
000023dc: vldr         s0, [r5, #-4]
000023e0: vadd.f32     s2, s2, s2
000023e4: vsub.f32     s0, s2, s0
000023e8: vstr         s0, [r5, #4]
000023ec: mov          r5, r0
000023ee: bne          #0x23be
000023f0: cmp          r2, #1
000023f2: blt          #0x244e
000023f4: adds         r1, #4
000023f6: subs         r6, #1
000023f8: lsl.w        r2, sl, #2
000023fc: lsl.w        r0, sb, #2
00002400: lsl.w        r3, ip, #2
00002404: lsl.w        r4, lr, #3
00002408: lsl.w        r7, lr, #2
0000240c: adds         r5, r1, r7
0000240e: subs         r6, #1
00002410: vldr         s0, [r5]
00002414: add.w        r5, r1, r4
00002418: vadd.f32     s0, s0, s0
0000241c: vldr         s2, [r5]
00002420: add.w        r5, r1, r0
00002424: vsub.f32     s0, s0, s2
00002428: vstr         s0, [r1]
0000242c: vldr         s0, [r5]
00002430: add.w        r5, r1, r3
00002434: vadd.f32     s0, s0, s0
00002438: vldr         s2, [r5]
0000243c: add.w        r5, r1, r2
00002440: add.w        r1, r1, #4
00002444: vsub.f32     s0, s0, s2
00002448: vstr         s0, [r5]
0000244c: bne          #0x240c
0000244e: add          sp, #4
00002450: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
