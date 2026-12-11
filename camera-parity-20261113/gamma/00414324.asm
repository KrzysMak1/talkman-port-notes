00414324: push.w       {r4, r5, r6, r7, fp, lr}
00414328: add.w        fp, sp, #0x10
0041432c: bl           #0x4018dc
00414330: sub          sp, #0x34
00414332: mov          r3, r1
00414334: mov          r5, r0
00414336: mov          r0, r3
00414338: ldr          r3, [r3]
0041433a: mov          r4, r2
0041433c: movs         r2, #0
0041433e: ldr          r3, [r3]
00414340: str          r2, [sp, #0x18]
00414342: add          r2, sp, #0x18
00414344: mov.w        r1, #0x1000
00414348: blx          r3
0041434a: ldr          r3, [sp, #0x18]
0041434c: cbnz         r0, #0x414350
0041434e: cbnz         r3, #0x414358
00414350: movs         r6, #0
00414352: cmp          r3, #0
00414354: beq.w        #0x41449a
00414358: movs         r2, #0
0041435a: str          r2, [sp, #8]
0041435c: mov          r0, r3
0041435e: ldr          r3, [r3]
00414360: add          r1, sp, #8
00414362: ldr          r3, [r3, #0x14]
00414364: blx          r3
00414366: cmp          r4, #0xd
00414368: bne          #0x41444a
0041436a: movw         r4, #0x2148
0041436e: ldr          r3, [r5, r4]
00414370: add          r1, sp, #0x20
00414372: mov          r0, r3
00414374: ldr          r3, [r3]
00414376: ldr.w        r3, [r3, #0x340]
0041437a: blx          r3
0041437c: mov          r6, r0
0041437e: cmp          r6, #0
00414380: bne          #0x414442
00414382: ldr          r1, [sp, #8]
00414384: cmp          r1, #0
00414386: beq          #0x414438
00414388: movw         r3, #0x20e4
0041438c: ldr          r3, [r5, r3]
0041438e: ldr          r2, [sp, #0x20]
00414390: mov          r0, r3
00414392: ldr          r3, [r3]
00414394: ldr.w        r3, [r3, #0xf4]
00414398: blx          r3
0041439a: mov          r6, r0
0041439c: cbz          r6, #0x4143a8
0041439e: ldr          r1, [pc, #0x134] ; 0x567fa8 ConfigEmbeddedData() failed with result %d
004143a0: ldr          r0, [pc, #0x12c] ; 0x5e24d4
004143a2: mov          r2, r6
004143a4: bl           #0x426700
004143a8: ldr          r3, [r5, r4]
004143aa: add          r1, sp, #0x10
004143ac: mov          r0, r3
004143ae: ldr          r3, [r3]
004143b0: ldr.w        r3, [r3, #0x228]
004143b4: blx          r3
004143b6: movw         r3, #0x20e8
004143ba: add          r3, r5
004143bc: ldr          r4, [r3, #0x50]
004143be: cbz          r4, #0x4143ce
004143c0: mov          r0, r4
004143c2: ldr          r4, [r4]
004143c4: ldr          r3, [sp, #0x20]
004143c6: ldr          r2, [sp, #8]
004143c8: ldr          r4, [r4, #0x64]
004143ca: ldr          r1, [sp, #0x10]
004143cc: blx          r4
004143ce: ldr          r3, [pc, #0xfc] ; 0x167dc
004143d0: ldr          r5, [r5, r3]
004143d2: cmp          r5, #0
004143d4: beq          #0x41449a
004143d6: ldr          r3, [sp, #0x10]
004143d8: cmp          r3, #2
004143da: beq          #0x41449a
004143dc: ldr          r4, [sp, #0x20]
004143de: ldr          r7, [sp, #8]
004143e0: cbz          r4, #0x414426
004143e2: cbz          r7, #0x414426
004143e4: ldr          r3, [r5, #4]
004143e6: cmp          r4, r3
004143e8: bls          #0x414418
004143ea: ldr          r1, [r5, #8]
004143ec: cbz          r1, #0x4143f4
004143ee: movs         r0, #0
004143f0: bl           #0x426a8c
004143f4: cbz          r4, #0x414400
004143f6: mov          r1, r4
004143f8: movs         r0, #0
004143fa: bl           #0x426a24
004143fe: b            #0x414402
00414400: movs         r0, #0
00414402: str          r0, [r5, #8]
00414404: cbnz         r0, #0x414416
00414406: ldr          r2, [pc, #0xc0] ; 0x571860 ERROR: Memory allocation failed!! aDataLen = %lu
00414408: ldr          r0, [pc, #0xb4] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
0041440a: mov          r3, r4
0041440c: movw         r1, #0x183
00414410: bl           #0x41ffa8
00414414: b            #0x41449a
00414416: str          r4, [r5, #4]
00414418: ldr          r0, [r5, #8]
0041441a: mov          r2, r4
0041441c: mov          r1, r7
0041441e: str          r4, [r5, #0xc]
00414420: bl           #0x4010e0
00414424: b            #0x41449a
00414426: ldr          r2, [pc, #0x9c] ; 0x571824 ERROR: Input params not valid!! aData = %p, aDataLen = %lu
00414428: ldr          r0, [pc, #0x94] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
0041442a: mov          r3, r7
0041442c: mov.w        r1, #0x174
00414430: str          r4, [sp]
00414432: bl           #0x41ffa8
00414436: b            #0x41449a
00414438: ldr          r1, [pc, #0x80] ; 0x567fd4 GetEmbeddedDataInfo() succeeded but pStatsBuffer is NULL
0041443a: ldr          r0, [pc, #0x7c] ; 0x5e326c
0041443c: bl           #0x426700
00414440: b            #0x41449a
00414442: ldr          r1, [pc, #0x70] ; 0x568010 GetEmbeddedDataInfo() failed with result %d
00414444: ldr          r0, [pc, #0x68] ; 0x5e01d0
00414446: mov          r2, r6
00414448: b            #0x414496
0041444a: cmp          r4, #0xe
0041444c: bne          #0x41448e
0041444e: movs         r3, #0
00414450: strd         r3, r3, [sp, #0x10]
00414454: movw         r3, #0x20e4
00414458: ldr          r3, [r5, r3]
0041445a: ldr          r1, [sp, #8]
0041445c: add          r2, sp, #0x10
0041445e: mov          r0, r3
00414460: ldr          r3, [r3]
00414462: ldr.w        r3, [r3, #0xf0]
00414466: blx          r3
00414468: movw         r3, #0x2148
0041446c: ldr          r3, [r5, r3]
0041446e: add          r1, sp, #0x10
00414470: mov          r0, r3
00414472: ldr          r3, [r3]
00414474: ldr.w        r3, [r3, #0x6d8]
00414478: blx          r3
0041447a: movw         r3, #0x20e8
0041447e: adds         r0, r5, r3
00414480: movs         r3, #0
00414482: movs         r2, #0
00414484: movs         r1, #0
00414486: bl           #0x4232d0
0041448a: mov          r6, r0
0041448c: b            #0x41449a
0041448e: ldr          r1, [pc, #0x1c] ; 0x56803c Sensor Meta Type: %d is not supported
00414490: ldr          r0, [pc, #0x14] ; 0x5e23e4
00414492: movs         r6, #0x14
00414494: mov          r2, r4
00414496: bl           #0x426700
0041449a: mov          r0, r6
0041449c: add          sp, #0x34
0041449e: bl           #0x4018f4
004144a2: pop.w        {r4, r5, r6, r7, fp, pc}
