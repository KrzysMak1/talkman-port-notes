0052c1d4: push.w       {r4, r5, r6, r7, r8, fp, lr}
0052c1d8: add.w        fp, sp, #0x14
0052c1dc: vpush        {d8, d9, d10}
0052c1e0: bl           #0x4018dc
0052c1e4: sub          sp, #0x18
0052c1e6: ldr.w        r3, [r0, #0xd90]
0052c1ea: mov          r4, r1
0052c1ec: mov          r1, sp
0052c1ee: mov          r0, r3
0052c1f0: ldr          r3, [r3]
0052c1f2: ldr.w        r3, [r3, #0x420]
0052c1f6: blx          r3
0052c1f8: ldr          r3, [sp, #0x10]
0052c1fa: vldr         d2, [pc, #0x104]
0052c1fe: vmov         s0, r3
0052c202: vcvt.f64.s32 d1, s0
0052c206: vldr         d0, [pc, #0xf0]
0052c20a: vdiv.f64     d8, d1, d0
0052c20e: vcmpe.f64    d8, d2
0052c212: vmrs         apsr_nzcv, fpscr
0052c216: ble          #0x52c228
0052c218: vldr         d0, [pc, #0xd4]
0052c21c: vsub.f64     d1, d8, d2
0052c220: vdiv.f64     d0, d1, d0
0052c224: vadd.f64     d8, d0, d2
0052c228: vsub.f64     d0, d8, d2
0052c22c: vldr         d1, [pc, #0xb8]
0052c230: vabs.f64     d0, d0
0052c234: vcmpe.f64    d0, d1
0052c238: vmrs         apsr_nzcv, fpscr
0052c23c: ble          #0x52c2c8
0052c23e: vldr         d0, [pc, #0xa0]
0052c242: vsub.f64     d1, d2, d8
0052c246: bl           #0x55d410
0052c24a: vldr         d10, [pc, #0x8c]
0052c24e: vmov.f64     d9, d0
0052c252: mov          r5, r4
0052c254: mov.w        r6, #0x100
0052c258: movw         r7, #0x7ff
0052c25c: movw         r8, #0xfff
0052c260: ldr          r3, [r5]
0052c262: vmov.f64     d1, d8
0052c266: bfc          r3, #0xc, #0x14
0052c26a: cmp          r3, r7
0052c26c: bhi          #0x52c288
0052c26e: vmov         s4, r3
0052c272: vcvt.f64.u32 d0, s4
0052c276: bl           #0x55d410
0052c27a: vmul.f64     d2, d0, d9
0052c27e: vcvt.s32.f64 s4, d2
0052c282: vmov         r3, s4
0052c286: b            #0x52c2a8
0052c288: sub.w        r3, r8, r3
0052c28c: vmov         s0, r3
0052c290: vcvt.f64.s32 d0, s0
0052c294: bl           #0x55d410
0052c298: vmul.f64     d0, d0, d9
0052c29c: vsub.f64     d0, d10, d0
0052c2a0: vcvt.s32.f64 s0, d0
0052c2a4: vmov         r3, s0
0052c2a8: sxth         r3, r3
0052c2aa: str          r3, [r5]
0052c2ac: adds         r5, r5, #4
0052c2ae: subs         r6, r6, #1
0052c2b0: bne          #0x52c260
0052c2b2: movs         r1, #0xff
0052c2b4: ldrd         r3, r2, [r4]
0052c2b8: subs         r1, r1, #1
0052c2ba: rsb          r3, r3, r3, lsl #12
0052c2be: rsb          r3, r3, r2, lsl #12
0052c2c2: str          r3, [r4], #4
0052c2c6: bne          #0x52c2b4
0052c2c8: add          sp, #0x18
0052c2ca: bl           #0x4018f4
0052c2ce: vpop         {d8, d9, d10}
0052c2d2: pop.w        {r4, r5, r6, r7, r8, fp, pc}
