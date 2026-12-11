00519534: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00519538: add.w        fp, sp, #0x1c
0051953c: vpush        {d8}
00519540: sub          sp, #0x1c
00519542: ldr          r1, [pc, #0xfc]
00519544: mov          r4, r0
00519546: ldr          r0, [pc, #0xf4]
00519548: bl           #0x426700
0051954c: vldr         s16, [pc, #0xe8]
00519550: movs         r6, #0
00519552: mov          r5, r4
00519554: movw         r7, #0xd3ac
00519558: movw         r8, #0xd028
0051955c: movw         sb, #0xcca4
00519560: movw         sl, #0xc920
00519564: adds         r3, r5, r7
00519566: add.w        r2, r6, #8
0051956a: vldr         s0, [r3]
0051956e: ldr          r1, [pc, #0xc4]
00519570: ldr          r0, [pc, #0xbc]
00519572: str          r2, [sp, #8]
00519574: vmul.f32     s0, s0, s16
00519578: vcvt.s32.f32 s0, s0
0051957c: vmov         r3, s0
00519580: str          r3, [sp, #0x14]
00519582: adds         r3, r2, #4
00519584: str          r3, [sp, #0x10]
00519586: add.w        r3, r5, r8
0051958a: vldr         s0, [r3]
0051958e: vmul.f32     s0, s0, s16
00519592: vcvt.s32.f32 s0, s0
00519596: vmov         r3, s0
0051959a: str          r3, [sp, #0xc]
0051959c: add.w        r3, r5, sb
005195a0: vldr         s0, [r3]
005195a4: vmul.f32     s0, s0, s16
005195a8: vcvt.s32.f32 s0, s0
005195ac: vmov         r3, s0
005195b0: str          r3, [sp, #4]
005195b2: subs         r3, r2, #4
005195b4: str          r3, [sp]
005195b6: add.w        r3, r5, sl
005195ba: mov          r2, r6
005195bc: vldr         s0, [r3]
005195c0: vmul.f32     s0, s0, s16
005195c4: vcvt.s32.f32 s0, s0
005195c8: vmov         r3, s0
005195cc: bl           #0x426700
005195d0: adds         r6, r6, #1
005195d2: adds         r5, r5, #4
005195d4: cmp          r6, #4
005195d6: blt          #0x519564
005195d8: ldr          r1, [pc, #0x50]
005195da: ldr          r0, [pc, #0x4c]
005195dc: bl           #0x426700
005195e0: movs         r5, #0
005195e2: movw         r6, #0x159c
005195e6: movw         r7, #0x140c
005195ea: ldr          r3, [r4, r6]
005195ec: ldr          r1, [pc, #0x34]
005195ee: ldr          r0, [pc, #0x30]
005195f0: str          r3, [sp, #0x14]
005195f2: ldr.w        r3, [r4, #0x1c0]
005195f6: add.w        r2, r5, #0x64
005195fa: str          r2, [sp, #0x10]
005195fc: str          r3, [sp, #0xc]
005195fe: ldr          r3, [r4, r7]
00519600: str          r2, [sp, #8]
00519602: mov          r2, r5
00519604: str          r3, [sp, #4]
00519606: ldr          r3, [r4, #0x30]
00519608: str          r5, [sp]
0051960a: bl           #0x426700
0051960e: adds         r5, r5, #1
00519610: adds         r4, r4, #4
00519612: cmp          r5, #4
00519614: blt          #0x5195ea
00519616: add          sp, #0x1c
00519618: vpop         {d8}
0051961c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
