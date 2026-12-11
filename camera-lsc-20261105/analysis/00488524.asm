00488524: push.w       {r3, r4, r5, r6, fp, lr}
00488528: add.w        fp, sp, #0x10
0048852c: movw         r3, #0x2030
00488530: movt         r3, #0x5a
00488534: ldr          r2, [pc, #0x54] ; literal 0x7370694e
00488536: mov          r5, r1
00488538: ldr          r3, [r3]
0048853a: mov          r6, r0
0048853c: mov.w        r1, #0x320
00488540: mov.w        r0, #0x200
00488544: blx          r3
00488546: cbz          r0, #0x488574
00488548: bl           #0x488590
0048854c: mov          r4, r0
0048854e: cbz          r4, #0x488576
00488550: mov          r2, r5
00488552: mov          r1, r6
00488554: bl           #0x4887a0
00488558: cbz          r0, #0x488576
0048855a: ldr          r3, [r4]
0048855c: movs         r1, #0
0048855e: mov          r0, r4
00488560: ldr          r3, [r3]
00488562: blx          r3
00488564: movw         r3, #0x2148
00488568: movt         r3, #0x5a
0048856c: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
0048856e: mov          r0, r4
00488570: ldr          r3, [r3]
00488572: blx          r3
00488574: movs         r4, #0
00488576: movw         r0, #0xe5c4
0048857a: movt         r0, #0x57
0048857e: mov          r1, r4
00488580: bl           #0x442b80
00488584: mov          r0, r4
00488586: pop.w        {r3, r4, r5, r6, fp, pc}
