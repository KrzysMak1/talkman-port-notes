00478064: push.w       {fp, lr}
00478068: mov          fp, sp
0047806a: bl           #0x4018dc
0047806e: sub          sp, #0x44
00478070: mov          r0, r1
00478072: ldr          r3, [r0, #4]
00478074: ldr          r2, [pc, #0x1b4] ; literal 0x1050000e
00478076: ldr          r1, [pc, #0x1b0] ; literal 0x1040001a
00478078: orr          r3, r3, #1
0047807c: str          r3, [r0, #4]
0047807e: movs         r3, #0x40
00478080: bl           #0x46bcb4
00478084: cbnz         r0, #0x478094
00478086: mvn          r0, #0x106
0047808a: add          sp, #0x44
0047808c: bl           #0x4018f4
00478090: pop.w        {fp, pc}
00478094: movs         r3, #2
00478096: strb.w       r3, [sp]
0047809a: movs         r3, #0xd
0047809c: strb.w       r3, [sp, #1]
004780a0: movs         r3, #0x1a
004780a2: strb.w       r3, [sp, #2]
004780a6: movs         r3, #0x27
004780a8: strb.w       r3, [sp, #3]
004780ac: movs         r3, #0x33
004780ae: strb.w       r3, [sp, #4]
004780b2: movs         r3, #0x3e
004780b4: strb.w       r3, [sp, #5]
004780b8: movs         r3, #0x47
004780ba: strb.w       r3, [sp, #6]
004780be: movs         r3, #0x50
004780c0: strb.w       r3, [sp, #7]
004780c4: movs         r3, #0x57
004780c6: strb.w       r3, [sp, #8]
004780ca: movs         r3, #0x5f
004780cc: strb.w       r3, [sp, #9]
004780d0: movs         r3, #0x65
004780d2: strb.w       r3, [sp, #0xa]
004780d6: movs         r3, #0x6c
004780d8: strb.w       r3, [sp, #0xb]
004780dc: movs         r3, #0x72
004780de: strb.w       r3, [sp, #0xc]
004780e2: movs         r3, #0x77
004780e4: strb.w       r3, [sp, #0xd]
004780e8: movs         r3, #0x7d
004780ea: strb.w       r3, [sp, #0xe]
004780ee: movs         r3, #0x82
004780f0: strb.w       r3, [sp, #0xf]
004780f4: movs         r3, #0x87
004780f6: strb.w       r3, [sp, #0x10]
004780fa: movs         r3, #0x8c
004780fc: strb.w       r3, [sp, #0x11]
00478100: movs         r3, #0x91
00478102: strb.w       r3, [sp, #0x12]
00478106: movs         r3, #0x95
00478108: strb.w       r3, [sp, #0x13]
0047810c: movs         r3, #0x99
0047810e: strb.w       r3, [sp, #0x14]
00478112: movs         r3, #0x9d
00478114: strb.w       r3, [sp, #0x15]
00478118: movs         r3, #0xa1
0047811a: strb.w       r3, [sp, #0x16]
0047811e: movs         r3, #0xa5
00478120: strb.w       r3, [sp, #0x17]
00478124: movs         r3, #0xa8
00478126: strb.w       r3, [sp, #0x18]
0047812a: movs         r3, #0xab
0047812c: strb.w       r3, [sp, #0x19]
00478130: movs         r3, #0xaf
00478132: strb.w       r3, [sp, #0x1a]
00478136: movs         r3, #0xb2
00478138: strb.w       r3, [sp, #0x1b]
0047813c: movs         r3, #0xb5
0047813e: strb.w       r3, [sp, #0x1c]
00478142: movs         r3, #0xb8
00478144: strb.w       r3, [sp, #0x1d]
00478148: movs         r3, #0xbb
0047814a: strb.w       r3, [sp, #0x1e]
0047814e: movs         r3, #0xbd
00478150: strb.w       r3, [sp, #0x1f]
00478154: movs         r3, #0xc0
00478156: strb.w       r3, [sp, #0x20]
0047815a: movs         r3, #0xc3
0047815c: strb.w       r3, [sp, #0x21]
00478160: movs         r3, #0xc5
00478162: strb.w       r3, [sp, #0x22]
00478166: movs         r3, #0xc8
00478168: strb.w       r3, [sp, #0x23]
0047816c: movs         r3, #0xcb
0047816e: strb.w       r3, [sp, #0x24]
00478172: movs         r3, #0xcd
00478174: strb.w       r3, [sp, #0x25]
00478178: movs         r3, #0xcf
0047817a: strb.w       r3, [sp, #0x26]
0047817e: movs         r3, #0xd2
00478180: strb.w       r3, [sp, #0x27]
00478184: movs         r3, #0xd4
00478186: strb.w       r3, [sp, #0x28]
0047818a: movs         r3, #0xd6
0047818c: strb.w       r3, [sp, #0x29]
00478190: movs         r3, #0xd8
00478192: strb.w       r3, [sp, #0x2a]
00478196: movs         r3, #0xda
00478198: strb.w       r3, [sp, #0x2b]
0047819c: movs         r3, #0xdc
0047819e: strb.w       r3, [sp, #0x2c]
004781a2: movs         r3, #0xde
004781a4: strb.w       r3, [sp, #0x2d]
004781a8: movs         r3, #0xe0
004781aa: strb.w       r3, [sp, #0x2e]
004781ae: movs         r3, #0xe2
004781b0: strb.w       r3, [sp, #0x2f]
004781b4: movs         r3, #0xe4
004781b6: strb.w       r3, [sp, #0x30]
004781ba: movs         r3, #0xe6
004781bc: strb.w       r3, [sp, #0x31]
004781c0: movs         r3, #0xe8
004781c2: strb.w       r3, [sp, #0x32]
004781c6: movs         r3, #0xe9
004781c8: strb.w       r3, [sp, #0x33]
004781cc: movs         r3, #0xeb
004781ce: strb.w       r3, [sp, #0x34]
004781d2: movs         r3, #0xed
004781d4: strb.w       r3, [sp, #0x35]
004781d8: movs         r3, #0xef
004781da: strb.w       r3, [sp, #0x36]
004781de: movs         r3, #0xf1
004781e0: strb.w       r3, [sp, #0x37]
004781e4: movs         r3, #0xf2
004781e6: strb.w       r3, [sp, #0x38]
004781ea: movs         r3, #0xf4
004781ec: strb.w       r3, [sp, #0x39]
004781f0: movs         r3, #0xf5
004781f2: strb.w       r3, [sp, #0x3a]
004781f6: movs         r3, #0xf7
004781f8: strb.w       r3, [sp, #0x3b]
004781fc: movs         r3, #0xf9
004781fe: strb.w       r3, [sp, #0x3c]
00478202: movs         r3, #0xfa
00478204: strb.w       r3, [sp, #0x3d]
00478208: movs         r3, #0xfc
0047820a: strb.w       r3, [sp, #0x3e]
0047820e: movs         r3, #0xfd
00478210: mov          r1, sp
00478212: movs         r2, #0x40
00478214: strb.w       r3, [sp, #0x3f]
00478218: bl           #0x4010e0
0047821c: movs         r0, #0
0047821e: add          sp, #0x44
00478220: bl           #0x4018f4
00478224: pop.w        {fp, pc}
