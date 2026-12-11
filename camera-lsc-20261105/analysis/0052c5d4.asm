0052c5d4: push.w       {r4, r5, r6, r7, r8, fp, lr}
0052c5d8: add.w        fp, sp, #0x14
0052c5dc: vpush        {d8}
0052c5e0: sub          sp, #0x24
0052c5e2: vldr         s17, [r3, #4]
0052c5e6: mov          r4, r0
0052c5e8: mov          r0, sp
0052c5ea: mov          r8, r3
0052c5ec: vmov.f32     s0, s17
0052c5f0: mov          r6, r2
0052c5f2: mov          r5, r1
0052c5f4: movs         r7, #0
0052c5f6: bl           #0x533594
0052c5fa: mov          r1, sp
0052c5fc: mov          r0, r5
0052c5fe: bl           #0x5338c0
0052c602: cbz          r0, #0x52c60a
0052c604: movw         r3, #0x2f98
0052c608: b            #0x52c6c6
0052c60a: vldr         s16, [r8]
0052c60e: add          r0, sp, #8
0052c610: vmov.f32     s0, s16
0052c614: bl           #0x533594
0052c618: add          r1, sp, #8
0052c61a: mov          r0, r5
0052c61c: bl           #0x533814
0052c620: cbz          r0, #0x52c656
0052c622: ldrb         r3, [r5]
0052c624: ldr          r2, [r5, #4]
0052c626: movs         r1, #1
0052c628: lsl.w        r3, r1, r3
0052c62c: vmov.f32     s2, s16
0052c630: vmov         s4, r3
0052c634: vmov         s5, r2
0052c638: vcvt.f32.s32 s6, s4
0052c63c: vcvt.f32.s32 s4, s5
0052c640: vmov.f32     s1, s17
0052c644: vdiv.f32     s0, s4, s6
0052c648: bl           #0x502db8
0052c64c: ldr          r1, [sp, #0x48]
0052c64e: mov          r0, r4
0052c650: bl           #0x52bfec
0052c654: b            #0x52c6be
0052c656: vldr         s16, [r6]
0052c65a: add          r0, sp, #0x10
0052c65c: vmov.f32     s0, s16
0052c660: bl           #0x533594
0052c664: add          r1, sp, #0x10
0052c666: mov          r0, r5
0052c668: bl           #0x5338c0
0052c66c: cbz          r0, #0x52c674
0052c66e: movw         r3, #0x2998
0052c672: b            #0x52c6c6
0052c674: vldr         s17, [r6, #4]
0052c678: add          r0, sp, #0x18
0052c67a: vmov.f32     s0, s17
0052c67e: bl           #0x533594
0052c682: add          r1, sp, #0x18
0052c684: mov          r0, r5
0052c686: bl           #0x533814
0052c68a: cbz          r0, #0x52c6c2
0052c68c: ldrb         r3, [r5]
0052c68e: ldr          r2, [r5, #4]
0052c690: movs         r1, #1
0052c692: lsl.w        r3, r1, r3
0052c696: vmov.f32     s2, s17
0052c69a: vmov         s4, r3
0052c69e: vmov         s5, r2
0052c6a2: vcvt.f32.s32 s6, s4
0052c6a6: vcvt.f32.s32 s4, s5
0052c6aa: vmov.f32     s1, s16
0052c6ae: vdiv.f32     s0, s4, s6
0052c6b2: bl           #0x502db8
0052c6b6: ldr          r1, [sp, #0x48]
0052c6b8: mov          r0, r4
0052c6ba: bl           #0x52c0e0
0052c6be: mov          r7, r0
0052c6c0: b            #0x52c6d6
0052c6c2: movw         r3, #0x3598
0052c6c6: ldr          r0, [sp, #0x48]
0052c6c8: adds         r2, r4, r3
0052c6ca: mov.w        r3, #0x600
0052c6ce: mov.w        r1, r3
0052c6d2: bl           #0x55ae54
0052c6d6: mov          r0, r7
0052c6d8: add          sp, #0x24
0052c6da: vpop         {d8}
0052c6de: pop.w        {r4, r5, r6, r7, r8, fp, pc}
