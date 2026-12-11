00444214: push.w       {r3, r4, r5, r6, fp, lr}
00444218: add.w        fp, sp, #0x10
0044421c: vpush        {d8}
00444220: movw         r3, #0x8ac0
00444224: movt         r3, #0x5e
00444228: mov          r4, r0
0044422a: movs         r6, #0
0044422c: strd         r3, r6, [r4]
00444230: strd         r3, r6, [r4, #0x20]
00444234: strd         r3, r6, [r4, #0x40]
00444238: movw         r3, #0x8a98
0044423c: movt         r3, #0x5e
00444240: mvns         r5, r6
00444242: movs         r2, #0x64
00444244: str          r6, [r4, #8]
00444246: strh         r6, [r4, #0xc]
00444248: strh         r6, [r4, #0xe]
0044424a: strh         r6, [r4, #0x10]
0044424c: strh         r6, [r4, #0x12]
0044424e: strd         r5, r5, [r4, #0x14]
00444252: str          r2, [r4, #0x1c]
00444254: str          r6, [r4, #0x28]
00444256: strh         r6, [r4, #0x2c]
00444258: strh         r6, [r4, #0x2e]
0044425a: strh         r6, [r4, #0x30]
0044425c: strh         r6, [r4, #0x32]
0044425e: strd         r5, r5, [r4, #0x34]
00444262: str          r2, [r4, #0x3c]
00444264: str          r6, [r4, #0x48]
00444266: strh.w       r6, [r0, #0x4c]
0044426a: strh.w       r6, [r0, #0x4e]
0044426e: strh.w       r6, [r0, #0x50]
00444272: strh.w       r6, [r0, #0x52]
00444276: strd         r5, r5, [r4, #0x54]
0044427a: strd         r2, r3, [r4, #0x5c]
0044427e: movw         r3, #0x8a70
00444282: movt         r3, #0x5e
00444286: vldr         s17, [pc, #0x118]
0044428a: vldr         s16, [pc, #0x110]
0044428e: strh.w       r5, [r0, #0x64]
00444292: strh.w       r5, [r0, #0x66]
00444296: strh.w       r5, [r0, #0x68]
0044429a: strh.w       r5, [r0, #0x6a]
0044429e: strd         r6, r3, [r4, #0x6c]
004442a2: movw         r3, #0x8ad8
004442a6: movt         r3, #0x5e
004442aa: vstr         s17, [r0, #0x74]
004442ae: vstr         s17, [r0, #0x78]
004442b2: vstr         s16, [r0, #0x7c]
004442b6: vstr         s16, [r0, #0x80]
004442ba: vstr         s16, [r0, #0x84]
004442be: strd         r3, r6, [r0, #0x88]
004442c2: movw         r3, #0x932c
004442c6: movt         r3, #0x5e
004442ca: strb.w       r6, [r0, #0x90]
004442ce: strb.w       r6, [r0, #0x91]
004442d2: vstr         s17, [r0, #0x94]
004442d6: vstr         s17, [r0, #0x98]
004442da: vstr         s17, [r0, #0x9c]
004442de: vstr         s17, [r0, #0xa0]
004442e2: strd         r6, r6, [r0, #0xa4]
004442e6: vstr         s17, [r0, #0xac]
004442ea: str.w        r3, [r0, #0xb0]
004442ee: movw         r3, #0x8b28
004442f2: movt         r3, #0x5e
004442f6: strb.w       r6, [r0, #0xb4]
004442fa: strb.w       r6, [r0, #0xb5]
004442fe: strb.w       r6, [r0, #0xb6]
00444302: strb.w       r6, [r0, #0xb7]
00444306: strh.w       r6, [r0, #0xb8]
0044430a: strh.w       r6, [r0, #0xba]
0044430e: strh.w       r6, [r0, #0xbc]
00444312: strh.w       r6, [r0, #0xbe]
00444316: strd         r6, r6, [r0, #0xc0]
0044431a: strd         r6, r6, [r0, #0xdc]
0044431e: str.w        r3, [r0, #0xe4]
00444322: movw         r3, #0x8b14
00444326: movt         r3, #0x5e
0044432a: str.w        r3, [r0, #0xec]
0044432e: movw         r3, #0x8b00
00444332: movt         r3, #0x5e
00444336: strd         r6, r3, [r0, #0xf0]
0044433a: movw         r3, #0x8a84
0044433e: movt         r3, #0x5e
00444342: str.w        r3, [r0, #0xfc]
00444346: strb.w       r6, [r0, #0x108]
0044434a: strd         r6, r6, [r0, #0x134]
0044434e: add.w        r0, r0, #0x10c
00444352: bl           #0x453768
00444356: str.w        r6, [r4, #0x13c]
0044435a: strb.w       r6, [r4, #0x140]
0044435e: strb.w       r6, [r4, #0x141]
00444362: strd         r6, r5, [r4, #0x144]
00444366: strb.w       r6, [r4, #0x14c]
0044436a: strb.w       r6, [r4, #0x14d]
0044436e: strd         r6, r6, [r4, #0x150]
00444372: str.w        r6, [r4, #0xe8]
00444376: str.w        r6, [r4, #0xf0]
0044437a: str.w        r6, [r4, #0xf8]
0044437e: strd         r6, r6, [r4, #0x100]
00444382: vstr         s17, [r4, #0x74]
00444386: vstr         s17, [r4, #0x78]
0044438a: vstr         s16, [r4, #0x80]
0044438e: vstr         s16, [r4, #0x7c]
00444392: mov          r0, r4
00444394: vpop         {d8}
00444398: pop.w        {r3, r4, r5, r6, fp, pc}
