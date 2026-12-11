004887a0: push.w       {r4, r5, r6, r7, fp, lr}
004887a4: add.w        fp, sp, #0x10
004887a8: mov          r7, r2
004887aa: mov          r6, r1
004887ac: mov          r5, r0
004887ae: bl           #0x4ad0b4
004887b2: mov          r4, r0
004887b4: str          r4, [r5, #8]
004887b6: cbz          r4, #0x4887ea
004887b8: ldrb.w       r3, [r6, #0x5fc]
004887bc: cbz          r3, #0x4887c4
004887be: strh.w       r3, [r5, #0x8c]
004887c2: b            #0x4887cc
004887c4: mov.w        r3, #0x100
004887c8: strh.w       r3, [r5, #0x8c]
004887cc: movw         r0, #0x3f4
004887d0: movt         r0, #0x58
004887d4: str          r6, [r5, #0xc]
004887d6: ldr.w        r1, [r4, #0x2d8]
004887da: bl           #0x442b80
004887de: ldr          r2, [r5, #0xc]
004887e0: ldr.w        r1, [r4, #0x2d8]
004887e4: mov          r0, r5
004887e6: bl           #0x488a0c
004887ea: add.w        r0, r5, #0xc4
004887ee: bl           #0x4883d4
004887f2: mov          r4, r0
004887f4: add.w        r0, r5, #0xd0
004887f8: bl           #0x488470
004887fc: orrs         r4, r0
004887fe: str.w        r7, [r5, #0x11c]
00488802: bl           #0x48af1c
00488806: str.w        r0, [r5, #0x100]
0048880a: cbnz         r0, #0x488810
0048880c: mvn          r4, #0x102
00488810: movs         r0, #0xa
00488812: bl           #0x48afe0
00488816: str.w        r0, [r5, #0x104]
0048881a: cbnz         r0, #0x488820
0048881c: mvn          r4, #0x102
00488820: movs         r0, #0xa
00488822: bl           #0x48afe0
00488826: str.w        r0, [r5, #0x108]
0048882a: cbnz         r0, #0x488830
0048882c: mvn          r4, #0x102
00488830: movs         r0, #0xa
00488832: bl           #0x48afe0
00488836: str.w        r0, [r5, #0x10c]
0048883a: cbnz         r0, #0x488840
0048883c: mvn          r4, #0x102
00488840: movs         r0, #0xa
00488842: bl           #0x48afe0
00488846: str.w        r0, [r5, #0x110]
0048884a: cbnz         r0, #0x488850
0048884c: mvn          r4, #0x102
00488850: movs         r0, #0xa
00488852: bl           #0x48afe0
00488856: str.w        r0, [r5, #0x114]
0048885a: cbnz         r0, #0x488860
0048885c: mvn          r4, #0x102
00488860: movs         r0, #0xa
00488862: bl           #0x48afe0
00488866: str.w        r0, [r5, #0x118]
0048886a: cbnz         r0, #0x488874
0048886c: mvn          r0, #0x102
00488870: pop.w        {r4, r5, r6, r7, fp, pc}
00488874: mov          r0, r4
00488876: pop.w        {r4, r5, r6, r7, fp, pc}
