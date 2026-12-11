00002454: push         {r4, r5, r6, lr}
00002456: sub          sp, #0x10
00002458: cbz          r0, #0x24d8
0000245a: cbz          r1, #0x24d8
0000245c: ldr          r2, [r0, #0x50]
0000245e: cmp          r2, #0
00002460: beq          #0x24fa
00002462: movw         r2, #0x312c
00002466: ldr          r6, [r0, r2]
00002468: cmp          r6, #0
0000246a: beq          #0x24fe
0000246c: ldr          r5, [r1, #4]
0000246e: cmp          r5, #0
00002470: beq          #0x2512
00002472: add.w        r4, r0, #0x10
00002476: mov          r0, r4
00002478: blx          #0x1794
0000247c: movw         r1, #0x29f4
00002480: movw         r0, #0x29f0
00002484: ldr          r1, [r6, r1]
00002486: movw         r3, #0x29fc
0000248a: movw         r2, #0x29f8
0000248e: ldr          r0, [r6, r0]
00002490: adds         r1, #1
00002492: ldr          r3, [r6, r3]
00002494: ldr          r2, [r6, r2]
00002496: subs         r0, r1, r0
00002498: adds         r1, r3, #1
0000249a: subs         r1, r1, r2
0000249c: add.w        r2, r6, #0x710
000024a0: uxth         r0, r0
000024a2: uxth         r1, r1
000024a4: bl           #0x2578
000024a8: ldr.w        r0, [r6, #0x714]
000024ac: bfc          r0, #9, #0x17
000024b0: adds         r0, #1
000024b2: cmp          r0, #0x23
000024b4: bhi          #0x2530
000024b6: ldr          r1, [pc, #0x98]
000024b8: movw         r5, #0x611
000024bc: ldr          r2, [pc, #0x94]
000024be: movs         r6, #0x24
000024c0: ldr          r3, [pc, #0x94]
000024c2: add          r1, pc
000024c4: add          r2, pc
000024c6: strd         r5, r0, [sp]
000024ca: add          r3, pc
000024cc: movs         r0, #6
000024ce: str          r6, [sp, #8]
000024d0: blx          #0x1614
000024d4: movs         r5, #0
000024d6: b            #0x2538
000024d8: ldr          r5, [pc, #0x68]
000024da: movw         r6, #0x5ea
000024de: ldr          r2, [pc, #0x68]
000024e0: ldr          r3, [pc, #0x68]
000024e2: add          r5, pc
000024e4: add          r2, pc
000024e6: strd         r6, r0, [sp]
000024ea: add          r3, pc
000024ec: str          r1, [sp, #8]
000024ee: movs         r0, #6
000024f0: mov          r1, r5
000024f2: blx          #0x1614
000024f6: movs         r5, #0
000024f8: b            #0x253e
000024fa: movs         r5, #1
000024fc: b            #0x253e
000024fe: ldr          r1, [pc, #0x68]
00002500: movs         r5, #0
00002502: ldr          r2, [pc, #0x68]
00002504: movw         r0, #0x5f5
00002508: ldr          r3, [pc, #0x64]
0000250a: add          r1, pc
0000250c: add          r2, pc
0000250e: add          r3, pc
00002510: b            #0x2524
00002512: ldr          r1, [pc, #0x48]
00002514: movs         r5, #0
00002516: ldr          r2, [pc, #0x48]
00002518: movw         r0, #0x601
0000251c: ldr          r3, [pc, #0x44]
0000251e: add          r1, pc
00002520: add          r2, pc
00002522: add          r3, pc
00002524: strd         r0, r5, [sp]
00002528: movs         r0, #6
0000252a: blx          #0x1614
0000252e: b            #0x253e
00002530: movs         r1, #0x24
00002532: strd         r1, r0, [r5, #0xc]
00002536: movs         r5, #1
00002538: mov          r0, r4
0000253a: blx          #0x17a0
0000253e: mov          r0, r5
00002540: add          sp, #0x10
00002542: pop          {r4, r5, r6, pc}
00002544: ldr          r6, [r6, r3]
00002546: movs         r0, r0
00002548: ldr          r6, [r4, r7]
0000254a: movs         r0, r0
0000254c: ldrb         r1, [r2, r7]
0000254e: movs         r0, r0
00002550: ldr          r6, [r2, r4]
00002552: movs         r0, r0
00002554: ldrsh        r6, [r3, r1]
00002556: movs         r0, r0
00002558: ldrb         r1, [r6, r7]
0000255a: movs         r0, r0
0000255c: ldr          r2, [r7, r2]
0000255e: movs         r0, r0
00002560: ldrb         r3, [r4, r7]
00002562: movs         r0, r0
00002564: ldrb         r1, [r3, r6]
00002566: movs         r0, r0
00002568: ldr          r6, [r1, r3]
0000256a: movs         r0, r0
0000256c: ldrb         r0, [r3, r7]
0000256e: movs         r0, r0
00002570: ldrb         r5, [r5, r6]
00002572: movs         r0, r0
