004b6318: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b631c: add.w        fp, sp, #0x20
004b6320: ldr          r3, [r1, #0x14]
004b6322: mov          sl, r1
004b6324: mov          sb, r0
004b6326: cbz          r3, #0x4b632c
004b6328: ldr          r3, [r1, #0x10]
004b632a: cbnz         r3, #0x4b6352
004b632c: ldr.w        r3, [sl, #0x1c]
004b6330: cmp          r3, #0
004b6332: beq.w        #0x4b644a
004b6336: ldr.w        r3, [sl, #0x18]
004b633a: cmp          r3, #0
004b633c: beq.w        #0x4b644a
004b6340: ldr.w        r3, [sl, #0x24]
004b6344: cmp          r3, #0
004b6346: beq.w        #0x4b644a
004b634a: ldr.w        r3, [sl, #0x20]
004b634e: cmp          r3, #0
004b6350: beq          #0x4b644a
004b6352: ldr.w        r3, [sb, #4]
004b6356: mov          r0, r3
004b6358: ldr          r3, [r3]
004b635a: ldr          r3, [r3]
004b635c: blx          r3
004b635e: ldrb.w       r3, [sl, #4]
004b6362: cmp          r3, r0
004b6364: bne          #0x4b644a
004b6366: ldr.w        r3, [sl]
004b636a: mov.w        r8, #0
004b636e: movs         r7, #0
004b6370: str.w        r3, [sb, #0x10]
004b6374: ldr.w        r2, [sb, #4]
004b6378: ldr          r3, [r2, #0xc]
004b637a: cmp          r3, #1
004b637c: bhs          #0x4b6380
004b637e: udf          #0xfc
004b6380: ldr          r3, [r2, #0x10]
004b6382: cmp          r7, r3
004b6384: bhs          #0x4b6440
004b6386: movs         r6, #0
004b6388: ldr.w        r2, [sb, #4]
004b638c: ldr          r3, [r2, #0xc]
004b638e: cmp          r3, #2
004b6390: bhs          #0x4b6394
004b6392: udf          #0xfc
004b6394: ldr          r3, [r2, #0x14]
004b6396: cmp          r6, r3
004b6398: bhs          #0x4b643c
004b639a: ldr.w        r3, [sl, #0x14]
004b639e: cmp          r3, #0
004b63a0: bne          #0x4b6434
004b63a2: ldr.w        r2, [sb, #8]
004b63a6: ldr          r3, [r2, #0xc]
004b63a8: cmp          r3, #2
004b63aa: beq          #0x4b63ae
004b63ac: udf          #0xfc
004b63ae: ldr          r3, [r2, #0x10]
004b63b0: cmp          r7, r3
004b63b2: blo          #0x4b63b6
004b63b4: udf          #0xfc
004b63b6: ldr          r3, [r2, #0x14]
004b63b8: cmp          r6, r3
004b63ba: blo          #0x4b63be
004b63bc: udf          #0xfc
004b63be: ldr          r3, [r2, #0x24]
004b63c0: mov          r0, r2
004b63c2: mla          r1, r3, r7, r6
004b63c6: ldr          r3, [r2]
004b63c8: ldr          r2, [r3, #8]
004b63ca: blx          r2
004b63cc: ldr.w        r2, [sl, #0x1c]
004b63d0: ldr.w        r3, [sl, #0x24]
004b63d4: add.w        r2, r2, r8, lsl #3
004b63d8: ldr.w        r4, [r3, r8, lsl #3]
004b63dc: add.w        r1, r3, r8, lsl #3
004b63e0: ldrd         r3, r2, [r2]
004b63e4: ldr          r5, [r1, #4]
004b63e6: adds         r1, r4, r3
004b63e8: adc.w        r3, r5, r2
004b63ec: lsls         r2, r3, #0x18
004b63ee: orr.w        r1, r2, r1, lsr #8
004b63f2: str          r1, [r0]
004b63f4: ldr.w        r2, [sb, #4]
004b63f8: ldr          r3, [r2, #0xc]
004b63fa: cmp          r3, #2
004b63fc: beq          #0x4b6400
004b63fe: udf          #0xfc
004b6400: ldr          r3, [r2, #0x10]
004b6402: cmp          r7, r3
004b6404: blo          #0x4b6408
004b6406: udf          #0xfc
004b6408: ldr          r3, [r2, #0x14]
004b640a: cmp          r6, r3
004b640c: blo          #0x4b6410
004b640e: udf          #0xfc
004b6410: ldr          r3, [r2, #0x24]
004b6412: mov          r0, r2
004b6414: mla          r1, r3, r7, r6
004b6418: ldr          r3, [r2]
004b641a: ldr          r2, [r3, #8]
004b641c: blx          r2
004b641e: ldr.w        r3, [sl, #0x20]
004b6422: ldr.w        r2, [sl, #0x18]
004b6426: ldr.w        r1, [r3, r8, lsl #2]
004b642a: ldr.w        r3, [r2, r8, lsl #2]
004b642e: adds         r2, r1, r3
004b6430: lsrs         r1, r2, #8
004b6432: str          r1, [r0]
004b6434: add.w        r8, r8, #1
004b6438: adds         r6, r6, #1
004b643a: b            #0x4b6388
004b643c: adds         r7, r7, #1
004b643e: b            #0x4b6374
004b6440: movs         r3, #1
004b6442: strb.w       r3, [sb, #0x14]
004b6446: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004b644a: movs         r3, #0
004b644c: strb.w       r3, [sb, #0x14]
004b6450: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
