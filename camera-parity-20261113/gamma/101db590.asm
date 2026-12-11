101db590: push.w       {r4, r5, r6, fp, lr}
101db594: add.w        fp, sp, #0xc
101db598: bl           #0x10036108
101db59c: sub          sp, #0x28
101db59e: mov          r5, r0
101db5a0: ldrd         r3, r4, [r5, #0xc]
101db5a4: movs         r0, #0
101db5a6: mul          r3, r3, r4
101db5aa: cbz          r3, #0x101db5ba
101db5ac: mov          r0, r3
101db5ae: movw         r3, #0x60e0
101db5b2: movt         r3, #0x1024
101db5b6: ldr          r3, [r3]
101db5b8: blx          r3
101db5ba: str          r0, [r5, #4]
101db5bc: cmp          r0, #0
101db5be: bne          #0x101db64c
101db5c0: movs         r3, #0
101db5c2: strb.w       r3, [sp, #0x10]
101db5c6: str.w        r3, [sp, #0x11]
101db5ca: str.w        r3, [sp, #0x15]
101db5ce: str.w        r3, [sp, #0x19]
101db5d2: str.w        r3, [sp, #0x1d]
101db5d6: strh.w       r3, [sp, #0x21]
101db5da: strb.w       r3, [sp, #0x23]
101db5de: movw         r3, #0x60d4
101db5e2: movt         r3, #0x1024
101db5e6: movw         r2, #0x765c
101db5ea: movt         r2, #0x102d
101db5ee: movs         r1, #0x14
101db5f0: ldr          r3, [r3]
101db5f2: add          r0, sp, #0x10
101db5f4: blx          r3
101db5f6: ldr          r3, [r5, #0x18]
101db5f8: mvn          r6, #0x102
101db5fc: cbz          r3, #0x101db640
101db5fe: mov          r0, r3
101db600: ldr          r3, [r3]
101db602: ldr          r3, [r3, #4]
101db604: blx          r3
101db606: cbz          r0, #0x101db640
101db608: ldr          r3, [r5, #0x18]
101db60a: mov          r0, r3
101db60c: ldr          r3, [r3]
101db60e: ldr          r3, [r3, #4]
101db610: blx          r3
101db612: ldr          r4, [r0, #4]
101db614: cbz          r4, #0x101db640
101db616: add          r3, sp, #0x10
101db618: mov          r0, r4
101db61a: ldr          r4, [r4]
101db61c: str          r3, [sp, #8]
101db61e: movw         r3, #0xb180
101db622: movt         r3, #0x102e
101db626: movw         r2, #0xb12c
101db62a: movt         r2, #0x102e
101db62e: movw         r1, #0x76e8
101db632: movt         r1, #0x102d
101db636: ldr          r4, [r4, #0xc]
101db638: str          r3, [sp]
101db63a: movs         r3, #0x47
101db63c: str          r6, [sp, #4]
101db63e: blx          r4
101db640: mov          r0, r6
101db642: add          sp, #0x28
101db644: bl           #0x10036120
101db648: pop.w        {r4, r5, r6, fp, pc}
101db64c: lsls         r3, r4, #2
101db64e: mov.w        r0, #0
101db652: beq          #0x101db662
101db654: mov          r0, r3
101db656: movw         r3, #0x60e0
101db65a: movt         r3, #0x1024
101db65e: ldr          r3, [r3]
101db660: blx          r3
101db662: str          r0, [r5, #8]
101db664: cmp          r0, #0
101db666: bne          #0x101db6fa
101db668: movs         r3, #0
101db66a: strb.w       r3, [sp, #0x10]
101db66e: str.w        r3, [sp, #0x11]
101db672: str.w        r3, [sp, #0x15]
101db676: str.w        r3, [sp, #0x19]
101db67a: str.w        r3, [sp, #0x1d]
101db67e: strh.w       r3, [sp, #0x21]
101db682: strb.w       r3, [sp, #0x23]
101db686: movw         r3, #0x60d4
101db68a: movt         r3, #0x1024
101db68e: movw         r2, #0x765c
101db692: movt         r2, #0x102d
101db696: movs         r1, #0x14
101db698: ldr          r3, [r3]
101db69a: add          r0, sp, #0x10
101db69c: blx          r3
101db69e: ldr          r3, [r5, #0x18]
101db6a0: mvn          r6, #0x102
101db6a4: cmp          r3, #0
101db6a6: beq          #0x101db640
101db6a8: mov          r0, r3
101db6aa: ldr          r3, [r3]
101db6ac: ldr          r3, [r3, #4]
101db6ae: blx          r3
101db6b0: cmp          r0, #0
101db6b2: beq          #0x101db640
101db6b4: ldr          r3, [r5, #0x18]
101db6b6: mov          r0, r3
101db6b8: ldr          r3, [r3]
101db6ba: ldr          r3, [r3, #4]
101db6bc: blx          r3
101db6be: ldr          r4, [r0, #4]
101db6c0: cmp          r4, #0
101db6c2: beq          #0x101db640
101db6c4: add          r3, sp, #0x10
101db6c6: mov          r0, r4
101db6c8: ldr          r4, [r4]
101db6ca: str          r3, [sp, #8]
101db6cc: movw         r3, #0xb180
101db6d0: movt         r3, #0x102e
101db6d4: movw         r2, #0xb12c
101db6d8: movt         r2, #0x102e
101db6dc: movw         r1, #0x76e8
101db6e0: movt         r1, #0x102d
101db6e4: ldr          r4, [r4, #0xc]
101db6e6: str          r3, [sp]
101db6e8: movs         r3, #0x4e
101db6ea: str          r6, [sp, #4]
101db6ec: blx          r4
101db6ee: mov          r0, r6
101db6f0: add          sp, #0x28
101db6f2: bl           #0x10036120
101db6f6: pop.w        {r4, r5, r6, fp, pc}
101db6fa: movs         r1, #0
101db6fc: cbz          r4, #0x101db714
101db6fe: ldr          r2, [r5, #0xc]
101db700: ldr          r3, [r5, #4]
101db702: mla          r2, r2, r1, r3
101db706: ldr          r3, [r5, #8]
101db708: str.w        r2, [r3, r1, lsl #2]
101db70c: ldr          r3, [r5, #0x10]
101db70e: adds         r1, r1, #1
101db710: cmp          r1, r3
101db712: blo          #0x101db6fe
101db714: movw         r4, #0x615c
101db718: movt         r4, #0x1024
101db71c: mov.w        r3, #0x100000
101db720: ldr          r1, [r5, #0x10]
101db722: adds         r3, r3, #2
101db724: ldr          r4, [r4]
101db726: str          r3, [sp, #4]
101db728: movs         r3, #0
101db72a: mov          r2, r1
101db72c: movs         r0, #0
101db72e: str          r3, [sp]
101db730: str          r1, [r5, #0x14]
101db732: blx          r4
101db734: str          r0, [r5, #0x38]
101db736: cmp          r0, #0
101db738: bne          #0x101db7d2
101db73a: movs         r3, #0
101db73c: strb.w       r3, [sp, #0x10]
101db740: str.w        r3, [sp, #0x11]
101db744: str.w        r3, [sp, #0x15]
101db748: str.w        r3, [sp, #0x19]
101db74c: str.w        r3, [sp, #0x1d]
101db750: strh.w       r3, [sp, #0x21]
101db754: strb.w       r3, [sp, #0x23]
101db758: movw         r3, #0x60d4
101db75c: movt         r3, #0x1024
101db760: movw         r2, #0x765c
101db764: movt         r2, #0x102d
101db768: movs         r1, #0x14
101db76a: ldr          r3, [r3]
101db76c: add          r0, sp, #0x10
101db76e: blx          r3
101db770: ldr          r3, [r5, #0x18]
101db772: mvn          r6, #0x102
101db776: cmp          r3, #0
101db778: beq.w        #0x101db640
101db77c: mov          r0, r3
101db77e: ldr          r3, [r3]
101db780: ldr          r3, [r3, #4]
101db782: blx          r3
101db784: cmp          r0, #0
101db786: beq.w        #0x101db640
101db78a: ldr          r3, [r5, #0x18]
101db78c: mov          r0, r3
101db78e: ldr          r3, [r3]
101db790: ldr          r3, [r3, #4]
101db792: blx          r3
101db794: ldr          r4, [r0, #4]
101db796: cmp          r4, #0
101db798: beq.w        #0x101db640
101db79c: add          r3, sp, #0x10
101db79e: mov          r0, r4
101db7a0: ldr          r4, [r4]
101db7a2: str          r3, [sp, #8]
101db7a4: movw         r3, #0xb180
101db7a8: movt         r3, #0x102e
101db7ac: movw         r2, #0xb12c
101db7b0: movt         r2, #0x102e
101db7b4: movw         r1, #0x76e8
101db7b8: movt         r1, #0x102d
101db7bc: ldr          r4, [r4, #0xc]
101db7be: str          r3, [sp]
101db7c0: movs         r3, #0x65
101db7c2: str          r6, [sp, #4]
101db7c4: blx          r4
101db7c6: mov          r0, r6
101db7c8: add          sp, #0x28
101db7ca: bl           #0x10036120
101db7ce: pop.w        {r4, r5, r6, fp, pc}
101db7d2: movs         r0, #0
101db7d4: add          sp, #0x28
101db7d6: bl           #0x10036120
101db7da: pop.w        {r4, r5, r6, fp, pc}
