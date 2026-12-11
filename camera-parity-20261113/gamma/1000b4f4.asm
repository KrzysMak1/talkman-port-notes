1000b4f4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1000b4f8: add.w        fp, sp, #0x1c
1000b4fc: sub          sp, #0x24
1000b4fe: strd         r0, r3, [sp, #0x14]
1000b502: mov          r3, r1
1000b504: ldr          r4, [r3]
1000b506: movs         r5, #0
1000b508: movw         r8, #0x5ec4
1000b50c: movt         r8, #0x100d
1000b510: ldr          r6, [r4]
1000b512: mov          sb, r2
1000b514: str          r3, [sp, #0x1c]
1000b516: str          r6, [sp, #0x10]
1000b518: mov          sl, r5
1000b51a: movw         r7, #0x4f4
1000b51e: ldr          r3, [r3]
1000b520: cmp          r6, r3
1000b522: beq.w        #0x1000b708
1000b526: ldr          r3, [r6, #0x24]
1000b528: cmp          r3, #0x10
1000b52a: blo          #0x1000b530
1000b52c: ldr          r2, [r6, #0x10]
1000b52e: b            #0x1000b534
1000b530: add.w        r2, r6, #0x10
1000b534: ldr.w        r3, [sb]
1000b538: movw         r1, #0x5eb8
1000b53c: movt         r1, #0x100d
1000b540: mov          r0, sb
1000b542: ldr          r3, [r3, #0x68]
1000b544: blx          r3
1000b546: mov          r4, r0
1000b548: cbz          r4, #0x1000b59a
1000b54a: movw         r3, #0x53b4
1000b54e: movt         r3, #0x100d
1000b552: movw         r2, #0x56b0
1000b556: movt         r2, #0x100d
1000b55a: movw         r1, #0xffff
1000b55e: movs         r0, #2
1000b560: str          r4, [sp, #4]
1000b562: str          r7, [sp]
1000b564: bl           #0x10005d0c
1000b568: mov          r0, r4
1000b56a: bl           #0x100072f8
1000b56e: mov          r5, r0
1000b570: cmp          r5, #0
1000b572: bge.w        #0x1000b6b2
1000b576: movw         r3, #0x53b4
1000b57a: movt         r3, #0x100d
1000b57e: movw         r2, #0x4278
1000b582: movt         r2, #0x100d
1000b586: movw         r1, #0xffff
1000b58a: movs         r0, #2
1000b58c: str          r5, [sp, #8]
1000b58e: str.w        r8, [sp, #4]
1000b592: str          r7, [sp]
1000b594: bl           #0x10005d0c
1000b598: b            #0x1000b6aa
1000b59a: ldr.w        r3, [sb]
1000b59e: movw         r1, #0x5ee0
1000b5a2: movt         r1, #0x100d
1000b5a6: mov          r2, sl
1000b5a8: ldr          r3, [r3, #0x1c]
1000b5aa: mov          r0, sb
1000b5ac: blx          r3
1000b5ae: mov          r4, r0
1000b5b0: add.w        sl, sl, #1
1000b5b4: cbz          r4, #0x1000b608
1000b5b6: movw         r3, #0x53b4
1000b5ba: movt         r3, #0x100d
1000b5be: movw         r2, #0x56b0
1000b5c2: movt         r2, #0x100d
1000b5c6: movw         r6, #0x4f5
1000b5ca: movw         r1, #0xffff
1000b5ce: movs         r0, #2
1000b5d0: str          r4, [sp, #4]
1000b5d2: str          r6, [sp]
1000b5d4: bl           #0x10005d0c
1000b5d8: mov          r0, r4
1000b5da: bl           #0x100072f8
1000b5de: mov          r5, r0
1000b5e0: cmp          r5, #0
1000b5e2: bge          #0x1000b6b2
1000b5e4: movw         r3, #0x53b4
1000b5e8: movt         r3, #0x100d
1000b5ec: movw         r2, #0x4278
1000b5f0: movt         r2, #0x100d
1000b5f4: movw         r1, #0xffff
1000b5f8: movs         r0, #2
1000b5fa: str          r5, [sp, #8]
1000b5fc: str.w        r8, [sp, #4]
1000b600: str          r6, [sp]
1000b602: bl           #0x10005d0c
1000b606: b            #0x1000b6aa
1000b608: ldr          r3, [r6, #0x30]
1000b60a: cmp          r3, #1
1000b60c: beq          #0x1000b61a
1000b60e: cmp          r3, #2
1000b610: beq          #0x1000b616
1000b612: ldr          r5, [pc, #0x134] ; 0x80070057
1000b614: b            #0x1000b620
1000b616: movs         r7, #5
1000b618: b            #0x1000b61c
1000b61a: movs         r7, #4
1000b61c: cmp          r5, #0
1000b61e: bge          #0x1000b648
1000b620: movw         r3, #0x506
1000b624: movw         r2, #0x4278
1000b628: movt         r2, #0x100d
1000b62c: str          r3, [sp]
1000b62e: movw         r3, #0x53b4
1000b632: movt         r3, #0x100d
1000b636: movw         r1, #0xffff
1000b63a: movs         r0, #2
1000b63c: str          r5, [sp, #8]
1000b63e: str.w        r8, [sp, #4]
1000b642: bl           #0x10005d0c
1000b646: b            #0x1000b6aa
1000b648: mov.w        r3, #0x518
1000b64c: movw         r2, #0x5ee8
1000b650: movt         r2, #0x100d
1000b654: str          r3, [sp]
1000b656: movw         r3, #0x53b4
1000b65a: movt         r3, #0x100d
1000b65e: movw         r1, #0xffff
1000b662: movs         r0, #4
1000b664: bl           #0x10005d0c
1000b668: ldrd         r3, r1, [sp, #0x14]
1000b66c: ldrb.w       r2, [sp, #0x48]
1000b670: str          r7, [sp]
1000b672: ldrd         r4, r3, [r3, #0xdc]
1000b676: str          r2, [sp, #8]
1000b678: ldr          r2, [r6, #0x28]
1000b67a: mov          r0, r4
1000b67c: ldr          r4, [r4]
1000b67e: str          r3, [sp, #4]
1000b680: ldr          r3, [r6, #0x2c]
1000b682: ldr          r4, [r4, #0x18]
1000b684: blx          r4
1000b686: movw         r3, #0x523
1000b68a: movw         r2, #0x5f0c
1000b68e: movt         r2, #0x100d
1000b692: str          r3, [sp]
1000b694: movw         r3, #0x53b4
1000b698: movt         r3, #0x100d
1000b69c: mov          r4, r0
1000b69e: movw         r1, #0xffff
1000b6a2: movs         r0, #4
1000b6a4: bl           #0x10005d0c
1000b6a8: cbnz         r4, #0x1000b6be
1000b6aa: cmp          r5, #0
1000b6ac: blt          #0x1000b6e2
1000b6ae: movw         r7, #0x4f4
1000b6b2: add          r0, sp, #0x10
1000b6b4: bl           #0x1000d304
1000b6b8: ldr          r6, [sp, #0x10]
1000b6ba: ldr          r3, [sp, #0x1c]
1000b6bc: b            #0x1000b51e
1000b6be: movw         r3, #0x527
1000b6c2: movw         r2, #0x5f30
1000b6c6: movt         r2, #0x100d
1000b6ca: str          r3, [sp]
1000b6cc: movw         r3, #0x53b4
1000b6d0: movt         r3, #0x100d
1000b6d4: movw         r1, #0xffff
1000b6d8: movs         r0, #2
1000b6da: str          r4, [sp, #4]
1000b6dc: bl           #0x10005d0c
1000b6e0: ldr          r5, [pc, #0x60] ; 0x80004005
1000b6e2: movw         r3, #0x53b4
1000b6e6: movt         r3, #0x100d
1000b6ea: movw         r2, #0x4278
1000b6ee: movt         r2, #0x100d
1000b6f2: movw         r0, #0x52e
1000b6f6: str          r0, [sp]
1000b6f8: movs         r0, #2
1000b6fa: movw         r1, #0xffff
1000b6fe: str          r5, [sp, #8]
1000b700: str.w        r8, [sp, #4]
1000b704: bl           #0x10005d0c
1000b708: cmp          r5, #0
1000b70a: bge          #0x1000b73a
1000b70c: movw         r3, #0x53b4
1000b710: movt         r3, #0x100d
1000b714: movw         r2, #0x4278
1000b718: movt         r2, #0x100d
1000b71c: movw         r0, #0x531
1000b720: str          r0, [sp]
1000b722: movs         r0, #2
1000b724: movw         r1, #0xffff
1000b728: str          r5, [sp, #8]
1000b72a: str.w        r8, [sp, #4]
1000b72e: bl           #0x10005d0c
1000b732: mov          r0, r5
1000b734: add          sp, #0x24
1000b736: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
1000b73a: mov          r0, r5
1000b73c: add          sp, #0x24
1000b73e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
