100216d8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100216dc: add.w        fp, sp, #0x1c
100216e0: sub          sp, #0x1c
100216e2: ldr.w        r3, [r0, #0xcc]
100216e6: mov          r4, r1
100216e8: mov          r6, r2
100216ea: str          r4, [sp, #0x14]
100216ec: mov          r7, r0
100216ee: cbnz         r3, #0x10021726
100216f0: movw         r3, #0xb708
100216f4: movt         r3, #0x100d
100216f8: ldr          r4, [pc, #0x180] ; 0x8007139f
100216fa: movw         r2, #0x4278
100216fe: movt         r2, #0x100d
10021702: str          r3, [sp, #4]
10021704: movw         r3, #0xc2a
10021708: str          r3, [sp]
1002170a: movw         r3, #0x8694
1002170e: movt         r3, #0x100d
10021712: movw         r1, #0xffff
10021716: movs         r0, #2
10021718: str          r4, [sp, #8]
1002171a: bl           #0x10005d0c
1002171e: mov          r0, r4
10021720: add          sp, #0x1c
10021722: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
10021726: ldr          r3, [sp, #0x40]
10021728: movs         r2, #0
1002172a: str          r2, [r6]
1002172c: str          r2, [r3]
1002172e: ldr.w        r3, [r7, #0x434]
10021732: str          r2, [sp, #0x10]
10021734: cmp          r3, #0
10021736: beq          #0x100217ec
10021738: mov          sl, r2
1002173a: mov          r5, r7
1002173c: ldr.w        r3, [r5, #0x320]
10021740: mov.w        sb, #0
10021744: cmp          r3, #0
10021746: beq          #0x100217da
10021748: ldr          r3, [r6]
1002174a: cmp          r3, #0xa
1002174c: bhs.w        #0x10021852
10021750: add.w        r1, r4, r3, lsl #3
10021754: ldr.w        r4, [r7, #0xcc]
10021758: add.w        r3, sl, sb
1002175c: adds         r2, r1, #4
1002175e: mov          r0, r4
10021760: ldr          r4, [r4]
10021762: add.w        r8, r7, r3, lsl #2
10021766: str          r2, [sp]
10021768: ldr          r4, [r4, #0x64]
1002176a: ldr.w        r2, [r8, #0x324]
1002176e: mov          r3, r1
10021770: ldr.w        r1, [r5, #0x31c]
10021774: blx          r4
10021776: mov          r4, r0
10021778: cbnz         r4, #0x100217f4
1002177a: ldr          r3, [r6]
1002177c: ldr          r4, [sp, #0x14]
1002177e: add.w        r2, r4, r3, lsl #3
10021782: ldr          r0, [r2, #4]
10021784: ldr          r2, [sp, #0x40]
10021786: ldr          r1, [r2]
10021788: add          r0, r1
1002178a: add.w        r3, r0, #0x2c
1002178e: str          r3, [r2]
10021790: ldr          r2, [r6]
10021792: ldr.w        r3, [r8, #0x324]
10021796: add.w        r1, r4, r2, lsl #3
1002179a: ldr.w        r2, [r5, #0x31c]
1002179e: ldr          r0, [r1, #4]
100217a0: str          r3, [sp, #8]
100217a2: movw         r3, #0xc41
100217a6: str          r2, [sp, #4]
100217a8: movw         r2, #0xb768
100217ac: movt         r2, #0x100d
100217b0: str          r3, [sp]
100217b2: movw         r3, #0x8694
100217b6: movt         r3, #0x100d
100217ba: str          r0, [sp, #0xc]
100217bc: movw         r1, #0xffff
100217c0: movs         r0, #4
100217c2: bl           #0x10005d0c
100217c6: ldr          r3, [r6]
100217c8: add.w        sb, sb, #1
100217cc: adds         r2, r3, #1
100217ce: str          r2, [r6]
100217d0: ldr.w        r1, [r5, #0x320]
100217d4: cmp          sb, r1
100217d6: blo          #0x10021748
100217d8: ldr          r2, [sp, #0x10]
100217da: ldr.w        r3, [r7, #0x434]
100217de: adds         r2, r2, #1
100217e0: adds         r5, #0x1c
100217e2: cmp          r2, r3
100217e4: str          r2, [sp, #0x10]
100217e6: add.w        sl, sl, #7
100217ea: blo          #0x1002173c
100217ec: movs         r0, #0
100217ee: add          sp, #0x1c
100217f0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100217f4: movw         r2, #0x56b0
100217f8: movt         r2, #0x100d
100217fc: movw         r3, #0x8694
10021800: movt         r3, #0x100d
10021804: movw         r5, #0xc3c
10021808: movw         r1, #0xffff
1002180c: movs         r0, #2
1002180e: str          r4, [sp, #4]
10021810: str          r5, [sp]
10021812: bl           #0x10005d0c
10021816: mov          r0, r4
10021818: bl           #0x100072f8
1002181c: mov          r4, r0
1002181e: cmp          r4, #0
10021820: bge          #0x1002184a
10021822: movw         r2, #0xb708
10021826: movt         r2, #0x100d
1002182a: movw         r3, #0x8694
1002182e: movt         r3, #0x100d
10021832: movw         r1, #0xffff
10021836: str          r2, [sp, #4]
10021838: movw         r2, #0x4278
1002183c: movt         r2, #0x100d
10021840: movs         r0, #2
10021842: str          r4, [sp, #8]
10021844: str          r5, [sp]
10021846: bl           #0x10005d0c
1002184a: mov          r0, r4
1002184c: add          sp, #0x1c
1002184e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
10021852: movw         r3, #0xc34
10021856: movw         r2, #0xb730
1002185a: movt         r2, #0x100d
1002185e: str          r3, [sp]
10021860: movw         r3, #0x8694
10021864: movt         r3, #0x100d
10021868: movw         r1, #0xffff
1002186c: movs         r0, #2
1002186e: bl           #0x10005d0c
10021872: movs         r0, #0
10021874: add          sp, #0x1c
10021876: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
