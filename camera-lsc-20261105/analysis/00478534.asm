00478534: push.w       {r4, r5, r6, r7, r8, fp, lr}
00478538: add.w        fp, sp, #0x14
0047853c: vpush        {d8, d9, d10, d11, d12, d13}
00478540: bl           #0x4018dc
00478544: sub          sp, #0x70
00478546: mov          r0, r1
00478548: ldr          r3, [r0, #4]
0047854a: ldr          r2, [pc, #0x3b8] ; literal 0x10500016
0047854c: ldr          r1, [pc, #0x3b0] ; literal 0x10400002
0047854e: orr          r3, r3, #1
00478552: str          r3, [r0, #4]
00478554: mov.w        r3, #0x268
00478558: bl           #0x46bcb4
0047855c: mov          r4, r0
0047855e: cbnz         r4, #0x478572
00478560: mvn          r0, #0x106
00478564: add          sp, #0x70
00478566: bl           #0x4018f4
0047856a: vpop         {d8, d9, d10, d11, d12, d13}
0047856e: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00478572: movs         r2, #0
00478574: movs         r1, #0
00478576: mov          r8, r1
00478578: strd         r2, r1, [sp, #0x64]
0047857c: movs         r3, #0
0047857e: add          r1, sp, #0x60
00478580: movs         r2, #0xc
00478582: add.w        r0, r4, #8
00478586: str.w        r8, [r4]
0047858a: strb.w       r8, [r4, #4]
0047858e: strb.w       r8, [r4, #5]
00478592: str          r3, [sp, #0x60]
00478594: bl           #0x4010e0
00478598: vldr         s27, [pc, #0x360]
0047859c: vldr         s22, [pc, #0x358]
004785a0: vldr         s24, [pc, #0x350]
004785a4: vldr         s25, [pc, #0x348]
004785a8: vldr         s26, [pc, #0x340]
004785ac: vldr         s19, [pc, #0x338]
004785b0: vldr         s21, [pc, #0x330]
004785b4: vldr         s23, [pc, #0x328]
004785b8: vldr         s16, [pc, #0x320]
004785bc: vldr         s17, [pc, #0x318]
004785c0: vldr         s18, [pc, #0x310]
004785c4: vldr         s20, [pc, #0x308]
004785c8: mov          r1, sp
004785ca: add.w        r0, r4, #0x14
004785ce: movs         r2, #0x40
004785d0: vstr         s27, [sp]
004785d4: vstr         s27, [sp, #4]
004785d8: vstr         s27, [sp, #8]
004785dc: vstr         s27, [sp, #0xc]
004785e0: vstr         s22, [sp, #0x10]
004785e4: vstr         s24, [sp, #0x14]
004785e8: vstr         s25, [sp, #0x18]
004785ec: vstr         s26, [sp, #0x1c]
004785f0: vstr         s19, [sp, #0x20]
004785f4: vstr         s21, [sp, #0x24]
004785f8: vstr         s26, [sp, #0x28]
004785fc: vstr         s23, [sp, #0x2c]
00478600: vstr         s16, [sp, #0x30]
00478604: vstr         s17, [sp, #0x34]
00478608: vstr         s18, [sp, #0x38]
0047860c: vstr         s20, [sp, #0x3c]
00478610: bl           #0x4010e0
00478614: mov          r1, sp
00478616: movs         r2, #0x40
00478618: add.w        r0, r4, #0x54
0047861c: vstr         s27, [sp]
00478620: vstr         s22, [sp, #4]
00478624: vstr         s19, [sp, #8]
00478628: vstr         s16, [sp, #0xc]
0047862c: vstr         s27, [sp, #0x10]
00478630: vstr         s24, [sp, #0x14]
00478634: vstr         s21, [sp, #0x18]
00478638: vstr         s17, [sp, #0x1c]
0047863c: vstr         s27, [sp, #0x20]
00478640: vstr         s25, [sp, #0x24]
00478644: vstr         s26, [sp, #0x28]
00478648: vstr         s18, [sp, #0x2c]
0047864c: vstr         s27, [sp, #0x30]
00478650: vstr         s26, [sp, #0x34]
00478654: vstr         s23, [sp, #0x38]
00478658: vstr         s20, [sp, #0x3c]
0047865c: bl           #0x4010e0
00478660: vldr         s19, [pc, #0x268]
00478664: vldr         s18, [pc, #0x260]
00478668: vldr         s17, [pc, #0x258]
0047866c: vstr         s27, [sp]
00478670: vstr         s19, [sp, #8]
00478674: vstr         s19, [sp, #0xc]
00478678: vstr         s19, [sp, #0x14]
0047867c: vstr         s18, [sp, #0x18]
00478680: vstr         s18, [sp, #0x1c]
00478684: vstr         s19, [sp, #0x20]
00478688: vstr         s18, [sp, #0x24]
0047868c: vstr         s17, [sp, #0x2c]
00478690: vstr         s27, [sp, #4]
00478694: vstr         s27, [sp, #0x10]
00478698: vstr         s27, [sp, #0x28]
0047869c: vldr         s16, [pc, #0x220]
004786a0: mov          r1, sp
004786a2: add.w        r0, r4, #0x94
004786a6: movs         r2, #0x40
004786a8: vstr         s16, [sp, #0x3c]
004786ac: vstr         s19, [sp, #0x30]
004786b0: vstr         s18, [sp, #0x34]
004786b4: vstr         s17, [sp, #0x38]
004786b8: bl           #0x4010e0
004786bc: mov          r1, sp
004786be: add.w        r0, r4, #0xd4
004786c2: movs         r2, #0x40
004786c4: vstr         s27, [sp]
004786c8: vstr         s27, [sp, #4]
004786cc: vstr         s19, [sp, #8]
004786d0: vstr         s19, [sp, #0xc]
004786d4: vstr         s27, [sp, #0x10]
004786d8: vstr         s19, [sp, #0x14]
004786dc: vstr         s18, [sp, #0x18]
004786e0: vstr         s18, [sp, #0x1c]
004786e4: vstr         s19, [sp, #0x20]
004786e8: vstr         s18, [sp, #0x24]
004786ec: vstr         s27, [sp, #0x28]
004786f0: vstr         s17, [sp, #0x2c]
004786f4: vstr         s19, [sp, #0x30]
004786f8: vstr         s18, [sp, #0x34]
004786fc: vstr         s17, [sp, #0x38]
00478700: vstr         s16, [sp, #0x3c]
00478704: bl           #0x4010e0
00478708: vldr         s16, [pc, #0x1b0]
0047870c: mov          r1, sp
0047870e: add.w        r0, r4, #0x114
00478712: movs         r2, #0x40
00478714: vstr         s16, [sp, #0x3c]
00478718: vstr         s27, [sp]
0047871c: vstr         s27, [sp, #4]
00478720: vstr         s27, [sp, #8]
00478724: vstr         s27, [sp, #0xc]
00478728: vstr         s27, [sp, #0x10]
0047872c: vstr         s27, [sp, #0x14]
00478730: vstr         s27, [sp, #0x18]
00478734: vstr         s27, [sp, #0x1c]
00478738: vstr         s27, [sp, #0x20]
0047873c: vstr         s27, [sp, #0x24]
00478740: vstr         s27, [sp, #0x28]
00478744: vstr         s27, [sp, #0x2c]
00478748: vstr         s27, [sp, #0x30]
0047874c: vstr         s27, [sp, #0x34]
00478750: vstr         s27, [sp, #0x38]
00478754: bl           #0x4010e0
00478758: mov          r1, sp
0047875a: movs         r2, #0x60
0047875c: add.w        r0, r4, #0x154
00478760: vstr         s27, [sp]
00478764: vstr         s27, [sp, #4]
00478768: vstr         s27, [sp, #8]
0047876c: vstr         s27, [sp, #0xc]
00478770: vstr         s27, [sp, #0x10]
00478774: vstr         s27, [sp, #0x14]
00478778: vstr         s27, [sp, #0x18]
0047877c: vstr         s27, [sp, #0x1c]
00478780: vstr         s27, [sp, #0x20]
00478784: vstr         s27, [sp, #0x24]
00478788: vstr         s27, [sp, #0x28]
0047878c: vstr         s27, [sp, #0x2c]
00478790: vstr         s27, [sp, #0x30]
00478794: vstr         s27, [sp, #0x34]
00478798: vstr         s27, [sp, #0x38]
0047879c: vstr         s27, [sp, #0x3c]
004787a0: vstr         s27, [sp, #0x40]
004787a4: vstr         s27, [sp, #0x44]
004787a8: vstr         s27, [sp, #0x48]
004787ac: vstr         s27, [sp, #0x4c]
004787b0: vstr         s27, [sp, #0x50]
004787b4: vstr         s27, [sp, #0x54]
004787b8: vstr         s27, [sp, #0x58]
004787bc: vstr         s27, [sp, #0x5c]
004787c0: bl           #0x4010e0
004787c4: vstr         s27, [sp]
004787c8: vstr         s27, [sp, #4]
004787cc: vstr         s27, [sp, #8]
004787d0: mov          r1, sp
004787d2: add.w        r0, r4, #0x1b4
004787d6: movs         r2, #0x60
004787d8: vstr         s27, [sp, #0xc]
004787dc: vstr         s27, [sp, #0x10]
004787e0: vstr         s27, [sp, #0x14]
004787e4: vstr         s27, [sp, #0x18]
004787e8: vstr         s27, [sp, #0x1c]
004787ec: vstr         s27, [sp, #0x20]
004787f0: vstr         s27, [sp, #0x24]
004787f4: vstr         s27, [sp, #0x28]
004787f8: vstr         s27, [sp, #0x2c]
004787fc: vstr         s27, [sp, #0x30]
00478800: vstr         s27, [sp, #0x34]
00478804: vstr         s27, [sp, #0x38]
00478808: vstr         s27, [sp, #0x3c]
0047880c: vstr         s27, [sp, #0x40]
00478810: vstr         s27, [sp, #0x44]
00478814: vstr         s27, [sp, #0x48]
00478818: vstr         s27, [sp, #0x4c]
0047881c: vstr         s27, [sp, #0x50]
00478820: vstr         s27, [sp, #0x54]
00478824: vstr         s27, [sp, #0x58]
00478828: vstr         s27, [sp, #0x5c]
0047882c: bl           #0x4010e0
00478830: vldr         s0, [pc, #0x84]
00478834: vldr         s1, [pc, #0x7c]
00478838: vldr         s2, [pc, #0x74]
0047883c: movs         r3, #0x42
0047883e: movs         r5, #6
00478840: movs         r6, #0xe
00478842: mvn          r7, #0xd
00478846: mov          r1, sp
00478848: add.w        r0, r4, #0x238
0047884c: movs         r2, #0x30
0047884e: vstr         s0, [sp, #4]
00478852: vstr         s1, [sp, #8]
00478856: vstr         s2, [r4, #0x218]
0047885a: vstr         s2, [r4, #0x220]
0047885e: str.w        r8, [r4, #0x214]
00478862: str.w        r3, [r4, #0x21c]
00478866: strd         r5, r6, [r4, #0x224]
0047886a: strd         r7, r6, [r4, #0x22c]
0047886e: str.w        r7, [r4, #0x234]
00478872: vstr         s27, [sp]
00478876: vstr         s16, [sp, #0xc]
0047887a: vstr         s16, [sp, #0x10]
0047887e: vstr         s16, [sp, #0x14]
00478882: vstr         s16, [sp, #0x18]
00478886: vstr         s16, [sp, #0x1c]
0047888a: vstr         s16, [sp, #0x20]
0047888e: vstr         s16, [sp, #0x24]
00478892: vstr         s16, [sp, #0x28]
00478896: vstr         s16, [sp, #0x2c]
0047889a: bl           #0x4010e0
0047889e: movs         r0, #0
004788a0: add          sp, #0x70
004788a2: bl           #0x4018f4
004788a6: vpop         {d8, d9, d10, d11, d12, d13}
004788aa: pop.w        {r4, r5, r6, r7, r8, fp, pc}
