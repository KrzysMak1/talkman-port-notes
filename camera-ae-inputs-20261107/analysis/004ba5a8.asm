004ba5a8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004ba5ac: add.w        fp, sp, #0x1c
004ba5b0: vpush        {d8}
004ba5b4: sub          sp, #0x54
004ba5b6: ldr          r4, [sp, #0x88]
004ba5b8: mov          r6, r3
004ba5ba: movs         r3, #1
004ba5bc: ldr          r5, [r6, #0x78]
004ba5be: strb         r3, [r4]
004ba5c0: ldr          r4, [r6, #0x4c]
004ba5c2: mov          sb, r2
004ba5c4: ldr.w        r2, [r6, #0xa4]
004ba5c8: cmp          r4, r5
004ba5ca: mov          r3, r4
004ba5cc: it           gt
004ba5ce: movgt        r3, r5
004ba5d0: cmp          r3, r2
004ba5d2: mov          r8, r1
004ba5d4: mov          sl, r0
004ba5d6: bgt          #0x4ba5e0
004ba5d8: cmp          r4, r5
004ba5da: ble          #0x4ba5e2
004ba5dc: mov          r4, r5
004ba5de: b            #0x4ba5e2
004ba5e0: mov          r4, r2
004ba5e2: ldr          r3, [sp, #0x98]
004ba5e4: vmov         s1, r4
004ba5e8: vldr         d5, [pc, #0x174] ; 0x0 f32=0.0
004ba5ec: vldr         d2, [pc, #0x168] ; 0x0 f32=0.0
004ba5f0: vmov         s0, r3
004ba5f4: vldr         d3, [pc, #0x158] ; 0x0 f32=0.0
004ba5f8: vcvt.f64.s32 d1, s1
004ba5fc: vcvt.f64.s32 d4, s0
004ba600: vmul.f64     d0, d1, d5
004ba604: vmla.f64     d3, d4, d2
004ba608: mov.w        r2, #0x100
004ba60c: vdiv.f64     d0, d0, d3
004ba610: vcvt.s32.f64 s0, d0
004ba614: vmov         r3, s0
004ba618: cmp          r3, #1
004ba61a: it           lt
004ba61c: movlt        r3, #0
004ba61e: blt          #0x4ba662
004ba620: cmp          r3, #7
004ba622: it           gt
004ba624: movgt        r3, r2
004ba626: bgt          #0x4ba662
004ba628: cmp          r3, #3
004ba62a: bge          #0x4ba63c
004ba62c: movs         r1, #0x78
004ba62e: mul          r3, r3, r1
004ba632: subs         r3, #0x78
004ba634: add.w        r3, r3, r3, lsr #31
004ba638: asrs         r3, r3, #1
004ba63a: b            #0x4ba662
004ba63c: cmp          r3, #5
004ba63e: bge          #0x4ba652
004ba640: subs         r3, r3, #3
004ba642: add.w        r3, r3, r3, lsl #2
004ba646: lsls         r3, r3, #4
004ba648: add.w        r3, r3, r3, lsr #31
004ba64c: asrs         r3, r3, #1
004ba64e: adds         r3, #0x78
004ba650: b            #0x4ba662
004ba652: subs         r3, r3, #5
004ba654: movs         r1, #0x38
004ba656: mul          r3, r3, r1
004ba65a: add.w        r3, r3, r3, lsr #31
004ba65e: asrs         r3, r3, #1
004ba660: adds         r3, #0xc8
004ba662: ldr          r7, [sp, #0x80]
004ba664: vldr         s1, [pc, #0xe4] ; 0x3f000000 f32=0.5
004ba668: ldr          r4, [sp, #0x8c]
004ba66a: str          r3, [r7, #0x34]
004ba66c: vldr         s0, [r6, #0x5c]
004ba670: movs         r3, #0
004ba672: strd         r3, r3, [sp, #0x30]
004ba676: strd         r3, r3, [sp, #0x38]
004ba67a: vadd.f32     s0, s0, s1
004ba67e: strd         r3, r3, [sp, #0x40]
004ba682: strd         r3, r3, [sp, #0x48]
004ba686: vcvt.s32.f32 s0, s0
004ba68a: str          r2, [sp, #0x20]
004ba68c: add.w        r2, r8, #0x74
004ba690: vmov         r3, s0
004ba694: vldr         s0, [r6, #0xb4]
004ba698: mov          r1, sb
004ba69a: str          r3, [sp, #0x1c]
004ba69c: mov          r0, r6
004ba69e: vadd.f32     s0, s0, s1
004ba6a2: str          r4, [sp, #0x10]
004ba6a4: vcvt.s32.f32 s0, s0
004ba6a8: vmov         r3, s0
004ba6ac: vldr         d0, [pc, #0x94] ; 0x0 f32=0.0
004ba6b0: str          r3, [sp, #0x18]
004ba6b2: add          r3, sp, #0x28
004ba6b4: str          r3, [sp, #0xc]
004ba6b6: add          r3, sp, #0x18
004ba6b8: str          r3, [sp, #8]
004ba6ba: add          r3, sp, #0x1c
004ba6bc: str          r3, [sp, #4]
004ba6be: ldrsh.w      r3, [r8, #0x16]
004ba6c2: vstr         d0, [sp, #0x28]
004ba6c6: str          r3, [sp]
004ba6c8: add.w        r3, r8, #0x84
004ba6cc: bl           #0x4bc0bc
004ba6d0: add          r2, sp, #0x18
004ba6d2: add          r1, sp, #0x20
004ba6d4: add          r0, sp, #0x1c
004ba6d6: bl           #0x4e266c
004ba6da: ldr          r3, [sp, #0x84]
004ba6dc: vldr         d8, [sp, #0x28]
004ba6e0: mov          r2, sb
004ba6e2: str          r3, [sp, #0xc]
004ba6e4: add          r3, sp, #0x30
004ba6e6: str          r3, [sp, #8]
004ba6e8: ldr          r3, [sp, #0x18]
004ba6ea: vmov.f64     d0, d8
004ba6ee: mov          r1, r8
004ba6f0: str          r3, [sp, #4]
004ba6f2: ldr          r3, [sp, #0x1c]
004ba6f4: mov          r0, sl
004ba6f6: str          r4, [sp, #0x10]
004ba6f8: str          r3, [sp]
004ba6fa: mov          r3, r6
004ba6fc: bl           #0x4bcc74
004ba700: mov          r5, r0
004ba702: mov.w        r3, #0x20000
004ba706: vstr         d8, [r7, #0x38]
004ba70a: str          r3, [r4, #4]
004ba70c: cbnz         r5, #0x4ba738
004ba70e: ldr          r3, [sp, #0x30]
004ba710: add          r2, sp, #0x18
004ba712: add          r1, sp, #0x20
004ba714: str          r3, [sp, #0x1c]
004ba716: ldr          r3, [sp, #0x38]
004ba718: add          r0, sp, #0x1c
004ba71a: str          r3, [sp, #0x20]
004ba71c: ldr          r3, [sp, #0x40]
004ba71e: str          r3, [sp, #0x18]
004ba720: bl           #0x4e266c
004ba724: ldr          r3, [sp, #0x1c]
004ba726: mov          r0, r5
004ba728: strh         r3, [r7]
004ba72a: ldr          r3, [sp, #0x18]
004ba72c: strh         r3, [r7, #2]
004ba72e: add          sp, #0x54
004ba730: vpop         {d8}
004ba734: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004ba738: mov          r0, r5
004ba73a: add          sp, #0x54
004ba73c: vpop         {d8}
004ba740: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
