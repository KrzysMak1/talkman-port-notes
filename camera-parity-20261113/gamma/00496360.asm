00496360: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00496364: add.w        fp, sp, #0x18
00496368: ldr          r3, [r0, #0x58]
0049636a: mov          r5, r1
0049636c: mov.w        r8, #4
00496370: cmp          r3, #0x64
00496372: bls          #0x496388
00496374: movs         r3, #1
00496376: strb.w       r3, [r0, #0x3a]
0049637a: movs         r2, #0
0049637c: movs         r3, #8
0049637e: str          r3, [r0, #0x4c]
00496380: strb.w       r2, [r0, #0x38]
00496384: strb         r2, [r0, #0x10]
00496386: b            #0x49659a
00496388: ldr          r3, [r0, #0x4c]
0049638a: movs         r2, #0
0049638c: movs         r6, #1
0049638e: movs         r7, #3
00496390: cmp          r3, #1
00496392: mov.w        lr, #5
00496396: bne          #0x4963ca
00496398: ldrb.w       r3, [r0, #0x35]
0049639c: str          r7, [r0, #0x48]
0049639e: cbz          r3, #0x4963b4
004963a0: ldrb.w       r3, [r5, #0xb55]
004963a4: cbnz         r3, #0x4963b4
004963a6: strb.w       r6, [r0, #0x38]
004963aa: strb.w       r2, [r0, #0x3a]
004963ae: str.w        lr, [r0, #0x4c]
004963b2: b            #0x4963b8
004963b4: movs         r3, #2
004963b6: str          r3, [r0, #0x4c]
004963b8: ldrsh.w      r3, [r5, #0x40]
004963bc: cmp          r3, #0
004963be: it           gt
004963c0: movgt        r3, #1
004963c2: it           le
004963c4: movle        r3, #0
004963c6: strb.w       r3, [r0, #0xb3]
004963ca: ldr          r4, [r0, #0x4c]
004963cc: mov.w        sb, #8
004963d0: cmp          r4, #2
004963d2: bne          #0x496422
004963d4: ldrsh.w      r3, [r5, #0x40]
004963d8: cmp          r3, #0
004963da: ldrb.w       r3, [r0, #0xb3]
004963de: it           gt
004963e0: movgt        r1, #1
004963e2: it           le
004963e4: movle        r1, #0
004963e6: cmp          r3, r1
004963e8: beq          #0x4963ec
004963ea: strb         r2, [r0, #0x14]
004963ec: ldrb.w       r3, [r5, #0x3a]
004963f0: cbz          r3, #0x4963f6
004963f2: ldr          r3, [r0, #0x5c]
004963f4: cbnz         r3, #0x496408
004963f6: ldr          r3, [r0, #0x5c]
004963f8: cmp          r3, #3
004963fa: bhi          #0x496408
004963fc: ldrb.w       r3, [r0, #0x35]
00496400: cbz          r3, #0x496422
00496402: ldrb.w       r3, [r5, #0xb55]
00496406: cbnz         r3, #0x496422
00496408: ldr          r3, [r0, #0x44]
0049640a: cmp          r3, #2
0049640c: beq          #0x49641a
0049640e: strb         r6, [r0, #0x10]
00496410: strb.w       r6, [r0, #0xaf]
00496414: strb         r6, [r0, #0x11]
00496416: str          r7, [r0, #0x4c]
00496418: b            #0x496426
0049641a: movs         r3, #8
0049641c: str          r3, [r0, #0x4c]
0049641e: strb         r2, [r0, #0x14]
00496420: b            #0x49659a
00496422: cmp          r4, #3
00496424: bne          #0x496494
00496426: ldrb.w       r3, [r5, #0xb55]
0049642a: strb         r6, [r0, #0x14]
0049642c: strb.w       r3, [r0, #0xb0]
00496430: ldr          r3, [r0, #0x5c]
00496432: str          r3, [r0, #0x60]
00496434: ldrsh.w      r3, [r5, #0x40]
00496438: cmp          r3, #0
0049643a: it           gt
0049643c: movgt        r3, #1
0049643e: it           le
00496440: movle        r3, #0
00496442: strb.w       r3, [r0, #0xb3]
00496446: ldrb.w       r3, [r0, #0xaf]
0049644a: cbnz         r3, #0x496472
0049644c: ldrb.w       r3, [r0, #0xb0]
00496450: strb         r2, [r0, #0x11]
00496452: cbz          r3, #0x49645e
00496454: strb.w       r6, [r0, #0xae]
00496458: str.w        r8, [r0, #0x4c]
0049645c: b            #0x496472
0049645e: strb.w       r2, [r0, #0xaf]
00496462: strb.w       r2, [r0, #0xae]
00496466: strb.w       r6, [r0, #0x38]
0049646a: strb.w       r2, [r0, #0x3a]
0049646e: str.w        lr, [r0, #0x4c]
00496472: ldrb.w       r3, [r0, #0x35]
00496476: cbz          r3, #0x496494
00496478: ldrb.w       r3, [r5, #0xb55]
0049647c: cbnz         r3, #0x496494
0049647e: strb.w       r2, [r0, #0xaf]
00496482: strb.w       r2, [r0, #0xae]
00496486: strb.w       r6, [r0, #0x38]
0049648a: strb.w       r2, [r0, #0x3a]
0049648e: str.w        lr, [r0, #0x4c]
00496492: b            #0x4964d2
00496494: ldr          r1, [r0, #0x4c]
00496496: cmp          r1, #4
00496498: bne          #0x4964ce
0049649a: ldrd         r4, r3, [r0, #0x5c]
0049649e: cmp          r4, r3
004964a0: bls          #0x4964a4
004964a2: strb         r2, [r0, #0x14]
004964a4: ldrb.w       r3, [r5, #0x3a]
004964a8: cbz          r3, #0x4964b0
004964aa: ldrb.w       r3, [r0, #0xae]
004964ae: cbz          r3, #0x4964c0
004964b0: cmp          r4, #0xa
004964b2: bhi          #0x4964c0
004964b4: ldrb.w       r3, [r0, #0x35]
004964b8: cbz          r3, #0x4964ce
004964ba: ldrb.w       r3, [r5, #0xb55]
004964be: cbnz         r3, #0x4964ce
004964c0: strb.w       r6, [r0, #0x38]
004964c4: strb.w       r2, [r0, #0x3a]
004964c8: str.w        lr, [r0, #0x4c]
004964cc: b            #0x4964d2
004964ce: cmp          r1, #5
004964d0: bne          #0x49651c
004964d2: ldrb.w       r3, [r0, #0xad]
004964d6: strb         r2, [r0, #0x14]
004964d8: cbnz         r3, #0x49651c
004964da: ldr.w        r3, [r5, #0xb44]
004964de: cmp          r3, #4
004964e0: beq          #0x4964f6
004964e2: cmp          r3, #5
004964e4: beq          #0x4964f6
004964e6: cmp          r3, #7
004964e8: beq          #0x4964f6
004964ea: ldr          r3, [r0, #0x68]
004964ec: cmp          r3, #0x50
004964ee: bhs          #0x4964f6
004964f0: ldrb.w       r3, [r0, #0x37]
004964f4: cbz          r3, #0x49651c
004964f6: ldrb.w       r3, [r0, #0xb0]
004964fa: strb.w       r2, [r0, #0x38]
004964fe: strb.w       r6, [r0, #0x3a]
00496502: strb         r2, [r0, #0x10]
00496504: cbz          r3, #0x496512
00496506: movs         r3, #6
00496508: str          r3, [r0, #0x4c]
0049650a: strb.w       r6, [r0, #0xaf]
0049650e: strb         r6, [r0, #0x12]
00496510: b            #0x496522
00496512: movs         r3, #7
00496514: str          r3, [r0, #0x4c]
00496516: strb.w       r6, [r0, #0xae]
0049651a: b            #0x496562
0049651c: ldr          r3, [r0, #0x4c]
0049651e: cmp          r3, #6
00496520: bne          #0x49655c
00496522: ldrb.w       r3, [r0, #0xaf]
00496526: strb         r2, [r0, #0x14]
00496528: cbnz         r3, #0x49653c
0049652a: strb         r2, [r0, #0x12]
0049652c: strb.w       r6, [r0, #0xae]
00496530: ldrb.w       r3, [r5, #0xb55]
00496534: strb.w       r3, [r0, #0xb0]
00496538: movs         r3, #7
0049653a: str          r3, [r0, #0x4c]
0049653c: ldrb.w       r3, [r0, #0x35]
00496540: cbz          r3, #0x496558
00496542: ldrb.w       r3, [r5, #0xb55]
00496546: cbnz         r3, #0x496558
00496548: strb.w       r2, [r0, #0xaf]
0049654c: strb.w       r2, [r0, #0xae]
00496550: strd         r8, sb, [r0, #0x48]
00496554: strb.w       r6, [r0, #0x38]
00496558: ldr          r3, [r0, #0x5c]
0049655a: str          r3, [r0, #0x64]
0049655c: ldr          r3, [r0, #0x4c]
0049655e: cmp          r3, #7
00496560: bne          #0x496594
00496562: ldr          r1, [r0, #0x5c]
00496564: ldr          r3, [r0, #0x64]
00496566: strb         r6, [r0, #0x14]
00496568: cmp          r1, r3
0049656a: bls          #0x49656e
0049656c: strb         r2, [r0, #0x14]
0049656e: ldrb.w       r3, [r5, #0x3a]
00496572: cbz          r3, #0x49657a
00496574: ldrb.w       r3, [r0, #0xae]
00496578: cbz          r3, #0x49658a
0049657a: cmp          r1, #7
0049657c: bhi          #0x49658a
0049657e: ldrb.w       r3, [r0, #0x35]
00496582: cbz          r3, #0x496594
00496584: ldrb.w       r3, [r5, #0xb55]
00496588: cbnz         r3, #0x496594
0049658a: strd         r8, sb, [r0, #0x48]
0049658e: strb.w       r2, [r0, #0x38]
00496592: b            #0x49659a
00496594: ldr          r3, [r0, #0x4c]
00496596: cmp          r3, #8
00496598: bne          #0x49659e
0049659a: str.w        r8, [r0, #0x48]
0049659e: ldr          r3, [r0, #0x44]
004965a0: cmp          r3, #2
004965a2: bne          #0x4965a8
004965a4: strb.w       r2, [r0, #0x3a]
004965a8: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
