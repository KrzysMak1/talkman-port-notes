004418bc: push.w       {r4, r5, fp, lr}
004418c0: add.w        fp, sp, #8
004418c4: movw         r4, #0x8768
004418c8: movt         r4, #0x5e
004418cc: mov          r5, r0
004418ce: movw         r3, #0x1930
004418d2: str          r4, [r5, r3]
004418d4: movw         r3, #0x18cc
004418d8: add          r3, r5
004418da: str          r4, [r3, #0x40]
004418dc: str          r4, [r3]
004418de: add.w        r3, r0, #0x18c0
004418e2: str          r4, [r3]
004418e4: movw         r3, #0x1870
004418e8: adds         r0, r5, r3
004418ea: bl           #0x44bd78
004418ee: add.w        r3, r5, #0xc60
004418f2: str.w        r4, [r3, #0xbe4]
004418f6: str.w        r4, [r3, #0xbd0]
004418fa: str.w        r4, [r3, #0xbb8]
004418fe: str.w        r4, [r3, #0xbb4]
00441902: str.w        r4, [r3, #0xbb0]
00441906: str.w        r4, [r3, #0xb78]
0044190a: str.w        r4, [r3, #0xb58]
0044190e: str.w        r4, [r3, #0xb40]
00441912: str.w        r4, [r3, #0x714]
00441916: str.w        r4, [r3, #0x6a8]
0044191a: str.w        r4, [r3, #0x680]
0044191e: str          r4, [r3, #0x60]
00441920: add.w        r0, r5, #0xc10
00441924: str          r4, [r3, #8]
00441926: str          r4, [r3]
00441928: bl           #0x44bd78
0044192c: str.w        r4, [r5, #0xbe4]
00441930: str.w        r4, [r5, #0xbd0]
00441934: str.w        r4, [r5, #0xbb8]
00441938: str.w        r4, [r5, #0xbb4]
0044193c: str.w        r4, [r5, #0xbb0]
00441940: str.w        r4, [r5, #0xb78]
00441944: str.w        r4, [r5, #0xb58]
00441948: str.w        r4, [r5, #0xb40]
0044194c: str.w        r4, [r5, #0x714]
00441950: str.w        r4, [r5, #0x6a8]
00441954: str.w        r4, [r5, #0x680]
00441958: str          r4, [r5, #0x60]
0044195a: str          r4, [r5, #8]
0044195c: str          r4, [r5]
0044195e: pop.w        {r4, r5, fp, pc}
