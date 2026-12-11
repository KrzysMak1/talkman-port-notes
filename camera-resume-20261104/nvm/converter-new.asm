00482848: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0048284c: add.w        fp, sp, #0x20
00482850: ldr.w        r8, [sp, #0x28]
00482854: mov          r5, r3
00482856: mov          r7, r0
00482858: movw         r0, #0xe2e0
0048285c: movt         r0, #0x57
00482860: mov          r3, r2
00482862: mov          r6, r2
00482864: mov          r2, r1
00482866: mov          sb, r1
00482868: mov          r1, r7
0048286a: str.w        r8, [sp, #4]
0048286e: str          r5, [sp]
00482870: bl           #0x442b80
00482874: movw         r4, #0x2030
00482878: movt         r4, #0x5a
0048287c: ldr          r2, [pc, #0x78]
0048287e: movw         r1, #0x604
00482882: ldr          r4, [r4]
00482884: mov.w        r0, #0x200
00482888: blx          r4
0048288a: mov          r4, r0
0048288c: cbz          r4, #0x4828e0
0048288e: movw         r3, #0xa0a4
00482892: movt         r3, #0x5e
00482896: adds         r0, r4, #4
00482898: str          r3, [r4]
0048289a: bl           #0x4abaf0
0048289e: movw         r0, #0xe350
004828a2: movt         r0, #0x57
004828a6: mov          r3, r5
004828a8: mov          r2, r6
004828aa: mov          r1, r7
004828ac: str.w        r8, [sp]
004828b0: bl           #0x442b80
004828b4: adds         r0, r4, #4
004828b6: mov          r3, r6
004828b8: mov          r2, sb
004828ba: str          r5, [sp, #4]
004828bc: str.w        r8, [sp]
004828c0: bl           #0x482930
004828c4: cbz          r0, #0x4828e2
004828c6: ldr          r3, [r4]
004828c8: movs         r1, #0
004828ca: mov          r0, r4
004828cc: ldr          r3, [r3]
004828ce: blx          r3
004828d0: movw         r3, #0x2148
004828d4: movt         r3, #0x5a
004828d8: ldr          r1, [pc, #0x1c]
004828da: mov          r0, r4
004828dc: ldr          r3, [r3]
004828de: blx          r3
004828e0: movs         r4, #0
004828e2: movw         r0, #0xe328
004828e6: movt         r0, #0x57
004828ea: mov          r1, r4
004828ec: bl           #0x442b80
004828f0: mov          r0, r4
004828f2: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
004828f6: trap         
004828f8: ldr          r6, [r1, #0x14]
004828fa: strb         r0, [r6, #0xd]
004828fc: push.w       {r4, r5, fp, lr}
00482900: add.w        fp, sp, #8
00482904: movw         r3, #0xa0a4
00482908: movt         r3, #0x5e
0048290c: mov          r5, r0
0048290e: adds         r0, r5, #4
00482910: str          r3, [r5]
00482912: mov          r4, r1
00482914: bl           #0x4abc90