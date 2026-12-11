000211bc: push         {r0, r1, r4, r5, r6, lr}
000211be: add.w        r5, r0, #0x10
000211c2: mov          r4, r0
000211c4: adds         r6, r0, #4
000211c6: mov          r0, r5
000211c8: blx          #0x6bb8
000211cc: movs         r3, #1
000211ce: add.w        r0, r4, #0x18
000211d2: str          r3, [r4, #0x20]
000211d4: blx          #0x6e1c
000211d8: mov          r0, r5
000211da: blx          #0x6be8
000211de: ldr          r0, [pc, #0x64] ; 0x23758
000211e0: add          r0, pc
000211e2: ldr          r0, [r0]
000211e4: mov          r5, r0
000211e6: ldr          r2, [r0]
000211e8: cmp          r2, #2
000211ea: bls          #0x21206
000211ec: ldr          r2, [pc, #0x58] ; 0x18dca
000211ee: movs         r1, #0xb1
000211f0: str          r1, [sp]
000211f2: movs         r0, #3
000211f4: ldr          r3, [r4]
000211f6: ldr          r1, [pc, #0x54] ; 0x18cdd
000211f8: str          r3, [sp, #4]
000211fa: ldr          r3, [pc, #0x54] ; 0x1f9d4
000211fc: add          r1, pc
000211fe: add          r2, pc
00021200: add          r3, pc
00021202: blx          #0x6bac
00021206: blx          #0x74f4
0002120a: mov          r1, r0
0002120c: ldr          r0, [r4]
0002120e: blx          #0x7500
00021212: mov          r1, r0
00021214: cbnz         r0, #0x2121c
00021216: ldr          r0, [r4]
00021218: blx          #0x750c
0002121c: ldr          r4, [r5]
0002121e: cmp          r4, #2
00021220: bls          #0x21238
00021222: ldr          r1, [pc, #0x30] ; 0x18cab
00021224: movs         r0, #0xb5
00021226: ldr          r2, [pc, #0x30] ; 0x18dab
00021228: ldr          r3, [pc, #0x30] ; 0x1f9a2
0002122a: str          r0, [sp]
0002122c: movs         r0, #3
0002122e: add          r1, pc
00021230: add          r2, pc
00021232: add          r3, pc
00021234: blx          #0x6bac
00021238: mov          r0, r6
0002123a: blx          #0x7308
0002123e: movs         r0, #0
00021240: add          sp, #8
00021242: pop          {r4, r5, r6, pc}
00021244: adds         r7, #0x58
00021246: movs         r2, r0
00021248: ldrh         r2, [r1, #0x2e]
0002124a: movs         r1, r0
0002124c: ldrh         r5, [r3, #0x26]
0002124e: movs         r1, r0
