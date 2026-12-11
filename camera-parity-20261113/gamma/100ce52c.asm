100ce52c: push.w       {r4, r5, r6, r7, r8, fp, lr}
100ce530: add.w        fp, sp, #0x14
100ce534: bl           #0x10036108
100ce538: sub          sp, #0x28
100ce53a: mov          r5, r0
100ce53c: ldr          r4, [r5, #0x50]
100ce53e: mov          r7, r3
100ce540: mov          r6, r2
100ce542: cmp          r4, #0
100ce544: mov          r8, r1
100ce546: bne          #0x100ce5de
100ce548: bl           #0x100bf9e0
100ce54c: str          r0, [r5, #0x50]
100ce54e: cmp          r0, #0
100ce550: bne          #0x100ce5de
100ce552: movs         r3, #0
100ce554: strb.w       r3, [sp, #0x10]
100ce558: str.w        r3, [sp, #0x11]
100ce55c: str.w        r3, [sp, #0x15]
100ce560: str.w        r3, [sp, #0x19]
100ce564: str.w        r3, [sp, #0x1d]
100ce568: strh.w       r3, [sp, #0x21]
100ce56c: strb.w       r3, [sp, #0x23]
100ce570: movw         r3, #0x60d4
100ce574: movt         r3, #0x1024
100ce578: movw         r2, #0x765c
100ce57c: movt         r2, #0x102d
100ce580: movs         r1, #0x14
100ce582: ldr          r3, [r3]
100ce584: add          r0, sp, #0x10
100ce586: blx          r3
100ce588: ldr          r3, [r5, #4]
100ce58a: mvn          r6, #0x102
100ce58e: cbz          r3, #0x100ce5d2
100ce590: mov          r0, r3
100ce592: ldr          r3, [r3]
100ce594: ldr          r3, [r3, #4]
100ce596: blx          r3
100ce598: cbz          r0, #0x100ce5d2
100ce59a: ldr          r3, [r5, #4]
100ce59c: mov          r0, r3
100ce59e: ldr          r3, [r3]
100ce5a0: ldr          r3, [r3, #4]
100ce5a2: blx          r3
100ce5a4: ldr          r4, [r0, #4]
100ce5a6: cbz          r4, #0x100ce5d2
100ce5a8: add          r3, sp, #0x10
100ce5aa: mov          r0, r4
100ce5ac: ldr          r4, [r4]
100ce5ae: str          r3, [sp, #8]
100ce5b0: movw         r3, #0x943c
100ce5b4: movt         r3, #0x102d
100ce5b8: movw         r2, #0x9460
100ce5bc: movt         r2, #0x102d
100ce5c0: movw         r1, #0x76e8
100ce5c4: movt         r1, #0x102d
100ce5c8: ldr          r4, [r4, #0xc]
100ce5ca: str          r3, [sp]
100ce5cc: movs         r3, #0x8c
100ce5ce: str          r6, [sp, #4]
100ce5d0: blx          r4
100ce5d2: mov          r0, r6
100ce5d4: add          sp, #0x28
100ce5d6: bl           #0x10036120
100ce5da: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100ce5de: ldr          r3, [r5, #0x5c]
100ce5e0: cmp          r3, #0
100ce5e2: bne          #0x100ce6a0
100ce5e4: movw         r3, #0x60e0
100ce5e8: movt         r3, #0x1024
100ce5ec: movs         r0, #0xc
100ce5ee: ldr          r3, [r3]
100ce5f0: blx          r3
100ce5f2: cbz          r0, #0x100ce606
100ce5f4: movw         r3, #0xa780
100ce5f8: movt         r3, #0x102e
100ce5fc: str          r3, [r0]
100ce5fe: movs         r3, #0
100ce600: strd         r3, r3, [r0, #4]
100ce604: b            #0x100ce608
100ce606: movs         r0, #0
100ce608: str          r0, [r5, #0x5c]
100ce60a: cmp          r0, #0
100ce60c: bne          #0x100ce6a0
100ce60e: movs         r3, #0
100ce610: strb.w       r3, [sp, #0x10]
100ce614: str.w        r3, [sp, #0x11]
100ce618: str.w        r3, [sp, #0x15]
100ce61c: str.w        r3, [sp, #0x19]
100ce620: str.w        r3, [sp, #0x1d]
100ce624: strh.w       r3, [sp, #0x21]
100ce628: strb.w       r3, [sp, #0x23]
100ce62c: movw         r3, #0x60d4
100ce630: movt         r3, #0x1024
100ce634: movw         r2, #0x765c
100ce638: movt         r2, #0x102d
100ce63c: movs         r1, #0x14
100ce63e: ldr          r3, [r3]
100ce640: add          r0, sp, #0x10
100ce642: blx          r3
100ce644: ldr          r3, [r5, #4]
100ce646: mvn          r6, #0x102
100ce64a: cmp          r3, #0
100ce64c: beq          #0x100ce5d2
100ce64e: mov          r0, r3
100ce650: ldr          r3, [r3]
100ce652: ldr          r3, [r3, #4]
100ce654: blx          r3
100ce656: cmp          r0, #0
100ce658: beq          #0x100ce5d2
100ce65a: ldr          r3, [r5, #4]
100ce65c: mov          r0, r3
100ce65e: ldr          r3, [r3]
100ce660: ldr          r3, [r3, #4]
100ce662: blx          r3
100ce664: ldr          r4, [r0, #4]
100ce666: cmp          r4, #0
100ce668: beq          #0x100ce5d2
100ce66a: add          r3, sp, #0x10
100ce66c: mov          r0, r4
100ce66e: ldr          r4, [r4]
100ce670: str          r3, [sp, #8]
100ce672: movw         r3, #0x943c
100ce676: movt         r3, #0x102d
100ce67a: movw         r2, #0x9460
100ce67e: movt         r2, #0x102d
100ce682: movw         r1, #0x76e8
100ce686: movt         r1, #0x102d
100ce68a: ldr          r4, [r4, #0xc]
100ce68c: str          r3, [sp]
100ce68e: movs         r3, #0x93
100ce690: str          r6, [sp, #4]
100ce692: blx          r4
100ce694: mov          r0, r6
100ce696: add          sp, #0x28
100ce698: bl           #0x10036120
100ce69c: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100ce6a0: movw         r0, #0x8198
100ce6a4: movt         r0, #0x102d
100ce6a8: ldr          r4, [r5, #0x50]
100ce6aa: movs         r3, #0
100ce6ac: mov          r2, r6
100ce6ae: mov          r1, r8
100ce6b0: bl           #0x1003fda0
100ce6b4: ldr          r0, [r4, #4]
100ce6b6: bl           #0x100ca9a4
100ce6ba: mov          r6, r0
100ce6bc: cmp          r6, #0
100ce6be: beq          #0x100ce742
100ce6c0: movs         r3, #0
100ce6c2: add          r1, sp, #0x10
100ce6c4: strb.w       r3, [sp, #0x10]
100ce6c8: str.w        r3, [sp, #0x11]
100ce6cc: str.w        r3, [sp, #0x15]
100ce6d0: str.w        r3, [sp, #0x19]
100ce6d4: str.w        r3, [sp, #0x1d]
100ce6d8: strh.w       r3, [sp, #0x21]
100ce6dc: strb.w       r3, [sp, #0x23]
100ce6e0: bl           #0x100b7898
100ce6e4: ldr          r3, [r5, #4]
100ce6e6: cmp          r3, #0
100ce6e8: beq.w        #0x100ce5d2
100ce6ec: mov          r0, r3
100ce6ee: ldr          r3, [r3]
100ce6f0: ldr          r3, [r3, #4]
100ce6f2: blx          r3
100ce6f4: cmp          r0, #0
100ce6f6: beq.w        #0x100ce5d2
100ce6fa: ldr          r3, [r5, #4]
100ce6fc: mov          r0, r3
100ce6fe: ldr          r3, [r3]
100ce700: ldr          r3, [r3, #4]
100ce702: blx          r3
100ce704: ldr          r4, [r0, #4]
100ce706: cmp          r4, #0
100ce708: beq.w        #0x100ce5d2
100ce70c: add          r3, sp, #0x10
100ce70e: mov          r0, r4
100ce710: ldr          r4, [r4]
100ce712: str          r3, [sp, #8]
100ce714: movw         r3, #0x943c
100ce718: movt         r3, #0x102d
100ce71c: movw         r2, #0x9460
100ce720: movt         r2, #0x102d
100ce724: movw         r1, #0x76e8
100ce728: movt         r1, #0x102d
100ce72c: ldr          r4, [r4, #0xc]
100ce72e: str          r3, [sp]
100ce730: movs         r3, #0x99
100ce732: str          r6, [sp, #4]
100ce734: blx          r4
100ce736: mov          r0, r6
100ce738: add          sp, #0x28
100ce73a: bl           #0x10036120
100ce73e: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100ce742: ldr          r3, [r5, #0x50]
100ce744: movw         r0, #0x8eb4
100ce748: movt         r0, #0x102d
100ce74c: ldr          r3, [r3, #4]
100ce74e: add.w        r1, r3, #0x18
100ce752: bl           #0x1003fda0
100ce756: ldr          r2, [r3, #0x1c]
100ce758: str          r2, [r5, #0x58]
100ce75a: cmp          r2, #0
100ce75c: beq.w        #0x100ce8ba
100ce760: ldr          r3, [r5, #0x5c]
100ce762: movw         r4, #0xfe9b
100ce766: mov          r1, r4
100ce768: str          r2, [r3, #8]
100ce76a: ldr          r0, [r5, #0x5c]
100ce76c: bl           #0x100ec80c
100ce770: mov          r6, r0
100ce772: mvn          r3, #0x106
100ce776: cmp          r6, r3
100ce778: bne          #0x100ce784
100ce77a: ldr          r0, [r5, #0x5c]
100ce77c: movs         r1, #6
100ce77e: bl           #0x100ec80c
100ce782: mov          r6, r0
100ce784: cmp          r6, #0
100ce786: beq          #0x100ce80c
100ce788: movs         r3, #0
100ce78a: add          r1, sp, #0x10
100ce78c: mov          r0, r6
100ce78e: strb.w       r3, [sp, #0x10]
100ce792: str.w        r3, [sp, #0x11]
100ce796: str.w        r3, [sp, #0x15]
100ce79a: str.w        r3, [sp, #0x19]
100ce79e: str.w        r3, [sp, #0x1d]
100ce7a2: strh.w       r3, [sp, #0x21]
100ce7a6: strb.w       r3, [sp, #0x23]
100ce7aa: bl           #0x100b7898
100ce7ae: ldr          r3, [r5, #4]
100ce7b0: cmp          r3, #0
100ce7b2: beq.w        #0x100ce5d2
100ce7b6: mov          r0, r3
100ce7b8: ldr          r3, [r3]
100ce7ba: ldr          r3, [r3, #4]
100ce7bc: blx          r3
100ce7be: cmp          r0, #0
100ce7c0: beq.w        #0x100ce5d2
100ce7c4: ldr          r3, [r5, #4]
100ce7c6: mov          r0, r3
100ce7c8: ldr          r3, [r3]
100ce7ca: ldr          r3, [r3, #4]
100ce7cc: blx          r3
100ce7ce: ldr          r4, [r0, #4]
100ce7d0: cmp          r4, #0
100ce7d2: beq.w        #0x100ce5d2
100ce7d6: add          r3, sp, #0x10
100ce7d8: mov          r0, r4
100ce7da: ldr          r4, [r4]
100ce7dc: str          r3, [sp, #8]
100ce7de: movw         r3, #0x943c
100ce7e2: movt         r3, #0x102d
100ce7e6: movw         r2, #0x9460
100ce7ea: movt         r2, #0x102d
100ce7ee: movw         r1, #0x76e8
100ce7f2: movt         r1, #0x102d
100ce7f6: ldr          r4, [r4, #0xc]
100ce7f8: str          r3, [sp]
100ce7fa: movs         r3, #0xa9
100ce7fc: str          r6, [sp, #4]
100ce7fe: blx          r4
100ce800: mov          r0, r6
100ce802: add          sp, #0x28
100ce804: bl           #0x10036120
100ce808: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100ce80c: ldr          r3, [r5, #0x58]
100ce80e: mov          r1, r4
100ce810: mov          r0, r5
100ce812: str          r4, [r3, #8]
100ce814: bl           #0x100ce8c8
100ce818: cmp          r0, #0
100ce81a: beq          #0x100ce8ac
100ce81c: movs         r1, #6
100ce81e: mov          r0, r5
100ce820: bl           #0x100ce8c8
100ce824: mov          r6, r0
100ce826: cmp          r6, #0
100ce828: beq          #0x100ce8ac
100ce82a: movs         r3, #0
100ce82c: add          r1, sp, #0x10
100ce82e: strb.w       r3, [sp, #0x10]
100ce832: str.w        r3, [sp, #0x11]
100ce836: str.w        r3, [sp, #0x15]
100ce83a: str.w        r3, [sp, #0x19]
100ce83e: str.w        r3, [sp, #0x1d]
100ce842: strh.w       r3, [sp, #0x21]
100ce846: strb.w       r3, [sp, #0x23]
100ce84a: bl           #0x100b7898
100ce84e: ldr          r3, [r5, #4]
100ce850: cmp          r3, #0
100ce852: beq.w        #0x100ce5d2
100ce856: mov          r0, r3
100ce858: ldr          r3, [r3]
100ce85a: ldr          r3, [r3, #4]
100ce85c: blx          r3
100ce85e: cmp          r0, #0
100ce860: beq.w        #0x100ce5d2
100ce864: ldr          r3, [r5, #4]
100ce866: mov          r0, r3
100ce868: ldr          r3, [r3]
100ce86a: ldr          r3, [r3, #4]
100ce86c: blx          r3
100ce86e: ldr          r4, [r0, #4]
100ce870: cmp          r4, #0
100ce872: beq.w        #0x100ce5d2
100ce876: add          r3, sp, #0x10
100ce878: mov          r0, r4
100ce87a: ldr          r4, [r4]
100ce87c: str          r3, [sp, #8]
100ce87e: movw         r3, #0x943c
100ce882: movt         r3, #0x102d
100ce886: movw         r2, #0x9460
100ce88a: movt         r2, #0x102d
100ce88e: movw         r1, #0x76e8
100ce892: movt         r1, #0x102d
100ce896: ldr          r4, [r4, #0xc]
100ce898: str          r3, [sp]
100ce89a: movs         r3, #0xb6
100ce89c: str          r6, [sp, #4]
100ce89e: blx          r4
100ce8a0: mov          r0, r6
100ce8a2: add          sp, #0x28
100ce8a4: bl           #0x10036120
100ce8a8: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100ce8ac: str          r7, [r5, #0x64]
100ce8ae: movs         r0, #0
100ce8b0: add          sp, #0x28
100ce8b2: bl           #0x10036120
100ce8b6: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100ce8ba: mvn          r0, #0x104
100ce8be: add          sp, #0x28
100ce8c0: bl           #0x10036120
100ce8c4: pop.w        {r4, r5, r6, r7, r8, fp, pc}
