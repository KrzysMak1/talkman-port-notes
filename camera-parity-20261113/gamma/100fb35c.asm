100fb35c: push.w       {r4, r5, r6, fp, lr}
100fb360: add.w        fp, sp, #0xc
100fb364: bl           #0x10036108
100fb368: sub          sp, #0x38
100fb36a: mov          r6, r2
100fb36c: mov          r4, r0
100fb36e: str          r1, [sp, #0x18]
100fb370: cmp          r1, #0
100fb372: bne          #0x100fb400
100fb374: movs         r3, #0
100fb376: strb.w       r3, [sp, #0x20]
100fb37a: str.w        r3, [sp, #0x21]
100fb37e: str.w        r3, [sp, #0x25]
100fb382: str.w        r3, [sp, #0x29]
100fb386: str.w        r3, [sp, #0x2d]
100fb38a: strh.w       r3, [sp, #0x31]
100fb38e: strb.w       r3, [sp, #0x33]
100fb392: movw         r3, #0x60d4
100fb396: movt         r3, #0x1024
100fb39a: movw         r2, #0x7684
100fb39e: movt         r2, #0x102d
100fb3a2: movs         r1, #0x14
100fb3a4: ldr          r3, [r3]
100fb3a6: add          r0, sp, #0x20
100fb3a8: blx          r3
100fb3aa: ldr          r3, [r4, #0x1c]
100fb3ac: ldr          r5, [pc, #0x394] ; 0xfffffefa
100fb3ae: cbz          r3, #0x100fb3f4
100fb3b0: mov          r0, r3
100fb3b2: ldr          r3, [r3]
100fb3b4: ldr          r3, [r3, #4]
100fb3b6: blx          r3
100fb3b8: cbz          r0, #0x100fb3f4
100fb3ba: ldr          r3, [r4, #0x1c]
100fb3bc: mov          r0, r3
100fb3be: ldr          r3, [r3]
100fb3c0: ldr          r3, [r3, #4]
100fb3c2: blx          r3
100fb3c4: ldr          r4, [r0, #4]
100fb3c6: cbz          r4, #0x100fb3f4
100fb3c8: add          r3, sp, #0x20
100fb3ca: mov          r0, r4
100fb3cc: ldr          r4, [r4]
100fb3ce: str          r3, [sp, #8]
100fb3d0: movw         r3, #0xc4e4
100fb3d4: movt         r3, #0x102d
100fb3d8: movw         r2, #0xc3ac
100fb3dc: movt         r2, #0x102d
100fb3e0: movw         r1, #0x76e8
100fb3e4: movt         r1, #0x102d
100fb3e8: ldr          r4, [r4, #0xc]
100fb3ea: str          r3, [sp]
100fb3ec: mov.w        r3, #0x220
100fb3f0: str          r5, [sp, #4]
100fb3f2: blx          r4
100fb3f4: mov          r0, r5
100fb3f6: add          sp, #0x38
100fb3f8: bl           #0x10036120
100fb3fc: pop.w        {r4, r5, r6, fp, pc}
100fb400: ldr          r3, [r4, #4]
100fb402: cmp          r3, #0
100fb404: bne          #0x100fb498
100fb406: movs         r3, #0
100fb408: strb.w       r3, [sp, #0x20]
100fb40c: str.w        r3, [sp, #0x21]
100fb410: str.w        r3, [sp, #0x25]
100fb414: str.w        r3, [sp, #0x29]
100fb418: str.w        r3, [sp, #0x2d]
100fb41c: strh.w       r3, [sp, #0x31]
100fb420: strb.w       r3, [sp, #0x33]
100fb424: movw         r3, #0x60d4
100fb428: movt         r3, #0x1024
100fb42c: movw         r2, #0x7650
100fb430: movt         r2, #0x102d
100fb434: movs         r1, #0x14
100fb436: ldr          r3, [r3]
100fb438: add          r0, sp, #0x20
100fb43a: blx          r3
100fb43c: ldr          r3, [r4, #0x1c]
100fb43e: ldr          r5, [pc, #0x300] ; 0xfffffefe
100fb440: cmp          r3, #0
100fb442: beq          #0x100fb3f4
100fb444: mov          r0, r3
100fb446: ldr          r3, [r3]
100fb448: ldr          r3, [r3, #4]
100fb44a: blx          r3
100fb44c: cmp          r0, #0
100fb44e: beq          #0x100fb3f4
100fb450: ldr          r3, [r4, #0x1c]
100fb452: mov          r0, r3
100fb454: ldr          r3, [r3]
100fb456: ldr          r3, [r3, #4]
100fb458: blx          r3
100fb45a: ldr          r4, [r0, #4]
100fb45c: cmp          r4, #0
100fb45e: beq          #0x100fb3f4
100fb460: add          r3, sp, #0x20
100fb462: mov          r0, r4
100fb464: ldr          r4, [r4]
100fb466: str          r3, [sp, #8]
100fb468: movw         r3, #0xc4e4
100fb46c: movt         r3, #0x102d
100fb470: movw         r2, #0xc3ac
100fb474: movt         r2, #0x102d
100fb478: movw         r1, #0x76e8
100fb47c: movt         r1, #0x102d
100fb480: ldr          r4, [r4, #0xc]
100fb482: str          r3, [sp]
100fb484: movw         r3, #0x226
100fb488: str          r5, [sp, #4]
100fb48a: blx          r4
100fb48c: mov          r0, r5
100fb48e: add          sp, #0x38
100fb490: bl           #0x10036120
100fb494: pop.w        {r4, r5, r6, fp, pc}
100fb498: movs         r2, #0
100fb49a: str          r2, [sp, #0x14]
100fb49c: add.w        r0, r3, #0x14
100fb4a0: ldr          r3, [r3, #0x14]
100fb4a2: add          r2, sp, #0x14
100fb4a4: add          r1, sp, #0x18
100fb4a6: ldr          r3, [r3, #0xc]
100fb4a8: blx          r3
100fb4aa: cmp          r0, #0
100fb4ac: beq.w        #0x100fb6b2
100fb4b0: ldr          r3, [sp, #0x14]
100fb4b2: cmp          r3, #0
100fb4b4: beq.w        #0x100fb6b2
100fb4b8: movs         r2, #0
100fb4ba: str          r2, [sp, #0x10]
100fb4bc: mov          r0, r3
100fb4be: ldr          r3, [r3]
100fb4c0: add          r1, sp, #0x10
100fb4c2: ldr          r3, [r3, #4]
100fb4c4: blx          r3
100fb4c6: mov          r5, r0
100fb4c8: cmp          r5, #0
100fb4ca: beq          #0x100fb550
100fb4cc: movs         r3, #0
100fb4ce: add          r1, sp, #0x20
100fb4d0: strb.w       r3, [sp, #0x20]
100fb4d4: str.w        r3, [sp, #0x21]
100fb4d8: str.w        r3, [sp, #0x25]
100fb4dc: str.w        r3, [sp, #0x29]
100fb4e0: str.w        r3, [sp, #0x2d]
100fb4e4: strh.w       r3, [sp, #0x31]
100fb4e8: strb.w       r3, [sp, #0x33]
100fb4ec: bl           #0x100b7898
100fb4f0: ldr          r3, [r4, #0x1c]
100fb4f2: cmp          r3, #0
100fb4f4: beq.w        #0x100fb3f4
100fb4f8: mov          r0, r3
100fb4fa: ldr          r3, [r3]
100fb4fc: ldr          r3, [r3, #4]
100fb4fe: blx          r3
100fb500: cmp          r0, #0
100fb502: beq.w        #0x100fb3f4
100fb506: ldr          r3, [r4, #0x1c]
100fb508: mov          r0, r3
100fb50a: ldr          r3, [r3]
100fb50c: ldr          r3, [r3, #4]
100fb50e: blx          r3
100fb510: ldr          r4, [r0, #4]
100fb512: cmp          r4, #0
100fb514: beq.w        #0x100fb3f4
100fb518: add          r3, sp, #0x20
100fb51a: mov          r0, r4
100fb51c: ldr          r4, [r4]
100fb51e: str          r3, [sp, #8]
100fb520: movw         r3, #0xc4e4
100fb524: movt         r3, #0x102d
100fb528: movw         r2, #0xc3ac
100fb52c: movt         r2, #0x102d
100fb530: movw         r1, #0x76e8
100fb534: movt         r1, #0x102d
100fb538: ldr          r4, [r4, #0xc]
100fb53a: str          r3, [sp]
100fb53c: movw         r3, #0x236
100fb540: str          r5, [sp, #4]
100fb542: blx          r4
100fb544: mov          r0, r5
100fb546: add          sp, #0x38
100fb548: bl           #0x10036120
100fb54c: pop.w        {r4, r5, r6, fp, pc}
100fb550: ldr          r3, [sp, #0x10]
100fb552: cmp          r3, #0
100fb554: bne          #0x100fb5f0
100fb556: movs         r3, #0
100fb558: strb.w       r3, [sp, #0x20]
100fb55c: str.w        r3, [sp, #0x21]
100fb560: str.w        r3, [sp, #0x25]
100fb564: str.w        r3, [sp, #0x29]
100fb568: str.w        r3, [sp, #0x2d]
100fb56c: strh.w       r3, [sp, #0x31]
100fb570: strb.w       r3, [sp, #0x33]
100fb574: movw         r3, #0x60d4
100fb578: movt         r3, #0x1024
100fb57c: movw         r2, #0x7674
100fb580: movt         r2, #0x102d
100fb584: movs         r1, #0x14
100fb586: ldr          r3, [r3]
100fb588: add          r0, sp, #0x20
100fb58a: blx          r3
100fb58c: ldr          r3, [r4, #0x1c]
100fb58e: mvn          r5, #0x104
100fb592: cmp          r3, #0
100fb594: beq.w        #0x100fb3f4
100fb598: mov          r0, r3
100fb59a: ldr          r3, [r3]
100fb59c: ldr          r3, [r3, #4]
100fb59e: blx          r3
100fb5a0: cmp          r0, #0
100fb5a2: beq.w        #0x100fb3f4
100fb5a6: ldr          r3, [r4, #0x1c]
100fb5a8: mov          r0, r3
100fb5aa: ldr          r3, [r3]
100fb5ac: ldr          r3, [r3, #4]
100fb5ae: blx          r3
100fb5b0: ldr          r4, [r0, #4]
100fb5b2: cmp          r4, #0
100fb5b4: beq.w        #0x100fb3f4
100fb5b8: add          r3, sp, #0x20
100fb5ba: mov          r0, r4
100fb5bc: ldr          r4, [r4]
100fb5be: str          r3, [sp, #8]
100fb5c0: movw         r3, #0xc4e4
100fb5c4: movt         r3, #0x102d
100fb5c8: movw         r2, #0xc3ac
100fb5cc: movt         r2, #0x102d
100fb5d0: movw         r1, #0x76e8
100fb5d4: movt         r1, #0x102d
100fb5d8: ldr          r4, [r4, #0xc]
100fb5da: str          r3, [sp]
100fb5dc: movw         r3, #0x23a
100fb5e0: str          r5, [sp, #4]
100fb5e2: blx          r4
100fb5e4: mov          r0, r5
100fb5e6: add          sp, #0x38
100fb5e8: bl           #0x10036120
100fb5ec: pop.w        {r4, r5, r6, fp, pc}
100fb5f0: mov          r0, r3
100fb5f2: ldr          r3, [r3]
100fb5f4: ldr          r3, [r3, #4]
100fb5f6: blx          r3
100fb5f8: mov          r3, r0
100fb5fa: ldr          r3, [r3]
100fb5fc: ldr          r1, [r4, #0x1c]
100fb5fe: ldr          r3, [r3, #0x1c]
100fb600: blx          r3
100fb602: ldr          r3, [sp, #0x10]
100fb604: mov          r0, r3
100fb606: ldr          r3, [r3]
100fb608: ldr          r3, [r3, #8]
100fb60a: blx          r3
100fb60c: mov          r5, r0
100fb60e: cmp          r5, #0
100fb610: beq          #0x100fb6a2
100fb612: ldr          r3, [r4]
100fb614: ldr          r1, [sp, #0x10]
100fb616: mov          r0, r4
100fb618: ldr          r3, [r3, #0x3c]
100fb61a: blx          r3
100fb61c: movs         r3, #0
100fb61e: add          r1, sp, #0x20
100fb620: mov          r0, r5
100fb622: strb.w       r3, [sp, #0x20]
100fb626: str.w        r3, [sp, #0x21]
100fb62a: str.w        r3, [sp, #0x25]
100fb62e: str.w        r3, [sp, #0x29]
100fb632: str.w        r3, [sp, #0x2d]
100fb636: strh.w       r3, [sp, #0x31]
100fb63a: strb.w       r3, [sp, #0x33]
100fb63e: bl           #0x100b7898
100fb642: ldr          r3, [r4, #0x1c]
100fb644: cmp          r3, #0
100fb646: beq.w        #0x100fb3f4
100fb64a: mov          r0, r3
100fb64c: ldr          r3, [r3]
100fb64e: ldr          r3, [r3, #4]
100fb650: blx          r3
100fb652: cmp          r0, #0
100fb654: beq.w        #0x100fb3f4
100fb658: ldr          r3, [r4, #0x1c]
100fb65a: mov          r0, r3
100fb65c: ldr          r3, [r3]
100fb65e: ldr          r3, [r3, #4]
100fb660: blx          r3
100fb662: ldr          r4, [r0, #4]
100fb664: cmp          r4, #0
100fb666: beq.w        #0x100fb3f4
100fb66a: add          r3, sp, #0x20
100fb66c: mov          r0, r4
100fb66e: ldr          r4, [r4]
100fb670: str          r3, [sp, #8]
100fb672: movw         r3, #0xc4e4
100fb676: movt         r3, #0x102d
100fb67a: movw         r2, #0xc3ac
100fb67e: movt         r2, #0x102d
100fb682: movw         r1, #0x76e8
100fb686: movt         r1, #0x102d
100fb68a: ldr          r4, [r4, #0xc]
100fb68c: str          r3, [sp]
100fb68e: movw         r3, #0x243
100fb692: str          r5, [sp, #4]
100fb694: blx          r4
100fb696: mov          r0, r5
100fb698: add          sp, #0x38
100fb69a: bl           #0x10036120
100fb69e: pop.w        {r4, r5, r6, fp, pc}
100fb6a2: ldr          r3, [sp, #0x10]
100fb6a4: movs         r0, #0
100fb6a6: str          r3, [r6]
100fb6a8: add          sp, #0x38
100fb6aa: bl           #0x10036120
100fb6ae: pop.w        {r4, r5, r6, fp, pc}
100fb6b2: movs         r3, #0
100fb6b4: strb.w       r3, [sp, #0x20]
100fb6b8: str.w        r3, [sp, #0x21]
100fb6bc: str.w        r3, [sp, #0x25]
100fb6c0: str.w        r3, [sp, #0x29]
100fb6c4: str.w        r3, [sp, #0x2d]
100fb6c8: strh.w       r3, [sp, #0x31]
100fb6cc: strb.w       r3, [sp, #0x33]
100fb6d0: movw         r3, #0x60d4
100fb6d4: movt         r3, #0x1024
100fb6d8: movw         r2, #0x7640
100fb6dc: movt         r2, #0x102d
100fb6e0: movs         r1, #0x14
100fb6e2: ldr          r3, [r3]
100fb6e4: add          r0, sp, #0x20
100fb6e6: blx          r3
100fb6e8: ldr          r3, [r4, #0x1c]
100fb6ea: mvn          r5, #0x100
100fb6ee: cbz          r3, #0x100fb734
100fb6f0: mov          r0, r3
100fb6f2: ldr          r3, [r3]
100fb6f4: ldr          r3, [r3, #4]
100fb6f6: blx          r3
100fb6f8: cbz          r0, #0x100fb734
100fb6fa: ldr          r3, [r4, #0x1c]
100fb6fc: mov          r0, r3
100fb6fe: ldr          r3, [r3]
100fb700: ldr          r3, [r3, #4]
100fb702: blx          r3
100fb704: ldr          r4, [r0, #4]
100fb706: cbz          r4, #0x100fb734
100fb708: add          r3, sp, #0x20
100fb70a: mov          r0, r4
100fb70c: ldr          r4, [r4]
100fb70e: str          r3, [sp, #8]
100fb710: movw         r3, #0xc4e4
100fb714: movt         r3, #0x102d
100fb718: movw         r2, #0xc3ac
100fb71c: movt         r2, #0x102d
100fb720: movw         r1, #0x76e8
100fb724: movt         r1, #0x102d
100fb728: ldr          r4, [r4, #0xc]
100fb72a: str          r3, [sp]
100fb72c: movw         r3, #0x22e
100fb730: str          r5, [sp, #4]
100fb732: blx          r4
100fb734: mov          r0, r5
100fb736: add          sp, #0x38
100fb738: bl           #0x10036120
100fb73c: pop.w        {r4, r5, r6, fp, pc}
