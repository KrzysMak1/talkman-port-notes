005191d4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
005191d8: add.w        fp, sp, #0x1c
005191dc: sub          sp, #0x24
005191de: ldr          r4, [pc, #0x23c]
005191e0: mov          r6, r0
005191e2: ldr          r0, [pc, #0x234]
005191e4: str          r1, [r6, r4]
005191e6: ldr          r4, [pc, #0x22c]
005191e8: mov          sl, r1
005191ea: ldr          r1, [pc, #0x224]
005191ec: str          r3, [sp]
005191ee: str          r2, [r6, r4]
005191f0: mov          sb, r2
005191f2: mov          r3, r2
005191f4: mov          r2, sl
005191f6: str          r6, [sp, #0x20]
005191f8: bl           #0x426700
005191fc: ldr.w        r8, [pc, #0x204]
00519200: movs         r3, #0x10
00519202: ldr          r2, [pc, #0x1fc]
00519204: strb.w       r3, [r6, r8]
00519208: movs         r3, #0xc
0051920a: movs         r7, #4
0051920c: str          r7, [sp, #4]
0051920e: strb         r3, [r6, r2]
00519210: b            #0x519218
00519212: ldr          r2, [pc, #0x1ec]
00519214: b            #0x51921a
00519216: ldr          r2, [pc, #0x1e8]
00519218: movs         r0, #1
0051921a: cbnz         r7, #0x519226
0051921c: ldrb.w       r3, [r6, r8]
00519220: cmp          r3, #8
00519222: bls.w        #0x5193e2
00519226: ldrb         r1, [r6, r2]
00519228: cmp          r1, #6
0051922a: bls.w        #0x5193e2
0051922e: cbz          r7, #0x519238
00519230: add.w        r3, r7, #0xff
00519234: uxtb         r7, r3
00519236: b            #0x51924e
00519238: ldrb.w       r3, [r6, r8]
0051923c: cmp          r3, #8
0051923e: bls          #0x519250
00519240: adds         r3, #0xfc
00519242: strb.w       r3, [r6, r8]
00519246: add.w        r3, r1, #0xfd
0051924a: strb         r3, [r6, r2]
0051924c: movs         r7, #3
0051924e: str          r7, [sp, #4]
00519250: ldrb.w       r4, [r6, r8]
00519254: lsl.w        r5, r0, r7
00519258: add.w        r3, r4, sl, lsr #1
0051925c: subs         r1, r3, #1
0051925e: mov          r0, r4
00519260: cbnz         r0, #0x519264
