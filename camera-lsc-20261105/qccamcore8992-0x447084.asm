00447084: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
00447088: add.w        fp, sp, #0x20
0044708c: ldrb.w       sb, [r0, #0x338]
00447090: ldrd         r7, r6, [r0, #0x32c]
00447094: ldr.w        r8, [r0, #0x334]
00447098: mov          r5, r0
0044709a: add.w        r1, r5, #0x1c
0044709e: adds         r0, #0x1c
004470a0: mov.w        r2, #0x308
004470a4: bl           #0x4010e0
004470a8: ldr          r0, [r5, #4]
004470aa: movs         r3, #1
004470ac: add.w        r1, r5, #0x1c
004470b0: strb.w       r3, [r5, #0x324]
004470b4: bl           #0x459a8c
004470b8: mov          r4, r0
004470ba: cbnz         r4, #0x4470ec
004470bc: ldr          r3, [r5, #4]
004470be: ldr          r2, [r3, #0xc]
004470c0: cbnz         r2, #0x4470c6
004470c2: ldr          r4, [pc, #0x44]
004470c4: b            #0x4470ec
004470c6: cmp          r2, #1
004470c8: mov          r2, r7
004470ca: mov          r1, r8
004470cc: bne          #0x4470d8
004470ce: ldr          r0, [r3, #4]
004470d0: mov          r3, r6
004470d2: bl           #0x4a0150
004470d6: b            #0x4470e4
004470d8: ldr          r0, [r3, #8]
004470da: mov          r3, r6
004470dc: str.w        sb, [sp]
004470e0: bl           #0x4a2cd4
004470e4: mov          r4, r0
004470e6: cmp          r4, #0
004470e8: it           eq
004470ea: moveq        r4, #0
004470ec: ldr.w        r3, [r5, #0x33c]
004470f0: cbz          r3, #0x447100
004470f2: mov          r0, r3
004470f4: ldr          r3, [r3]
004470f6: ldr          r3, [r3]
004470f8: blx          r3
004470fa: mov          r0, r4
004470fc: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
00447100: mov          r0, r4
00447102: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
