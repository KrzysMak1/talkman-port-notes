0053144c: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00531450: add.w        fp, sp, #0x28
00531454: mov          r7, r0
00531456: ldr          r3, [r7, #8]
00531458: mov          r8, r1
0053145a: add          r1, sp, #4
0053145c: mov          r0, r3
0053145e: ldr          r3, [r3]
00531460: mov          r4, r2
00531462: ldr.w        r3, [r3, #0x9c]
00531466: blx          r3
00531468: cbz          r0, #0x53146e
0053146a: movs         r6, #0
0053146c: b            #0x531470
0053146e: ldr          r6, [sp, #4]
00531470: ldr          r0, [pc, #0x184]
00531472: ldr          r1, [pc, #0x170]
00531474: mov          r2, r6
00531476: bl           #0x426700
0053147a: ldr          r2, [r7, #4]
0053147c: movs         r1, #0
0053147e: movw         r3, #0x4fd0
00531482: str          r1, [sp]
00531484: ldr          r3, [r2, r3]
00531486: cbz          r3, #0x531498
00531488: mov          r0, r3
0053148a: ldr          r3, [r3]
0053148c: mov          r1, sp
0053148e: ldr.w        r3, [r3, #0x3fc]
00531492: blx          r3
00531494: ldr          r1, [sp]
00531496: b            #0x53149a
00531498: movs         r0, #0x1d
0053149a: cmp          r0, #0
0053149c: bne.w        #0x5315ae
005314a0: ldr          r3, [r1]
005314a2: mov          r0, r1
005314a4: ldr          r3, [r3, #0x14]
005314a6: blx          r3
005314a8: ldr          r5, [r7, #4]
005314aa: ldr          r1, [pc, #0x110]
005314ac: ldr.w        sb, [pc, #0x144]
005314b0: vldr         d0, [pc, #0x138]
005314b4: str          r6, [r5, r1]
005314b6: ldr          r2, [r0, #0x40]
005314b8: adds         r3, r1, #4
005314ba: mov          sl, r0
005314bc: str          r2, [r5, r3]
005314be: ldr          r2, [r0, #0x44]
005314c0: add.w        r3, r1, #8
005314c4: ldr          r0, [pc, #0x120]
005314c6: str          r2, [r5, r3]
005314c8: ldr          r3, [pc, #0x104]
005314ca: movs         r2, #0
005314cc: ldr          r1, [pc, #0x114]
005314ce: str          r2, [r5, r3]
005314d0: ldr          r3, [pc, #0xf8]
005314d2: str.w        r2, [r5, sb]
005314d6: mov          r2, r6
005314d8: add          r3, r5
005314da: vstr         d0, [r3]
005314de: vstr         d0, [r4, #0x28]
005314e2: bl           #0x426700
005314e6: ldr.w        r3, [sl, #0x40]
005314ea: cmp          r6, r3
005314ec: bge          #0x531510
005314ee: ldr          r1, [pc, #0xf0]
005314f0: ldr          r0, [pc, #0xe8]
005314f2: bl           #0x426700
005314f6: movs         r3, #8
005314f8: mov          r2, r4
005314fa: mov          r1, r8
005314fc: mov          r0, r7
005314fe: str          r3, [r4, #0x20]
00531500: bl           #0x532f40
00531504: ldr          r3, [r4]
00531506: str.w        r3, [r5, sb]
0053150a: vldr         d0, [r4, #8]
0053150e: b            #0x531590
00531510: ldr.w        r3, [sl, #0x44]
00531514: cmp          r6, r3
00531516: bge          #0x53156e
00531518: ldr          r1, [pc, #0xbc]
0053151a: ldr          r0, [pc, #0xb8]
0053151c: bl           #0x426700
00531520: movs         r3, #9
00531522: str          r3, [r4, #0x20]
00531524: ldrd         r1, r2, [sl, #0x40]
00531528: mov          r0, r6
0053152a: bl           #0x502d7c
0053152e: mov          r2, r4
00531530: vcvt.f64.f32 d0, s0
00531534: mov          r1, r8
00531536: mov          r0, r7
00531538: vstr         d0, [r4, #0x28]
0053153c: bl           #0x532f40
00531540: cbnz         r0, #0x53154e
00531542: add.w        r2, r4, #0x10
00531546: mov          r1, r8
00531548: mov          r0, r7
0053154a: bl           #0x532f40
0053154e: ldr          r3, [r4]
00531550: ldr          r2, [pc, #0x7c]
00531552: str.w        r3, [r5, sb]
00531556: ldr          r3, [pc, #0x68]
00531558: vldr         d0, [r4, #8]
0053155c: add          r3, r5
0053155e: vstr         d0, [r3]
00531562: ldr          r3, [r4, #0x10]
00531564: str          r3, [r5, r2]
00531566: vldr         d0, [r4, #0x18]
0053156a: ldr          r3, [pc, #0x60]
0053156c: b            #0x531592
0053156e: ldr          r1, [pc, #0x58]
00531570: ldr          r0, [pc, #0x50]
00531572: bl           #0x426700
00531576: movs         r3, #0xa
00531578: add.w        r2, r4, #0x10
0053157c: mov          r1, r8
0053157e: mov          r0, r7
00531580: str          r3, [r4, #0x20]
00531582: bl           #0x532f40
00531586: ldr          r3, [r4, #0x10]
00531588: str.w        r3, [r5, sb]
0053158c: vldr         d0, [r4, #0x18]
00531590: ldr          r3, [pc, #0x2c]
00531592: add          r3, r5
00531594: vstr         d0, [r3]
00531598: ldr          r3, [pc, #0x20]
0053159a: str          r6, [r5, r3]
0053159c: ldr          r2, [r4, #0x20]
0053159e: ldr          r3, [pc, #0x18]
005315a0: str          r2, [r5, r3]
005315a2: ldr          r3, [pc, #0x10]
005315a4: vldr         d0, [r4, #0x28]
005315a8: add          r3, r5
005315aa: vstr         d0, [r3]
005315ae: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
