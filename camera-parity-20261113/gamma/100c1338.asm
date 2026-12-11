100c1338: push.w       {r4, r5, r6, r7, fp, lr}
100c133c: add.w        fp, sp, #0x10
100c1340: sub          sp, #0x20
100c1342: mov          r7, r0
100c1344: mov          r4, r1
100c1346: ldr          r1, [r7, #4]
100c1348: mov          r6, r3
100c134a: mov          r5, r2
100c134c: mov          r0, r1
100c134e: ldr          r1, [r1]
100c1350: ldr.w        r1, [r1, #0x138]
100c1354: blx          r1
100c1356: movs         r3, #0
100c1358: cmp          r6, #0
100c135a: it           ne
100c135c: movne        r2, #1
100c135e: it           eq
100c1360: moveq        r2, #0
100c1362: strb.w       r2, [sp, #9]
100c1366: str          r0, [sp, #0xc]
100c1368: str          r3, [sp, #0x18]
100c136a: cmp          r4, #0
100c136c: beq.w        #0x100c14ba
100c1370: add.w        r3, r0, #0x20
100c1374: cmp          r5, r3
100c1376: blo.w        #0x100c14ba
100c137a: movw         r3, #0x60bc
100c137e: movt         r3, #0x1024
100c1382: movw         r1, #0x7ac
100c1386: movt         r1, #0x102d
100c138a: movs         r2, #4
100c138c: ldr          r3, [r3]
100c138e: mov          r0, r4
100c1390: blx          r3
100c1392: mov.w        r3, #0x10000
100c1396: adds         r3, r3, #2
100c1398: str          r3, [sp, #0x14]
100c139a: movw         r3, #0x60bc
100c139e: movt         r3, #0x1024
100c13a2: movs         r2, #4
100c13a4: add          r1, sp, #0x14
100c13a6: ldr          r3, [r3]
100c13a8: adds         r0, r4, #4
100c13aa: blx          r3
100c13ac: movw         r3, #0x60bc
100c13b0: movt         r3, #0x1024
100c13b4: movs         r2, #4
100c13b6: add          r1, sp, #0xc
100c13b8: ldr          r3, [r3]
100c13ba: add.w        r0, r4, #8
100c13be: blx          r3
100c13c0: movw         r3, #0x60bc
100c13c4: movt         r3, #0x1024
100c13c8: movs         r2, #4
100c13ca: add          r1, sp, #0x18
100c13cc: ldr          r3, [r3]
100c13ce: add.w        r0, r4, #0xc
100c13d2: blx          r3
100c13d4: movw         r3, #0x60bc
100c13d8: movt         r3, #0x1024
100c13dc: movs         r2, #1
100c13de: add.w        r1, sp, #9
100c13e2: ldr          r3, [r3]
100c13e4: add.w        r0, r4, #0x10
100c13e8: blx          r3
100c13ea: movs         r3, #0
100c13ec: strb.w       r3, [sp, #8]
100c13f0: str          r3, [sp, #0x10]
100c13f2: movw         r3, #0x60bc
100c13f6: movt         r3, #0x1024
100c13fa: movw         r1, #0x7b94
100c13fe: movt         r1, #0x102d
100c1402: movs         r2, #1
100c1404: ldr          r3, [r3]
100c1406: add.w        r0, r4, #0x11
100c140a: blx          r3
100c140c: cbz          r6, #0x100c141a
100c140e: bl           #0x100c99fc
100c1412: ldr          r3, [pc, #0xb4] ; 0xc7bf28a9
100c1414: strb.w       r0, [sp, #8]
100c1418: str          r3, [sp, #0x10]
100c141a: movw         r3, #0x60bc
100c141e: movt         r3, #0x1024
100c1422: movs         r2, #1
100c1424: add          r1, sp, #8
100c1426: ldr          r3, [r3]
100c1428: add.w        r0, r4, #0x12
100c142c: blx          r3
100c142e: movw         r3, #0x60bc
100c1432: movt         r3, #0x1024
100c1436: movs         r2, #4
100c1438: add          r1, sp, #0x10
100c143a: ldr          r3, [r3]
100c143c: add.w        r0, r4, #0x13
100c1440: blx          r3
100c1442: movs         r3, #0
100c1444: str.w        r3, [r4, #0x17]
100c1448: str.w        r3, [r4, #0x1b]
100c144c: strb         r3, [r4, #0x1f]
100c144e: ldr          r3, [r7, #4]
100c1450: ldr          r2, [sp, #0xc]
100c1452: add.w        r1, r4, #0x20
100c1456: mov          r0, r3
100c1458: ldr          r3, [r3]
100c145a: ldr.w        r3, [r3, #0x128]
100c145e: blx          r3
100c1460: mov          r7, r0
100c1462: cbz          r7, #0x100c1476
100c1464: mov          r2, r5
100c1466: movs         r1, #0
100c1468: mov          r0, r4
100c146a: bl           #0x102453f8
100c146e: mov          r0, r7
100c1470: add          sp, #0x20
100c1472: pop.w        {r4, r5, r6, r7, fp, pc}
100c1476: ldrb.w       r3, [sp, #0x38]
100c147a: cbz          r3, #0x100c1488
100c147c: ldr          r1, [sp, #0xc]
100c147e: add.w        r0, r4, #0x20
100c1482: bl           #0x100c9c9c
100c1486: str          r0, [r4, #0xc]
100c1488: cbz          r6, #0x100c14b2
100c148a: ldrb.w       r2, [sp, #8]
100c148e: ldr          r1, [sp, #0xc]
100c1490: add.w        r3, r4, #0x13
100c1494: add.w        r0, r4, #0x20
100c1498: bl           #0x100c9a34
100c149c: mov          r6, r0
100c149e: cbz          r6, #0x100c14b2
100c14a0: mov          r2, r5
100c14a2: movs         r1, #0
100c14a4: mov          r0, r4
100c14a6: bl           #0x102453f8
100c14aa: mov          r0, r6
100c14ac: add          sp, #0x20
100c14ae: pop.w        {r4, r5, r6, r7, fp, pc}
100c14b2: movs         r0, #0
100c14b4: add          sp, #0x20
100c14b6: pop.w        {r4, r5, r6, r7, fp, pc}
100c14ba: ldr          r0, [pc, #8] ; 0xfffffefa
100c14bc: add          sp, #0x20
100c14be: pop.w        {r4, r5, r6, r7, fp, pc}
