00433374: push.w       {r1, r2, r3, r4, r5, r6, fp, lr}
00433378: add.w        fp, sp, #0x18
0043337c: ldr          r6, [pc, #0x88] ; literal 0x15748
0043337e: mov          r5, r0
00433380: mov          r4, r1
00433382: ldr          r3, [r5, r6]
00433384: add          r1, sp, #4
00433386: mov          r0, r3
00433388: ldr          r3, [r3]
0043338a: ldr.w        r3, [r3, #0x11c]
0043338e: blx          r3
00433390: cbnz         r0, #0x433404
00433392: ldr          r3, [sp, #4]
00433394: cmp          r3, #0
00433396: blt          #0x4333c4
00433398: cmp          r3, #3
0043339a: ble          #0x4333b8
0043339c: cmp          r3, #0xc
0043339e: bne          #0x4333c4
004333a0: movs         r3, #0
004333a2: str          r3, [sp]
004333a4: ldr          r3, [r5, r6]
004333a6: mov          r1, sp
004333a8: mov          r0, r3
004333aa: ldr          r3, [r3]
004333ac: ldr.w        r3, [r3, #0x124]
004333b0: blx          r3
004333b2: cbnz         r0, #0x433404
004333b4: ldr          r3, [sp]
004333b6: b            #0x4333da
004333b8: add.w        r3, r5, #0x4100
004333bc: ldr          r3, [r3]
004333be: movs         r0, #0
004333c0: str          r3, [r4]
004333c2: b            #0x433404
004333c4: subs         r2, r3, #4
004333c6: cmp          r2, #7
004333c8: bhi          #0x433402
004333ca: tbb          [pc, r2]
004333ce: lsrs         r4, r0, #0x20
004333d0: lsrs         r3, r1, #0x18
004333d2: asrs         r6, r1, #4
004333d4: asrs         r4, r2, #0x1c
004333d6: movw         r3, #0x92e
004333da: str          r3, [r4]
004333dc: b            #0x433404
004333de: mov.w        r3, #0xaf0
004333e2: b            #0x4333da
004333e4: mov.w        r3, #0xfa0
004333e8: b            #0x4333da
004333ea: movw         r3, #0x1388
004333ee: b            #0x4333da
004333f0: movw         r3, #0x157c
004333f4: b            #0x4333da
004333f6: movw         r3, #0x1964
004333fa: b            #0x4333da
004333fc: movw         r3, #0x1d4c
00433400: b            #0x4333da
00433402: movs         r0, #0xe
00433404: pop.w        {r1, r2, r3, r4, r5, r6, fp, pc}
