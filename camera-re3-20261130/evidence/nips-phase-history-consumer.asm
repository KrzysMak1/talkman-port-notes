004e43d0: str.w    r8, [r4, #0x74]
004e43d4: bl       #0x4f4f9c
004e43d8: cmp      r0, r7
004e43da: mvn      r3, #0
004e43de: it       lt
004e43e0: movlt    r3, #1
004e43e2: mov      r0, r4
004e43e4: str      r3, [r4, #0x70]
004e43e6: bl       #0x4f4b70
004e43ea: ldrb.w   r3, [r4, #0x59]
004e43ee: cbz      r3, #0x4e43fc
004e43f0: mov      r0, r4
004e43f2: strb.w   r8, [r4, #0x58]
004e43f6: bl       #0x4f4ef8
004e43fa: str      r0, [r4, #0x5c]
004e43fc: mov      r0, r4
004e43fe: bl       #0x4f4f9c
004e4402: add.w    r3, r4, #0x38
004e4406: ldr      r2, [r4, #0x74]
004e4408: str      r3, [sp, #4]
004e440a: ldr      r3, [r4, #0x70]
004e440c: str      r0, [sp]
004e440e: add.w    r1, r4, #0x6c
004e4412: mov      r0, r4
004e4414: bl       #0x4f4e40
004e4418: ldr      r3, [r5, #0x38]
004e441a: adds     r6, r6, #1
004e441c: cmp      r6, r3
004e441e: blt      #0x4e43c0
004e4420: ldr      r0, [r5, #0xc]
004e4422: bl       #0x4f1ec8
004e4426: movs     r3, #0
004e4428: str      r3, [r5, #0x40]
004e442a: ldr      r3, [r5, #0x34]
004e442c: movs     r1, #0
004e442e: mov      r0, r3
004e4430: ldr      r3, [r3]
004e4432: ldr      r3, [r3, #8]
004e4434: blx      r3
004e4436: ldr      r3, [r0]
004e4438: movs     r0, #1
004e443a: ldr      r3, [r3, #0x74]
004e443c: str      r3, [r5, #0x3c]
004e443e: pop.w    {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
004e4442: movs     r0, r0
004e4444: push.w   {r3, r4, r5, r6, fp, lr}
004e4448: add.w    fp, sp, #0x10
004e444c: vpush    {d8}
004e4450: vldr     s4, [pc, #0x70]
004e4454: movs     r4, #0
004e4456: mov      r5, r0
004e4458: ldr      r6, [r5, #0x40]
004e445a: vcmpe.f32 s0, s4
004e445e: mvn      r3, #0
004e4462: vmrs     apsr_nzcv, fpscr
004e4466: str      r3, [r5, #0x40]
004e4468: ldr      r3, [r5, #0x38]
004e446a: it       lo
004e446c: movlo    r4, #1
004e446e: cmp      r4, r3
