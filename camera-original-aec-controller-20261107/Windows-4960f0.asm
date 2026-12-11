004960f0: push.w       {r4, r5, fp, lr}
004960f4: add.w        fp, sp, #8
004960f8: ldr          r2, [r0, #0x3c]
004960fa: mov          r4, r1
004960fc: movs         r1, #1
004960fe: movs         r5, #0
00496100: cmp          r2, #7
00496102: strb.w       r1, [r0, #0xa4]
00496106: strb.w       r1, [r0, #0xa5]
0049610a: strb.w       r1, [r0, #0xa6]
0049610e: strb.w       r1, [r0, #0xa7]
00496112: strb.w       r1, [r0, #0xa8]
00496116: strb.w       r1, [r0, #0xa9]
0049611a: bhi          #0x496160
0049611c: tbb          [pc, r2]
00496120: asrs         r1, r1, #4
00496122: adds         r5, r2, r4
00496124: lsrs         r4, r0, #0x14
00496126: lsls         r4, r0, #0x10
00496128: movs         r3, #6
0049612a: str          r3, [r0, #0x48]
0049612c: strb.w       r1, [r0, #0x3a]
00496130: b            #0x496178
00496132: mov          r1, r4
00496134: bl           #0x4962b8
00496138: b            #0x496178
0049613a: mov          r1, r4
0049613c: bl           #0x496670
00496140: b            #0x496178
00496142: mov          r1, r4
00496144: bl           #0x496360
00496148: b            #0x496178
0049614a: mov          r1, r4
0049614c: bl           #0x4965ac
00496150: b            #0x496178
00496152: ldr          r3, [r0, #0x40]
00496154: mov          r1, r4
00496156: cmp          r3, #1
00496158: bne          #0x49614c
0049615a: bl           #0x496360
0049615e: b            #0x496178
00496160: strb.w       r5, [r0, #0xa4]
00496164: strb.w       r5, [r0, #0xa5]
00496168: strb.w       r5, [r0, #0xa6]
0049616c: strb.w       r5, [r0, #0xa7]
00496170: strb.w       r5, [r0, #0xa8]
00496174: strb.w       r5, [r0, #0xa9]
00496178: ldrb.w       r3, [r0, #0x35]
0049617c: cbz          r3, #0x496184
0049617e: ldrb.w       r3, [r4, #0xb55]
00496182: cbz          r3, #0x496190
00496184: ldrb.w       r3, [r0, #0x38]
00496188: cbnz         r3, #0x496190
0049618a: ldrb.w       r3, [r0, #0xaa]
0049618e: cbnz         r3, #0x496194
00496190: strb.w       r5, [r0, #0xa4]
00496194: ldrb.w       r3, [r0, #0xb2]
00496198: cbz          r3, #0x4961a4
0049619a: ldr          r3, [r0, #0x44]
0049619c: cmp          r3, #0
0049619e: it           eq
004961a0: moveq        r2, #1
004961a2: beq          #0x4961a6
004961a4: movs         r2, #0
004961a6: ldrb.w       r3, [r0, #0x37]
004961aa: cbnz         r3, #0x4961be
004961ac: ldrb.w       r3, [r0, #0x3a]
004961b0: cbnz         r3, #0x4961be
004961b2: ldrb.w       r3, [r0, #0xac]
004961b6: cbz          r3, #0x4961be
004961b8: ldrb         r3, [r0, #4]
004961ba: cbz          r3, #0x4961be
004961bc: cbz          r2, #0x4961c2
004961be: strb.w       r5, [r0, #0xa6]
004961c2: ldrb.w       r3, [r0, #0x36]
004961c6: cbnz         r3, #0x4961d4
004961c8: ldrb.w       r3, [r0, #0xab]
004961cc: cbz          r3, #0x4961d4
004961ce: ldrb.w       r3, [r0, #0xb0]
004961d2: cbz          r3, #0x4961e4
004961d4: strb.w       r5, [r0, #0xa5]
004961d8: strb.w       r5, [r0, #0xa7]
004961dc: strb.w       r5, [r0, #0xa8]
004961e0: strb.w       r5, [r0, #0xa9]
004961e4: ldrb.w       r3, [r0, #0xb7]
004961e8: cbz          r3, #0x4961f6
004961ea: strb.w       r5, [r0, #0xa7]
004961ee: strb.w       r5, [r0, #0xa8]
004961f2: strb.w       r5, [r0, #0xa9]
004961f6: ldrb.w       r3, [r0, #0xa9]
004961fa: cbz          r3, #0x49620c
004961fc: ldrb.w       r3, [r0, #0x3b]
00496200: cbz          r3, #0x49620c
00496202: movs         r3, #1
00496204: strb.w       r3, [r0, #0xa9]
00496208: pop.w        {r4, r5, fp, pc}
0049620c: movs         r3, #0
0049620e: strb.w       r3, [r0, #0xa9]
00496212: pop.w        {r4, r5, fp, pc}
