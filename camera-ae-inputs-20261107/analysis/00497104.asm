00497104: push.w       {r4, r5, r6, r7, fp, lr}
00497108: add.w        fp, sp, #0x10
0049710c: movw         r3, #0xa1ac
00497110: movt         r3, #0x5e
00497114: vldr         s0, [pc, #0x210]
00497118: mov          r4, r0
0049711a: str          r3, [r4]
0049711c: movs         r6, #0
0049711e: vstr         s0, [r0, #0x50]
00497122: vldr         s0, [pc, #0x1fc]
00497126: mov.w        r5, #0x100
0049712a: mvns         r7, r6
0049712c: strd         r5, r5, [r4, #8]
00497130: strd         r5, r6, [r4, #0x10]
00497134: strd         r6, r6, [r4, #0x18]
00497138: strd         r7, r7, [r4, #0x20]
0049713c: strd         r7, r7, [r4, #0x28]
00497140: strd         r7, r5, [r4, #0x30]
00497144: strd         r5, r5, [r4, #0x38]
00497148: strd         r5, r5, [r4, #0x40]
0049714c: strd         r5, r5, [r4, #0x48]
00497150: strd         r6, r6, [r4, #0x54]
00497154: strd         r5, r5, [r4, #0x5c]
00497158: vstr         s0, [r0, #0x68]
0049715c: vstr         s0, [r0, #0x6c]
00497160: vstr         s0, [r0, #0x70]
00497164: vstr         s0, [r0, #0x74]
00497168: strb.w       r7, [r0, #0x64]
0049716c: strb.w       r7, [r0, #0x65]
00497170: strb.w       r6, [r0, #0x78]
00497174: str          r6, [r4, #0x7c]
00497176: strd         r6, r6, [r0, #0x80]
0049717a: strd         r6, r6, [r0, #0x88]
0049717e: strh.w       r7, [r0, #0x90]
00497182: strh.w       r7, [r0, #0x92]
00497186: strd         r6, r6, [r0, #0x94]
0049718a: strd         r6, r6, [r0, #0x9c]
0049718e: strh.w       r7, [r0, #0xa4]
00497192: str.w        r6, [r0, #0xa8]
00497196: strb.w       r6, [r0, #0xac]
0049719a: str.w        r6, [r0, #0xb0]
0049719e: strb.w       r6, [r0, #0xb4]
004971a2: strd         r7, r7, [r0, #0xb8]
004971a6: strh.w       r7, [r0, #0xc0]
004971aa: strh.w       r7, [r0, #0xc2]
004971ae: strb.w       r7, [r0, #0xc4]
004971b2: strb.w       r6, [r0, #0xc5]
004971b6: str.w        r7, [r0, #0xc8]
004971ba: strb.w       r6, [r0, #0xcc]
004971be: strd         r6, r6, [r0, #0xd0]
004971c2: strd         r6, r6, [r0, #0xd8]
004971c6: strh.w       r7, [r0, #0xe0]
004971ca: strh.w       r7, [r0, #0xe2]
004971ce: strd         r6, r6, [r0, #0xe4]
004971d2: strd         r6, r6, [r0, #0xec]
004971d6: strh.w       r7, [r0, #0xf4]
004971da: str.w        r6, [r0, #0xf8]
004971de: strb.w       r6, [r0, #0xfc]
004971e2: str.w        r6, [r0, #0x100]
004971e6: strb.w       r6, [r0, #0x104]
004971ea: strd         r7, r7, [r0, #0x108]
004971ee: strh.w       r7, [r0, #0x110]
004971f2: strh.w       r7, [r0, #0x112]
004971f6: strb.w       r7, [r0, #0x114]
004971fa: strb.w       r6, [r0, #0x115]
004971fe: str.w        r7, [r0, #0x118]
00497202: strb.w       r6, [r0, #0x11c]
00497206: strd         r6, r6, [r0, #0x120]
0049720a: str.w        r6, [r0, #0x128]
0049720e: strb.w       r7, [r0, #0x12c]
00497212: strh.w       r7, [r0, #0x12e]
00497216: strh.w       r7, [r0, #0x130]
0049721a: strh.w       r7, [r0, #0x132]
0049721e: strh.w       r7, [r0, #0x134]
00497222: strh.w       r7, [r0, #0x136]
00497226: strd         r6, r6, [r0, #0x138]
0049722a: strd         r6, r6, [r0, #0x140]
0049722e: strd         r6, r6, [r0, #0x148]
00497232: strd         r6, r6, [r0, #0x150]
00497236: strd         r6, r6, [r0, #0x158]
0049723a: strd         r6, r6, [r0, #0x160]
0049723e: strd         r6, r6, [r0, #0x168]
00497242: strd         r6, r6, [r0, #0x170]
00497246: strd         r6, r6, [r0, #0x178]
0049724a: strd         r7, r7, [r0, #0x180]
0049724e: strh.w       r7, [r0, #0x188]
00497252: strh.w       r7, [r0, #0x18a]
00497256: strh.w       r7, [r0, #0x18c]
0049725a: strb.w       r6, [r0, #0x18e]
0049725e: str.w        r7, [r0, #0x190]
00497262: strb.w       r7, [r0, #0x194]
00497266: strd         r6, r6, [r0, #0x198]
0049726a: str.w        r6, [r0, #0x1a0]
0049726e: add.w        r3, r0, #0x1a4
00497272: strh.w       r7, [r0, #0x1bc]
00497276: strh.w       r7, [r0, #0x1be]
0049727a: strh.w       r7, [r0, #0x1c0]
0049727e: movs         r1, #0
00497280: add.w        r2, r3, #0x18
00497284: strb         r1, [r3], #1
00497288: cmp          r3, r2
0049728a: bne          #0x497284
0049728c: add.w        r0, r4, #0x1c8
00497290: bl           #0x4967f8
00497294: vldr         d0, [pc, #0x88]
00497298: add.w        r0, r4, #0x2e0
0049729c: strd         r6, r6, [r4, #0x2c0]
004972a0: strd         r6, r6, [r4, #0x2c8]
004972a4: vstr         d0, [r4, #0x2d8]
004972a8: strd         r6, r6, [r4, #0x2d0]
004972ac: bl           #0x496a54
004972b0: mov.w        r3, #0x180
004972b4: str.w        r3, [r4, #0x3dc]
004972b8: sub.w        r3, r3, #1
004972bc: strd         r3, r5, [r4, #0x3e0]
004972c0: movs         r3, #0xff
004972c2: str.w        r3, [r4, #0x3e8]
004972c6: mov.w        r3, #0x18000
004972ca: strd         r3, r6, [r4, #0x3ec]
004972ce: strd         r7, r7, [r4, #0x3f4]
004972d2: strd         r6, r6, [r4, #0x3fc]
004972d6: str.w        r6, [r4, #0x404]
004972da: addw         r0, r4, #0x414
004972de: str.w        r6, [r4, #0x408]
004972e2: str.w        r6, [r4, #0x40c]
004972e6: str.w        r6, [r4, #0x410]
004972ea: bl           #0x496b24
004972ee: movw         r3, #0x1bf0
004972f2: str          r7, [r4, r3]
004972f4: adds         r3, r3, #4
004972f6: str          r7, [r4, r3]
004972f8: movw         r3, #0x1bf8
004972fc: str          r7, [r4, r3]
004972fe: adds         r3, r3, #4
00497300: str          r7, [r4, r3]
00497302: add.w        r3, r4, #0x1c00
00497306: strd         r7, r7, [r3]
0049730a: strd         r7, r7, [r3, #8]
0049730e: strb         r6, [r3, #0x10]
00497310: strh.w       r5, [r4, #0xa4]
00497314: strh.w       r5, [r4, #0xf4]
00497318: mov          r0, r4
0049731a: pop.w        {r4, r5, r6, r7, fp, pc}
