1003d280: movs     r3, #0
1003d282: add.w    r3, lr, r3, lsl #1
1003d286: ldrh     r2, [r3, #2]
1003d288: ldrh     r3, [r3]
1003d28a: cmp      r3, r2
1003d28c: bhs      #0x1003d29a
1003d28e: adds     r3, r4, #1
1003d290: uxth     r4, r3
1003d292: mov      r3, r4
1003d294: cmp      r4, r5
1003d296: blt      #0x1003d282
1003d298: b        #0x1003d29e
1003d29a: mvn      r1, #0
1003d29e: ldrh     r2, [r0, #0x30]
1003d2a0: cmp      r2, #2
1003d2a2: blo      #0x1003d2aa
1003d2a4: ldrh     r3, [r0, #0x32]
1003d2a6: cmp      r3, #2
1003d2a8: bhs      #0x1003d2ae
1003d2aa: mvn      r1, #0
1003d2ae: ldr      r3, [r0, #0x34]
1003d2b0: ldr      r3, [r3]
1003d2b2: cmp      r3, #2
1003d2b4: bhs      #0x1003d2ba
1003d2b6: mvn      r1, #0
1003d2ba: subs     r5, r2, #1
1003d2bc: ldrh     r6, [r0, #0x32]
1003d2be: ldrd     r7, lr, [r0, #0x38]
1003d2c2: movs     r4, #0
1003d2c4: cmp      r5, #0
1003d2c6: ble      #0x1003d2e6
1003d2c8: movs     r3, #0
1003d2ca: add.w    r3, r7, r3, lsl #1
1003d2ce: ldrh     r2, [r3, #2]
1003d2d0: ldrh     r3, [r3]
1003d2d2: cmp      r3, r2
1003d2d4: bhs      #0x1003d2e2
1003d2d6: adds     r3, r4, #1
1003d2d8: uxth     r4, r3
1003d2da: mov      r3, r4
1003d2dc: cmp      r4, r5
1003d2de: blt      #0x1003d2ca
1003d2e0: b        #0x1003d2e6
1003d2e2: mvn      r1, #0
1003d2e6: subs     r5, r6, #1
1003d2e8: movs     r4, #0
1003d2ea: cmp      r5, #0
1003d2ec: ble      #0x1003d30c
1003d2ee: movs     r3, #0
1003d2f0: add.w    r3, lr, r3, lsl #1
1003d2f4: ldrh     r2, [r3, #2]
1003d2f6: ldrh     r3, [r3]
1003d2f8: cmp      r3, r2
1003d2fa: bhs      #0x1003d308
1003d2fc: adds     r3, r4, #1
1003d2fe: uxth     r4, r3
1003d300: mov      r3, r4
1003d302: cmp      r4, r5
1003d304: blt      #0x1003d2f0
1003d306: b        #0x1003d30c
1003d308: mvn      r1, #0
1003d30c: ldr      r3, [r0, #0x40]
1003d30e: cmp.w    r3, #0x900
1003d312: beq      #0x1003d324
1003d314: cmp.w    r3, #0x480
1003d318: beq      #0x1003d324
1003d31a: cmp.w    r3, #0x240
1003d31e: beq      #0x1003d324
1003d320: mvn      r1, #0
1003d324: mov      r0, r1
1003d326: pop.w    {r4, r5, r6, r7, fp, pc}
1003d32a: movs     r0, r0
1003d32c: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1003d330: add.w    fp, sp, #0x1c
1003d334: sub      sp, #0x34
1003d336: mov      r5, r0
1003d338: ldrh     r2, [r5, #0x10]
1003d33a: ldrh     r3, [r5, #0xc]
1003d33c: ldrh     r6, [r5, #0x14]
1003d33e: ldrh     r4, [r5, #0x16]
1003d340: add      r3, r2
1003d342: ldrh     r2, [r5, #0x12]
1003d344: asrs     r7, r3, #1
1003d346: ldrh     r3, [r5, #0xe]
1003d348: ldrd     r0, lr, [r5, #0x20]
1003d34c: sub.w    sl, r6, #1
1003d350: add      r3, r2
1003d352: movs     r2, #0
1003d354: asr.w    r8, r3, #1
1003d358: cmp.w    sl, #0
1003d35c: str      r1, [sp, #0xc]
1003d35e: mov.w    sb, #0
1003d362: ble      #0x1003d384
1003d364: movs     r3, #0
1003d366: add.w    r1, r0, r3, lsl #1
1003d36a: ldrh     r3, [r1]
1003d36c: cmp      r3, r7
1003d36e: bgt      #0x1003d376
1003d370: ldrh     r3, [r1, #2]
1003d372: cmp      r7, r3
1003d374: ble      #0x1003d382
1003d376: adds     r3, r2, #1
1003d378: uxth     r2, r3
1003d37a: mov      r3, r2
1003d37c: cmp      r2, sl
1003d37e: blt      #0x1003d366
1003d380: b        #0x1003d384
1003d382: mov      sb, r2
1003d384: subs     r3, r4, #1
1003d386: movs     r2, #0
1003d388: str      r3, [sp, #8]
1003d38a: cmp      r3, #0
1003d38c: mov.w    sl, #0
1003d390: ble      #0x1003d3b4
1003d392: movs     r3, #0
1003d394: add.w    r1, lr, r3, lsl #1
1003d398: ldrh     r3, [r1]
1003d39a: cmp      r3, r8
1003d39c: bgt      #0x1003d3a4
1003d39e: ldrh     r3, [r1, #2]
1003d3a0: cmp      r8, r3
1003d3a2: ble      #0x1003d3b2
1003d3a4: ldr      r1, [sp, #8]
1003d3a6: adds     r3, r2, #1
1003d3a8: uxth     r2, r3
1003d3aa: mov      r3, r2
1003d3ac: cmp      r2, r1
1003d3ae: blt      #0x1003d394
1003d3b0: b        #0x1003d3b4
1003d3b2: mov      sl, r2
1003d3b4: ldrh.w   r3, [lr]
1003d3b8: cmp      r8, r3
1003d3ba: bge      #0x1003d3da
1003d3bc: ldrh     r3, [r0]
1003d3be: cmp      r7, r3
