00444404: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00444408: add.w        fp, sp, #0x18
0044440c: mov          r8, r0
0044440e: bl           #0x43f66c
00444412: movw         r7, #0x8c1c
00444416: movt         r7, #0x5e
0044441a: movw         r6, #0x8c6c
0044441e: movt         r6, #0x5e
00444422: movw         r5, #0x8c58
00444426: movt         r5, #0x5e
0044442a: movw         r4, #0x8c80
0044442e: movt         r4, #0x5e
00444432: mov.w        sb, #0
00444436: str.w        r7, [r8, #0xc10]
0044443a: strb.w       sb, [r8, #0xc14]
0044443e: str.w        sb, [r8, #0xc18]
00444442: str.w        sb, [r8, #0xc1c]
00444446: str.w        sb, [r8, #0xc20]
0044444a: str.w        r6, [r8, #0xc24]
0044444e: str.w        sb, [r8, #0xc28]
00444452: str.w        sb, [r8, #0xc2c]
00444456: str.w        sb, [r8, #0xc30]
0044445a: str.w        sb, [r8, #0xc34]
0044445e: str.w        r5, [r8, #0xc38]
00444462: str.w        sb, [r8, #0xc3c]
00444466: str.w        sb, [r8, #0xc40]
0044446a: str.w        sb, [r8, #0xc44]
0044446e: str.w        sb, [r8, #0xc48]
00444472: add.w        r0, r8, #0xc60
00444476: str.w        r4, [r8, #0xc4c]
0044447a: str.w        sb, [r8, #0xc50]
0044447e: str.w        sb, [r8, #0xc54]
00444482: str.w        sb, [r8, #0xc58]
00444486: str.w        sb, [r8, #0xc5c]
0044448a: bl           #0x43f66c
0044448e: movw         r3, #0x1870
00444492: add          r3, r8
00444494: str          r7, [r3]
00444496: strb.w       sb, [r3, #4]
0044449a: strd         sb, sb, [r3, #8]
0044449e: strd         sb, r6, [r3, #0x10]
004444a2: strd         sb, sb, [r3, #0x18]
004444a6: strd         sb, sb, [r3, #0x20]
004444aa: strd         r5, sb, [r3, #0x28]
004444ae: strd         sb, sb, [r3, #0x30]
004444b2: strd         sb, r4, [r3, #0x38]
004444b6: strd         sb, sb, [r3, #0x40]
004444ba: strd         sb, sb, [r3, #0x48]
004444be: movw         r3, #0x9164
004444c2: movt         r3, #0x5e
004444c6: add.w        r1, r8, #0x18c0
004444ca: strd         r3, sb, [r1]
004444ce: movw         r3, #0x18cc
004444d2: add.w        r0, r8, r3
004444d6: str.w        sb, [r1, #8]
004444da: bl           #0x453d48
004444de: movw         r3, #0x1924
004444e2: add          r3, r8
004444e4: strd         sb, sb, [r1, #0x5c]
004444e8: strd         sb, sb, [r3]
004444ec: movw         r3, #0x1930
004444f0: vldr         s0, [pc, #0xcc]
004444f4: add.w        r2, r8, r3
004444f8: movw         r3, #0x8740
004444fc: movt         r3, #0x5e
00444500: mvn.w        r0, sb
00444504: strb.w       sb, [r1, #0x6c]
00444508: strd         r3, sb, [r2]
0044450c: strh.w       sb, [r2, #0xc]
00444510: strh.w       sb, [r2, #0x10]
00444514: strh.w       sb, [r2, #0x14]
00444518: strh         r0, [r2, #0x18]
0044451a: strb.w       sb, [r2, #0x1a]
0044451e: strb.w       sb, [r2, #0x1b]
00444522: vstr         s0, [r2, #0x1c]
00444526: strb.w       sb, [r2, #0x20]
0044452a: movs         r3, #3
0044452c: strb.w       sb, [r2, #0x21]
00444530: str.w        sb, [r2, #0x24]
00444534: strb.w       r0, [r2, #0x28]
00444538: str          r0, [r2, #0x2c]
0044453a: strb.w       sb, [r2, #0x30]
0044453e: strb.w       sb, [r2, #0x31]
00444542: strb.w       sb, [r2, #0x32]
00444546: str          r0, [r2, #0x34]
00444548: strh         r0, [r2, #0x38]
0044454a: str          r0, [r2, #0x3c]
0044454c: vstr         s0, [r2, #0x40]
00444550: str.w        sb, [r2, #0x44]
00444554: strh.w       sb, [r2, #0x48]
00444558: strd         r0, r0, [r2, #0x4c]
0044455c: str          r0, [r2, #0x54]
0044455e: strd         sb, r3, [r1, #0x268]
00444562: movs         r3, #1
00444564: strb.w       r3, [r1, #0x270]
00444568: strb.w       r3, [r1, #0x278]
0044456c: strb.w       r3, [r1, #0x279]
00444570: strb.w       r3, [r1, #0x27a]
00444574: strb.w       r3, [r1, #0x27b]
00444578: mvn          r3, #0x7f
0044457c: strb.w       r3, [r1, #0x2a9]
00444580: strd         sb, sb, [r1, #0x258]
00444584: strd         sb, sb, [r1, #0x260]
00444588: str.w        r0, [r1, #0x274]
0044458c: strb.w       sb, [r1, #0x2a8]
00444590: strb.w       sb, [r1, #0x2aa]
00444594: vstr         s0, [r1, #0x27c]
00444598: vstr         s0, [r1, #0x280]
0044459c: strd         sb, sb, [r1, #0x284]
004445a0: strd         sb, sb, [r1, #0x28c]
004445a4: strd         sb, sb, [r1, #0x294]
004445a8: strd         sb, sb, [r1, #0x29c]
004445ac: str.w        sb, [r1, #0x2a4]
004445b0: strd         sb, sb, [r1, #0x2ac]
004445b4: strd         sb, sb, [r1, #0x2b4]
004445b8: mov          r0, r8
004445ba: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
