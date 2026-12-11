005351a8: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
005351ac: add.w        fp, sp, #0x20
005351b0: mov          r4, r0
005351b2: ldr          r3, [r4, #0x70]
005351b4: movs         r0, #0
005351b6: cbnz         r3, #0x5351bc
005351b8: movs         r0, #0xe
005351ba: b            #0x53521e
005351bc: movw         r3, #0x4918
005351c0: adds         r5, r4, r3
005351c2: movw         r3, #0x56ec
005351c6: movw         r7, #0x768c
005351ca: adds         r2, r4, r3
005351cc: ldrsh        r3, [r4, r7]
005351ce: movs         r6, #0
005351d0: cmp          r3, #0
005351d2: ble          #0x53521e
005351d4: sub.w        r8, r2, r5
005351d8: sub.w        sb, r4, r5
005351dc: movw         sl, #0x6f68
005351e0: vldr         s1, [r5]
005351e4: vcmp.f32     s1, #0
005351e8: vmrs         apsr_nzcv, fpscr
005351ec: beq          #0x535208
005351ee: add.w        r3, r8, r5
005351f2: add.w        r2, sb, r5
005351f6: vldr         s0, [r3]
005351fa: add.w        r3, r2, sl
005351fe: vdiv.f32     s0, s0, s1
00535202: vstr         s0, [r3]
00535206: b            #0x535214
00535208: ldr          r1, [pc, #0x1c]
0053520a: ldr          r0, [pc, #0x18]
0053520c: mov          r2, r6
0053520e: bl           #0x426700
00535212: movs         r0, #0x1d
00535214: ldrsh        r3, [r4, r7]
00535216: adds         r6, r6, #1
00535218: adds         r5, r5, #4
0053521a: cmp          r6, r3
0053521c: blt          #0x5351e0
0053521e: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
