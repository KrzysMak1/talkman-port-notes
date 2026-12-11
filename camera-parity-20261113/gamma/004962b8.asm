004962b8: push.w       {r3, r4, fp, lr}
004962bc: add.w        fp, sp, #8
004962c0: ldrb.w       r3, [r0, #0xb0]
004962c4: movs         r2, #0
004962c6: movs         r4, #1
004962c8: cbz          r3, #0x4962ea
004962ca: ldrb         r3, [r0, #0x12]
004962cc: cbnz         r3, #0x4962de
004962ce: strb.w       r2, [r0, #0x38]
004962d2: strb.w       r4, [r0, #0x3a]
004962d6: strb         r2, [r0, #0x10]
004962d8: strb.w       r4, [r0, #0xaf]
004962dc: strb         r4, [r0, #0x12]
004962de: ldrb.w       r3, [r0, #0xaf]
004962e2: cbnz         r3, #0x4962ea
004962e4: strb         r2, [r0, #0x12]
004962e6: strb.w       r2, [r0, #0xb0]
004962ea: ldr          r3, [r0, #0x44]
004962ec: cbnz         r3, #0x4962f4
004962ee: strb.w       r4, [r0, #0x3a]
004962f2: b            #0x496318
004962f4: cmp          r3, #1
004962f6: strb.w       r2, [r0, #0x3a]
004962fa: bne          #0x496318
004962fc: ldr.w        r3, [r1, #0xb44]
00496300: cmp          r3, #2
00496302: beq          #0x496308
00496304: cmp          r3, #3
00496306: bne          #0x496314
00496308: ldrb.w       r3, [r0, #0x37]
0049630c: cbnz         r3, #0x496314
0049630e: strb.w       r4, [r0, #0x38]
00496312: b            #0x496318
00496314: strb.w       r2, [r0, #0x38]
00496318: ldrb.w       r3, [r0, #0xb4]
0049631c: movs         r1, #0xff
0049631e: str          r2, [r0, #0x48]
00496320: strb         r2, [r0, #8]
00496322: strb         r2, [r0, #0x18]
00496324: strb.w       r2, [r0, #0x2c]
00496328: strb.w       r2, [r0, #0x24]
0049632c: strb.w       r2, [r0, #0x34]
00496330: cbnz         r3, #0x49633a
00496332: ldr          r3, [r0, #0x6c]
00496334: cmp          r3, #3
00496336: bhs          #0x49633a
00496338: strb         r1, [r0, #8]
0049633a: ldr.w        r2, [r0, #0x80]
0049633e: cmp          r2, #0x14
00496340: bhs          #0x49634e
00496342: ldr.w        r3, [r0, #0x84]
00496346: cmp          r3, #3
00496348: bhs          #0x49634e
0049634a: strb.w       r1, [r0, #0x34]
0049634e: ldr.w        r3, [r0, #0xa0]
00496352: cmp          r2, r3
00496354: bhs          #0x49635a
00496356: strb.w       r1, [r0, #0x34]
0049635a: pop.w        {r3, r4, fp, pc}
