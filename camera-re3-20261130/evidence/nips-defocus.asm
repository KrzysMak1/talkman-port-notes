004546a8: push.w   {r3, r4, r5, r6, fp, lr}
004546ac: add.w    fp, sp, #0x10
004546b0: mov      r6, r1
004546b2: ldr      r3, [r6]
004546b4: mov      r5, r0
004546b6: ldr      r2, [r5, #4]
004546b8: ldr      r3, [r3, #0x1c]
004546ba: movw     r1, #0xa50c
004546be: movt     r1, #0x57 ; =0057a50c 'iNumBlocksHorizontal'
004546c2: mov      r0, r6
004546c4: blx      r3
004546c6: ldr      r3, [r6]
004546c8: ldr      r2, [r5, #8]
004546ca: movw     r1, #0xa524
004546ce: movt     r1, #0x57 ; =0057a524 'iNumBlocksVertical'
004546d2: ldr      r3, [r3, #0x1c]
004546d4: mov      r0, r6
004546d6: blx      r3
004546d8: ldr      r4, [r6]
004546da: ldrd     r3, r2, [r5, #0x10]
004546de: movw     r1, #0xa538
004546e2: movt     r1, #0x57 ; =0057a538 'iDefocusVectors.iData'
004546e6: ldr      r4, [r4, #0x4c]
004546e8: mov      r0, r6
004546ea: blx      r4
004546ec: ldr      r4, [r6]
004546ee: ldrd     r3, r2, [r5, #0x1c]
004546f2: movw     r1, #0xa550
004546f6: movt     r1, #0x57 ; =0057a550 'iConfidenceLevels.iData'
004546fa: ldr      r4, [r4, #0x60]
004546fc: mov      r0, r6
004546fe: blx      r4
00454700: pop.w    {r3, r4, r5, r6, fp, pc}
00454704: push.w   {r3, r4, fp, lr}
00454708: add.w    fp, sp, #8
0045470c: mov      r4, r0
0045470e: ldr      r3, [r4, #8]
00454710: movs     r0, #0x24
00454712: movs     r2, #0
00454714: movs     r1, #0
00454716: cmp      r3, #0
00454718: ldr      r3, [r4, #0xc]
0045471a: it       ne
0045471c: movne    r1, #1
0045471e: cmp      r3, #0
00454720: ldr      r3, [r4, #0x10]
00454722: it       ne
00454724: addne    r1, r1, #1
00454726: cmp      r3, #0
00454728: ldr      r3, [r4, #0x14]
0045472a: it       ne
0045472c: addne    r1, r1, #1
0045472e: cmp      r3, #0
00454730: ldr      r3, [r4, #0x18]
00454732: it       ne
00454734: addne    r1, r1, #1
00454736: cmp      r3, #0
00454738: ldr      r3, [r4, #0x1c]
0045473a: it       ne
0045473c: addne    r1, r1, #1
0045473e: cmp      r3, #0
00454740: ldr      r3, [r4, #4]
00454742: it       ne
00454744: addne    r1, r1, #1
00454746: cbz      r3, #0x454750
00454748: cmp      r3, #1
0045474a: beq      #0x454750
0045474c: udf      #0xfc
0045474e: b        #0x454760
00454750: ldrsh.w  r3, [r4, #0x24]
00454754: ldrsh.w  r2, [r4, #0x26]
00454758: mul      r3, r2, r3
0045475c: mul      r2, r3, r1
00454760: ldr      r3, [r4, #0x20]
00454762: cmp      r3, #1
00454764: beq      #0x45477c
00454766: cmp      r3, #4
00454768: beq      #0x454774
0045476a: cmp      r3, #5
0045476c: beq      #0x454774
0045476e: udf      #0xfc
00454770: pop.w    {r3, r4, fp, pc}
00454774: add.w    r0, r2, #0x24
00454778: pop.w    {r3, r4, fp, pc}
0045477c: ldrsh.w  r2, [r4, #0x26]
00454780: ldrsh.w  r3, [r4, #0x24]
00454784: mul      r2, r2, r3
00454788: ldr      r3, [r4, #8]
0045478a: cbz      r3, #0x454790
0045478c: add.w    r0, r2, #0x24
00454790: ldr      r1, [r4, #4]
00454792: cbnz     r1, #0x45479a
00454794: ldr      r3, [r4, #0xc]
00454796: cbz      r3, #0x45479a
00454798: add      r0, r2
0045479a: ldr      r3, [r4, #0x18]
0045479c: cbz      r3, #0x4547a0
0045479e: add      r0, r2
004547a0: cmp      r1, #1
004547a2: bne      #0x4547b0
004547a4: ldr      r3, [r4, #0x10]
004547a6: cbz      r3, #0x4547aa
004547a8: add      r0, r2
004547aa: ldr      r3, [r4, #0x14]
004547ac: cbz      r3, #0x4547b0
004547ae: add      r0, r2
004547b0: ldr      r3, [r4, #0x1c]
004547b2: cbz      r3, #0x4547b6
004547b4: add      r0, r2
004547b6: pop.w    {r3, r4, fp, pc}
004547ba: movs     r0, r0
004547bc: push.w   {r4, r5, r6, r7, fp, lr}
004547c0: add.w    fp, sp, #0x10
004547c4: mov      r5, r1
004547c6: ldr      r3, [r5]
