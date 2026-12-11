00508774: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00508778: add.w        fp, sp, #0x1c
0050877c: vpush        {d8}
00508780: sub          sp, #0x1c
00508782: movw         r4, #0x25b8
00508786: mov          r6, r1
00508788: ldr          r1, [r0, r4]
0050878a: add          r0, sp, #8
0050878c: mov          sl, r3
0050878e: str          r3, [sp]
00508790: mov          r5, r2
00508792: vmov.f32     s16, s0
00508796: bl           #0x43c27c
0050879a: mov          r3, r0
0050879c: cmp          r3, #0
0050879e: bne.w        #0x508af2
005087a2: ldr          r3, [sp, #8]
005087a4: add          r1, sp, #0xc
005087a6: mov          r0, r3
005087a8: ldr          r3, [r3]
005087aa: ldr          r3, [r3, #8]
005087ac: blx          r3
005087ae: mov          r3, r0
005087b0: str          r3, [sp, #0x14]
005087b2: cmp          r3, #0
005087b4: bne.w        #0x508af2
005087b8: ldr          r4, [sp, #0xc]
005087ba: cmp          r4, #0
005087bc: beq.w        #0x508af2
005087c0: movw         r2, #0x838
005087c4: movs         r1, #0
005087c6: mov          r0, sl
005087c8: bl           #0x401040
005087cc: mov.w        r3, #0x9b0
005087d0: mla          r8, r5, r3, r4
005087d4: vldr         s0, [pc, #0x330]
005087d8: movw         r2, #0x1404
005087dc: mla          lr, r6, r3, r4
005087e0: ldr.w        r3, [r8, r2]
005087e4: vsub.f32     s4, s0, s16
005087e8: str.w        lr, [sp, #4]
005087ec: str.w        r8, [sp, #0x10]
005087f0: vmov         s0, r3
005087f4: ldr.w        r3, [lr, r2]
005087f8: vcvt.f32.s32 s1, s0
005087fc: vmov         s0, r3
00508800: vcvt.f32.s32 s0, s0
00508804: vmul.f32     s0, s0, s4
00508808: vmla.f32     s0, s1, s16
0050880c: vcvt.f64.f32 d1, s0
00508810: vldr         d0, [pc, #0x2ec]
00508814: vadd.f64     d0, d0, d1
00508818: vcvt.s32.f64 s0, d0
0050881c: vmov         r3, s0
00508820: sxth         r3, r3
00508822: str.w        r3, [sl]
00508826: movw         r3, #0x1564
0050882a: add.w        r2, lr, r3
0050882e: add          r3, r8
00508830: subs         r0, r3, r2
00508832: movs         r1, #0x40
00508834: sub.w        r4, sl, r2
00508838: adds         r3, r0, r2
0050883a: vldr         s1, [r2]
0050883e: vldr         s0, [r3]
00508842: adds         r3, r4, r2
00508844: adds         r2, r2, #4
00508846: subs         r1, r1, #1
00508848: vsub.f32     s0, s0, s1
0050884c: vmla.f32     s1, s0, s16
00508850: vstr         s1, [r3, #4]
00508854: bne          #0x508838
00508856: movw         r3, #0x1664
0050885a: add.w        r2, lr, r3
0050885e: add          r3, r8
00508860: subs         r0, r3, r2
00508862: movs         r1, #0x40
00508864: sub.w        r4, sl, r2
00508868: adds         r3, r2, r0
0050886a: vldr         s1, [r2]
0050886e: vldr         s0, [r3]
00508872: adds         r3, r2, r4
00508874: adds         r2, r2, #4
00508876: subs         r1, r1, #1
00508878: vsub.f32     s0, s0, s1
0050887c: vmla.f32     s1, s0, s16
00508880: vstr         s1, [r3, #0x104]
00508884: bne          #0x508868
00508886: mov          r1, sl
00508888: mov          r0, lr
0050888a: mov          r4, r8
0050888c: movs         r5, #0x40
0050888e: movw         r6, #0x1764
00508892: ldr          r2, [r0, r6]
00508894: ldr          r3, [r4, r6]
00508896: adds         r4, r4, #4
00508898: adds         r0, r0, #4
0050889a: subs         r3, r3, r2
0050889c: vmov         s0, r3
005088a0: vcvt.f32.u32 s1, s0
005088a4: vmov         s0, r2
005088a8: vcvt.f32.u32 s0, s0
005088ac: vmla.f32     s0, s1, s16
005088b0: vcvt.u32.f32 s0, s0
005088b4: vmov         r3, s0
005088b8: str.w        r3, [r1, #0x204]
005088bc: adds         r1, r1, #4
005088be: subs         r5, r5, #1
005088c0: bne          #0x508892
005088c2: movw         r3, #0x1864
005088c6: add.w        r2, lr, r3
005088ca: add          r3, r8
005088cc: subs         r0, r3, r2
005088ce: movs         r1, #0x40
005088d0: sub.w        r4, sl, r2
005088d4: adds         r3, r2, r0
005088d6: vldr         s1, [r2]
005088da: vldr         s0, [r3]
005088de: adds         r3, r2, r4
005088e0: adds         r2, r2, #4
005088e2: subs         r1, r1, #1
005088e4: vsub.f32     s0, s0, s1
005088e8: vmla.f32     s1, s0, s16
005088ec: vstr         s1, [r3, #0x304]
005088f0: bne          #0x5088d4
005088f2: movw         r3, #0x1964
005088f6: add.w        r2, lr, r3
005088fa: add          r3, r8
005088fc: subs         r0, r3, r2
005088fe: sub.w        r4, sl, r2
00508902: mov.w        r1, #0x100
00508906: adds         r3, r2, r0
00508908: vldr         s1, [r2]
0050890c: vldr         s0, [r3]
00508910: adds         r3, r2, r4
00508912: addw         r3, r3, #0x404
00508916: adds         r2, r2, #4
00508918: vsub.f32     s0, s0, s1
0050891c: subs         r1, r1, #1
0050891e: vmla.f32     s1, s0, s16
00508922: vstr         s1, [r3]
00508926: bne          #0x508906
00508928: movw         r3, #0x1d74
0050892c: ldr.w        r2, [lr, r3]
00508930: ldr.w        r3, [r8, r3]
00508934: movw         r1, #0x1d70
00508938: add.w        r0, lr, r1
0050893c: vmov         s0, r2
00508940: vmov         s1, r3
00508944: vcvt.f32.s32 s0, s0
00508948: vcvt.f32.s32 s1, s1
0050894c: vmul.f32     s0, s0, s4
00508950: movw         r3, #0x1d78
00508954: add.w        r5, lr, r3
00508958: vmla.f32     s0, s1, s16
0050895c: add.w        r6, r8, r3
00508960: movw         r3, #0x1d64
00508964: vcvt.s32.f32 s0, s0
00508968: add          r1, r8
0050896a: add.w        sb, r8, #0x1d80
0050896e: add          lr, r3
00508970: add          r8, r3
00508972: vmov         r2, s0
00508976: addw         r7, sl, #0x808
0050897a: ldr          r3, [sp]
0050897c: movw         r4, #0x1d7c
00508980: addw         sl, sl, #0x804
00508984: str.w        r2, [r3, #0x80c]
00508988: vldr         s0, [r0]
0050898c: vldr         s1, [r1]
00508990: ldrd         r0, r3, [sp]
00508994: ldr          r2, [sp, #0x10]
00508996: vmul.f32     s0, s4, s0
0050899a: vmla.f32     s0, s1, s16
0050899e: vstr         s0, [r7]
005089a2: ldr          r3, [r3, r4]
005089a4: ldr          r2, [r2, r4]
005089a6: vmov         s0, r3
005089aa: vmov         s1, r2
005089ae: vcvt.f32.s32 s0, s0
005089b2: vcvt.f32.s32 s1, s1
005089b6: vmul.f32     s0, s0, s4
005089ba: vmla.f32     s0, s1, s16
005089be: vcvt.s32.f32 s0, s0
005089c2: vmov         r3, s0
005089c6: str.w        r3, [r0, #0x814]
005089ca: vldr         s0, [r5]
005089ce: vldr         s1, [r6]
005089d2: ldr          r3, [sp, #4]
005089d4: vmul.f32     s0, s4, s0
005089d8: add.w        r1, r3, #0x1d80
005089dc: vmla.f32     s0, s1, s16
005089e0: vstr         s0, [r7, #8]
005089e4: ldr          r3, [r1]
005089e6: ldr.w        r2, [sb]
005089ea: vmov         s0, r3
005089ee: vmov         s1, r2
005089f2: vcvt.f32.s32 s0, s0
005089f6: vcvt.f32.s32 s1, s1
005089fa: vmul.f32     s0, s0, s4
005089fe: vmla.f32     s0, s1, s16
00508a02: vcvt.s32.f32 s0, s0
00508a06: vmov         r3, s0
00508a0a: str.w        r3, [r0, #0x818]
00508a0e: ldr          r3, [r1, #4]
00508a10: ldr.w        r2, [sb, #4]
00508a14: vmov         s0, r3
00508a18: vmov         s1, r2
00508a1c: vcvt.f32.s32 s0, s0
00508a20: vcvt.f32.s32 s1, s1
00508a24: vmul.f32     s0, s0, s4
00508a28: vmla.f32     s0, s1, s16
00508a2c: vcvt.s32.f32 s0, s0
00508a30: vmov         r3, s0
00508a34: str.w        r3, [r0, #0x81c]
00508a38: vldr         s0, [lr]
00508a3c: vldr         s1, [r8]
00508a40: vmul.f32     s0, s4, s0
00508a44: vmla.f32     s0, s1, s16
00508a48: vstr         s0, [sl]
00508a4c: ldr          r3, [r1, #0xc]
00508a4e: ldr.w        r2, [sb, #0xc]
00508a52: vmov         s0, r3
00508a56: vmov         s1, r2
00508a5a: vcvt.f32.u32 s0, s0
00508a5e: vcvt.f32.u32 s1, s1
00508a62: vmul.f32     s0, s0, s4
00508a66: vmla.f32     s0, s1, s16
00508a6a: vcvt.s32.f32 s0, s0
00508a6e: vmov         r3, s0
00508a72: str.w        r3, [r0, #0x824]
00508a76: vldr         s0, [r1, #8]
00508a7a: vldr         s1, [sb, #8]
00508a7e: vmul.f32     s0, s4, s0
00508a82: vmla.f32     s0, s1, s16
00508a86: vstr         s0, [sl, #0x1c]
00508a8a: vldr         s0, [r1, #0x10]
00508a8e: vldr         s1, [sb, #0x10]
00508a92: vmul.f32     s0, s4, s0
00508a96: vmla.f32     s0, s1, s16
00508a9a: vstr         s0, [sl, #0x24]
00508a9e: ldr          r3, [r1, #0x14]
00508aa0: ldr.w        r2, [sb, #0x14]
00508aa4: vmov         s0, r3
00508aa8: vmov         s1, r2
00508aac: vcvt.f32.u32 s0, s0
00508ab0: vcvt.f32.u32 s1, s1
00508ab4: vmul.f32     s0, s0, s4
00508ab8: vmla.f32     s0, s1, s16
00508abc: vcvt.u32.f32 s0, s0
00508ac0: vmov         r3, s0
00508ac4: str.w        r3, [r0, #0x82c]
00508ac8: vldr         s0, [r1, #0x1c]
00508acc: vldr         s1, [sb, #0x1c]
00508ad0: ldr          r3, [sp, #0x14]
00508ad2: vmul.f32     s0, s4, s0
00508ad6: vmla.f32     s0, s1, s16
00508ada: vstr         s0, [sl, #0x2c]
00508ade: vldr         s0, [r1, #0x20]
00508ae2: vldr         s1, [sb, #0x20]
00508ae6: vmul.f32     s0, s4, s0
00508aea: vmla.f32     s0, s1, s16
00508aee: vstr         s0, [sl, #0x30]
00508af2: mov          r0, r3
00508af4: add          sp, #0x1c
00508af6: vpop         {d8}
00508afa: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
