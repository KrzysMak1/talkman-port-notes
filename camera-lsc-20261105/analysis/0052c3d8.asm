0052c3d8: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0052c3dc: add.w        fp, sp, #0x18
0052c3e0: movs         r7, #0
0052c3e2: mov          r4, r3
0052c3e4: mov          sb, r2
0052c3e6: mov          r8, r1
0052c3e8: cbnz         r1, #0x52c3ee
0052c3ea: movs         r7, #0x1d
0052c3ec: b            #0x52c4d4
0052c3ee: ldr.w        r3, [r0, #0xd8c]
0052c3f2: add.w        r3, r3, #0x8000
0052c3f6: ldr          r2, [r3]
0052c3f8: cmp.w        r2, #0x60000000
0052c3fc: bne          #0x52c43e
0052c3fe: movw         r3, #0x4228
0052c402: add.w        r2, r8, r3
0052c406: mov.w        r3, #0xc00
0052c40a: mov.w        r1, #0x600
0052c40e: mov          r0, sb
0052c410: bl           #0x55ae54
0052c414: movw         r2, #0x5a28
0052c418: add          r2, r8
0052c41a: mov.w        r3, #0xc00
0052c41e: mov.w        r1, #0x600
0052c422: mov          r0, r4
0052c424: bl           #0x55ae54
0052c428: ldr          r0, [sp, #0x20]
0052c42a: movw         r2, #0x4e28
0052c42e: add          r2, r8
0052c430: mov.w        r3, #0xc00
0052c434: mov.w        r1, #0x600
0052c438: bl           #0x55ae54
0052c43c: b            #0x52c4d4
0052c43e: ldr          r3, [pc, #0x9c] ; literal 0x4002000a
0052c440: cmp          r2, r3
0052c442: bne          #0x52c4d2
0052c444: movw         r3, #0x4228
0052c448: add.w        r2, r8, r3
0052c44c: mov          r1, sb
0052c44e: bl           #0x52c308
0052c452: movw         r3, #0x4628
0052c456: mov.w        r6, #0x200
0052c45a: add.w        r2, r8, r3
0052c45e: add.w        r1, sb, r6
0052c462: bl           #0x52c308
0052c466: movw         r3, #0x4a28
0052c46a: mov.w        r5, #0x400
0052c46e: add.w        r2, r8, r3
0052c472: add.w        r1, sb, r5
0052c476: bl           #0x52c308
0052c47a: movw         r3, #0x5a28
0052c47e: add.w        r2, r8, r3
0052c482: mov          r1, r4
0052c484: bl           #0x52c308
0052c488: movw         r3, #0x5e28
0052c48c: add.w        r2, r8, r3
0052c490: adds         r1, r4, r6
0052c492: bl           #0x52c308
0052c496: movw         r3, #0x6228
0052c49a: add.w        r2, r8, r3
0052c49e: adds         r1, r4, r5
0052c4a0: bl           #0x52c308
0052c4a4: ldr          r4, [sp, #0x20]
0052c4a6: movw         r3, #0x4e28
0052c4aa: add.w        r2, r8, r3
0052c4ae: mov          r1, r4
0052c4b0: bl           #0x52c308
0052c4b4: movw         r3, #0x5228
0052c4b8: add.w        r2, r8, r3
0052c4bc: adds         r1, r4, r6
0052c4be: bl           #0x52c308
0052c4c2: movw         r3, #0x5628
0052c4c6: add.w        r2, r8, r3
0052c4ca: adds         r1, r4, r5
0052c4cc: bl           #0x52c308
0052c4d0: b            #0x52c4d4
0052c4d2: movs         r7, #0x14
0052c4d4: mov          r0, r7
0052c4d6: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
