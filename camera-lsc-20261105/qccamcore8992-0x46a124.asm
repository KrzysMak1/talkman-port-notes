0046a124: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0046a128: add.w        fp, sp, #0x1c
0046a12c: bl           #0x4018dc
0046a130: sub          sp, #0xe0
0046a132: ldr          r3, [r1, #4]
0046a134: mov          r6, r0
0046a136: str          r6, [sp, #8]
0046a138: cmp          r3, #0xf
0046a13a: bne.w        #0x46a304
0046a13e: ldr          r4, [r1, #0x10]
0046a140: cmp          r4, #0
0046a142: beq.w        #0x46a304
0046a146: ldr          r5, [r1, #8]
0046a148: cmp          r5, #0
0046a14a: beq.w        #0x46a304
0046a14e: add          r0, sp, #0x20
0046a150: bl           #0x458a1c
0046a154: add          r0, sp, #0x20
0046a156: movs         r2, #0xba
0046a158: mov          r1, r4
0046a15a: bl           #0x4010e0
0046a15e: cmp          r5, #0xba
0046a160: bne.w        #0x46a304
0046a164: ldr          r4, [r6]
0046a166: movw         r5, #0xda04
0046a16a: movt         r5, #0x57
0046a16e: movw         r2, #0xda10
0046a172: movt         r2, #0x57
0046a176: ldr          r4, [r4, #0x28]
0046a178: ldrb.w       r1, [sp, #0x20]
0046a17c: mov          r3, r5
0046a17e: mov          r0, r6
0046a180: blx          r4
0046a182: ldr          r4, [r6]
0046a184: movw         r2, #0xda24
0046a188: movt         r2, #0x57
0046a18c: ldrb.w       r1, [sp, #0x21]
0046a190: ldr          r4, [r4, #0x30]
0046a192: str          r0, [sp, #0x18]
0046a194: mov          r3, r5
0046a196: mov          r0, r6
0046a198: blx          r4
0046a19a: ldr          r4, [r6]
0046a19c: movw         r2, #0xda3c
0046a1a0: movt         r2, #0x57
0046a1a4: ldrb.w       r1, [sp, #0x22]
0046a1a8: ldr          r4, [r4, #0x30]
0046a1aa: str          r0, [sp, #0x10]
0046a1ac: mov          r3, r5
0046a1ae: mov          r0, r6
0046a1b0: blx          r4
0046a1b2: movw         r3, #0xda54
0046a1b6: movt         r3, #0x57
0046a1ba: ldr          r4, [r6]
0046a1bc: str          r0, [sp, #0xc]
0046a1be: str          r3, [sp]
0046a1c0: ldrb.w       r3, [sp, #0x21]
0046a1c4: ldr          r4, [r4, #0x6c]
0046a1c6: movs         r2, #1
0046a1c8: add.w        r1, sp, #0x23
0046a1cc: mov          r0, r6
0046a1ce: str          r5, [sp, #4]
0046a1d0: blx          r4
0046a1d2: movw         r3, #0xda64
0046a1d6: movt         r3, #0x57
0046a1da: ldr          r4, [r6]
0046a1dc: str          r0, [sp, #0x14]
0046a1de: str          r3, [sp]
0046a1e0: ldrb.w       r3, [sp, #0x21]
0046a1e4: ldr          r4, [r4, #0x6c]
0046a1e6: movs         r2, #1
0046a1e8: add.w        r1, sp, #0x32
0046a1ec: mov          r0, r6
0046a1ee: str          r5, [sp, #4]
0046a1f0: blx          r4
0046a1f2: ldr          r4, [r6]
0046a1f4: movw         r2, #0xda7c
0046a1f8: movt         r2, #0x57
0046a1fc: ldrb.w       r1, [sp, #0x41]
0046a200: ldr          r4, [r4, #0x30]
0046a202: str          r0, [sp, #0x1c]
0046a204: mov          r3, r5
0046a206: mov          r0, r6
0046a208: blx          r4
0046a20a: movw         r3, #0xda90
0046a20e: movt         r3, #0x57
0046a212: ldr          r4, [r6]
0046a214: mov          sl, r0
0046a216: str          r3, [sp]
0046a218: ldrb.w       r3, [sp, #0x41]
0046a21c: ldr          r4, [r4, #0x74]
0046a21e: movs         r2, #1
0046a220: add.w        r1, sp, #0x42
0046a224: mov          r0, r6
0046a226: str          r5, [sp, #4]
0046a228: blx          r4
0046a22a: movw         r3, #0xda9c
0046a22e: movt         r3, #0x57
0046a232: ldr          r4, [r6]
0046a234: mov          sb, r0
0046a236: str          r3, [sp]
0046a238: ldrb.w       r3, [sp, #0x41]
0046a23c: ldr          r4, [r4, #0x74]
0046a23e: movs         r2, #1
0046a240: add          r1, sp, #0x60
0046a242: mov          r0, r6
0046a244: str          r5, [sp, #4]
0046a246: blx          r4
0046a248: movw         r2, #0xdaac
0046a24c: movt         r2, #0x57
0046a250: ldrb.w       r1, [sp, #0x7e]
0046a254: mov          r8, r0
0046a256: mov          r0, r6
0046a258: mov          r3, r5
0046a25a: ldr          r4, [r6]
0046a25c: ldr          r4, [r4, #0x30]
0046a25e: blx          r4
0046a260: movw         r3, #0xdac0
0046a264: movt         r3, #0x57
0046a268: ldr          r4, [r6]
0046a26a: mov          r7, r0
0046a26c: str          r3, [sp]
0046a26e: ldrb.w       r3, [sp, #0x7e]
0046a272: ldr          r4, [r4, #0x74]
0046a274: movs         r2, #1
0046a276: add          r1, sp, #0x80
0046a278: mov          r0, r6
0046a27a: str          r5, [sp, #4]
0046a27c: blx          r4
0046a27e: ldr          r4, [sp, #8]
0046a280: movw         r3, #0xdacc
0046a284: movt         r3, #0x57
0046a288: mov          r6, r0
0046a28a: mov          r0, r4
0046a28c: ldr          r4, [r4]
0046a28e: str          r3, [sp]
0046a290: ldrb.w       r3, [sp, #0x7e]
0046a294: ldr          r4, [r4, #0x74]
0046a296: movs         r2, #1
0046a298: add.w        r1, sp, #0x9e
0046a29c: str          r5, [sp, #4]
0046a29e: blx          r4
0046a2a0: movw         r3, #0xda04
0046a2a4: movt         r3, #0x57
0046a2a8: ldr          r4, [sp, #8]
0046a2aa: mov          r5, r0
0046a2ac: str          r3, [sp, #4]
0046a2ae: movw         r3, #0xdadc
0046a2b2: movt         r3, #0x57
0046a2b6: mov          r0, r4
0046a2b8: ldr          r4, [r4]
0046a2ba: str          r3, [sp]
0046a2bc: ldrb.w       r3, [sp, #0x7e]
0046a2c0: ldr          r4, [r4, #0x74]
0046a2c2: movs         r2, #1
0046a2c4: add          r1, sp, #0xbc
0046a2c6: blx          r4
0046a2c8: and.w        r3, r0, r5
0046a2cc: ands         r3, r6
0046a2ce: ands         r3, r7
0046a2d0: and.w        r3, r3, r8
0046a2d4: ldr          r2, [sp, #0x1c]
0046a2d6: and.w        r3, r3, sb
0046a2da: and.w        r3, r3, sl
0046a2de: ands         r3, r2
0046a2e0: ldr          r2, [sp, #0x14]
0046a2e2: ands         r3, r2
0046a2e4: ldr          r2, [sp, #0xc]
0046a2e6: ands         r3, r2
0046a2e8: ldr          r2, [sp, #0x10]
0046a2ea: ands         r3, r2
0046a2ec: ldr          r2, [sp, #0x18]
0046a2ee: ands         r3, r2
0046a2f0: tst.w        r3, #1
0046a2f4: bne          #0x46a304
0046a2f6: mvn          r0, #0x104
0046a2fa: add          sp, #0xe0
0046a2fc: bl           #0x4018f4
0046a300: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046a304: movs         r0, #0
0046a306: add          sp, #0xe0
0046a308: bl           #0x4018f4
0046a30c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
