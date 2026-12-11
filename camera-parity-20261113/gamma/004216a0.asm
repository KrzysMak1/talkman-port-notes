004216a0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004216a4: add.w        fp, sp, #0x1c
004216a8: bl           #0x4018dc
004216ac: sub          sp, #0x1a8
004216ae: mov          sl, r3
004216b0: strd         r2, r3, [sp, #0xc]
004216b4: mov          r8, r2
004216b6: mov          r5, r1
004216b8: cbnz         r2, #0x4216be
004216ba: movs         r6, #1
004216bc: b            #0x4216c0
004216be: movs         r6, #0
004216c0: movs         r3, #0
004216c2: str          r3, [sp, #8]
004216c4: add          r3, sp, #0x18
004216c6: movs         r2, #0x13
004216c8: mov.w        sb, #0
004216cc: strd         sb, sb, [r3]
004216d0: strd         sb, sb, [r3, #8]
004216d4: strb.w       sb, [r3, #0x10]
004216d8: subs         r2, r2, #1
004216da: adds         r3, #0x14
004216dc: cmp          r2, #0
004216de: bge          #0x4216cc
004216e0: cbz          r5, #0x421710
004216e2: cmp          r5, #1
004216e4: beq          #0x421704
004216e6: cmp          r5, #2
004216e8: beq          #0x4216f8
004216ea: ldr          r2, [pc, #0x168] ; 0x570bf4 ERROR: No such parameter type, aType = %d
004216ec: ldr          r0, [pc, #0x158] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
004216ee: mov          r3, r5
004216f0: movs         r1, #0x68
004216f2: bl           #0x41ffa8
004216f6: b            #0x421770
004216f8: add          r2, sp, #8
004216fa: add          r1, sp, #0x18
004216fc: mov          r3, r6
004216fe: bl           #0x421e00
00421702: b            #0x42171a
00421704: add          r2, sp, #8
00421706: add          r1, sp, #0x18
00421708: mov          r3, r6
0042170a: bl           #0x421904
0042170e: b            #0x42171a
00421710: add          r2, sp, #8
00421712: add          r1, sp, #0x18
00421714: mov          r3, r6
00421716: bl           #0x421858
0042171a: mov          r4, r0
0042171c: cbz          r4, #0x421730
0042171e: ldr          r2, [pc, #0x130] ; 0x570c50 ERROR: GetData call failed, aType = %d, err = %d, checkOnlySize = %d
00421720: ldr          r0, [pc, #0x124] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
00421722: mov          r3, r5
00421724: movs         r1, #0x6d
00421726: str          r6, [sp, #4]
00421728: str          r4, [sp]
0042172a: bl           #0x41ffa8
0042172e: b            #0x421816
00421730: ldr          r7, [sp, #8]
00421732: movs         r1, #0x2c
00421734: cbz          r7, #0x42174e
00421736: add          r2, sp, #0x18
00421738: mov          r0, r7
0042173a: ldr          r3, [r2, #4]
0042173c: add          r3, r1
0042173e: add.w        r1, r3, #0x2c
00421742: ldr          r3, [r2, #0xc]
00421744: cbz          r3, #0x421748
00421746: adds         r1, r1, #4
00421748: adds         r2, #0x14
0042174a: subs         r0, r0, #1
0042174c: bne          #0x42173a
0042174e: ldr          r3, [sp, #0x1d0]
00421750: cmp.w        r8, #0
00421754: bne          #0x42175e
00421756: cbnz         r3, #0x42175e
00421758: str.w        r1, [sl]
0042175c: b            #0x421814
0042175e: cmp          r1, r3
00421760: bls          #0x421774
00421762: ldr          r2, [pc, #0xe8] ; 0x570c98 ERROR: Buffer too small. Cannot continue! cbTotalDataLen = %lu, aBufferSize = %lu
00421764: ldr          r0, [pc, #0xe0] ; 0x570c20 ..\..\..\..\Lumia\src\CIcarosDmftDriver.cpp
00421766: str          r3, [sp]
00421768: mov          r3, r1
0042176a: movs         r1, #0x84
0042176c: bl           #0x41ffa8
00421770: ldr          r4, [pc, #0xd0] ; 0xfffffefa
00421772: b            #0x421816
00421774: movs         r2, #0x2c
00421776: movs         r1, #0
00421778: mov          r0, r8
0042177a: bl           #0x401040
0042177e: ldr          r0, [pc, #0xc0] ; 0x570cec LumiaInitParams
00421780: add.w        r5, r8, #0x2c
00421784: bl           #0x4252ac
00421788: ldr          r1, [pc, #0xb4] ; 0x570cec LumiaInitParams
0042178a: adds         r2, r0, #1
0042178c: add.w        r0, r8, #4
00421790: bl           #0x4010e0
00421794: movs         r3, #0x2c
00421796: str.w        r3, [r8, #0x28]
0042179a: movs         r3, #1
0042179c: str.w        r3, [r8]
004217a0: mov          sb, r5
004217a2: cbz          r7, #0x421804
004217a4: add          r6, sp, #0x18
004217a6: mov.w        sl, #0x2c
004217aa: mov          r8, r3
004217ac: ldr          r3, [r6, #4]
004217ae: cbz          r3, #0x4217fa
004217b0: movs         r2, #0x2c
004217b2: movs         r1, #0
004217b4: mov          r0, r5
004217b6: bl           #0x401040
004217ba: ldr          r4, [r6, #8]
004217bc: adds         r5, #0x2c
004217be: mov          r0, r4
004217c0: bl           #0x4252ac
004217c4: adds         r2, r0, #1
004217c6: add.w        r0, sb, #4
004217ca: mov          r1, r4
004217cc: bl           #0x4010e0
004217d0: str.w        sl, [sb, #0x28]
004217d4: str.w        r8, [sb]
004217d8: ldr          r3, [r6, #0xc]
004217da: cbz          r3, #0x4217e0
004217dc: str          r3, [r5]
004217de: adds         r5, r5, #4
004217e0: ldr          r1, [r6]
004217e2: cbz          r1, #0x4217ec
004217e4: ldr          r2, [r6, #4]
004217e6: mov          r0, r5
004217e8: bl           #0x4010e0
004217ec: ldr          r3, [r6, #4]
004217ee: add          r5, r3
004217f0: sub.w        r3, r5, sb
004217f4: str.w        r3, [sb, #0x24]
004217f8: mov          sb, r5
004217fa: adds         r6, #0x14
004217fc: subs         r7, r7, #1
004217fe: bne          #0x4217ac
00421800: ldrd         r8, sl, [sp, #0xc]
00421804: sub.w        r3, r5, r8
00421808: str.w        r3, [r8, #0x24]
0042180c: str.w        r3, [sl]
00421810: mov.w        sb, #0
00421814: movs         r4, #0
00421816: add          r5, sp, #0x1a8
00421818: movs         r6, #0x13
0042181a: subs         r5, #0x14
0042181c: ldrb         r3, [r5, #0x10]
0042181e: cmp          r3, #1
00421820: bne          #0x42182a
00421822: ldr          r1, [r5]
00421824: movs         r0, #0
00421826: bl           #0x426a8c
0042182a: subs         r6, r6, #1
0042182c: cmp          r6, #0
0042182e: str.w        sb, [r5]
00421832: bge          #0x42181a
00421834: mov          r0, r4
00421836: add          sp, #0x1a8
00421838: bl           #0x4018f4
0042183c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
