0044a4fc: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0044a500: add.w        fp, sp, #0x28
0044a504: ldrb.w       r0, [r3, #0x24d]
0044a508: cbz          r0, #0x44a528
0044a50a: ldrb.w       r0, [r3, #0x24e]
0044a50e: cbz          r0, #0x44a528
0044a510: ldrb.w       r0, [r3, #0x24f]
0044a514: cbz          r0, #0x44a528
0044a516: ldrb.w       r0, [r3, #0x250]
0044a51a: cbz          r0, #0x44a528
0044a51c: ldr.w        r0, [r3, #0x260]
0044a520: cmp          r0, #0
0044a522: it           ne
0044a524: movne        r0, #1
0044a526: bne          #0x44a52a
0044a528: movs         r0, #0
0044a52a: cmp.w        r2, #0x100
0044a52e: bls          #0x44a53e
0044a530: cbz          r0, #0x44a53e
0044a532: uxth         r6, r2
0044a534: ldr.w        r2, [r3, #0x260]
0044a538: addw         r5, r3, #0x24d
0044a53c: b            #0x44a548
0044a53e: ldr.w        r2, [r3, #0x254]
0044a542: uxth         r6, r1
0044a544: addw         r5, r3, #0x241
0044a548: ldrb         r3, [r5]
0044a54a: ldr          r1, [sp, #0x34]
0044a54c: mov.w        sl, #0
0044a550: add.w        r7, r2, r3, lsl #2
0044a554: ldrh         r0, [r7, #-0x4]
0044a558: strh.w       sl, [r1]
0044a55c: mvn          r4, #0x106
0044a560: cbnz         r2, #0x44a566
0044a562: mov          r8, r4
0044a564: b            #0x44a572
0044a566: str          r1, [sp]
0044a568: mov          r1, r0
0044a56a: mov          r0, r6
0044a56c: bl           #0x44a460
0044a570: mov          r8, r0
0044a572: ldrb         r3, [r5, #1]
0044a574: ldr          r2, [sp, #0x30]
0044a576: add.w        sb, r7, r3, lsl #2
0044a57a: ldrh         r1, [sb, #-0x4]
0044a57e: strh.w       sl, [r2]
0044a582: cbnz         r7, #0x44a588
0044a584: mov          r0, r4
0044a586: b            #0x44a592
0044a588: str          r2, [sp]
0044a58a: mov          r2, r7
0044a58c: mov          r0, r6
0044a58e: bl           #0x44a460
0044a592: ldrb         r3, [r5, #2]
0044a594: ldr          r2, [sp, #0x38]
0044a596: orr.w        r7, r0, r8
0044a59a: add.w        r8, sb, r3, lsl #2
0044a59e: ldrh         r1, [r8, #-0x4]
0044a5a2: cmp.w        sb, #0
0044a5a6: strh.w       sl, [r2]
0044a5aa: it           eq
0044a5ac: moveq        r0, r4
0044a5ae: beq          #0x44a5ba
0044a5b0: str          r2, [sp]
0044a5b2: mov          r2, sb
0044a5b4: mov          r0, r6
0044a5b6: bl           #0x44a460
0044a5ba: ldrb         r2, [r5, #3]
0044a5bc: orrs         r7, r0
0044a5be: cmp.w        r8, #0
0044a5c2: add.w        r3, r8, r2, lsl #2
0044a5c6: ldrh         r1, [r3, #-0x4]
0044a5ca: ldr          r3, [sp, #0x3c]
0044a5cc: strh.w       sl, [r3]
0044a5d0: bne          #0x44a5da
0044a5d2: orr.w        r0, r4, r7
0044a5d6: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
0044a5da: str          r3, [sp]
0044a5dc: mov          r3, r2
0044a5de: mov          r2, r8
0044a5e0: mov          r0, r6
0044a5e2: bl           #0x44a460
0044a5e6: orrs         r0, r7
0044a5e8: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
