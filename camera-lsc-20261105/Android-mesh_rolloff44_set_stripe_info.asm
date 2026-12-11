0000279c: push         {r4, r5, r6, r7, lr}
0000279e: sub          sp, #0xc
000027a0: cmp          r0, #0
000027a2: beq          #0x2844
000027a4: cmp          r1, #0
000027a6: beq          #0x2844
000027a8: ldr          r2, [r0, #0x50]
000027aa: cmp          r2, #0
000027ac: beq          #0x2866
000027ae: movw         r2, #0x312c
000027b2: ldr          r5, [r0, r2]
000027b4: cmp          r5, #0
000027b6: beq          #0x286a
000027b8: ldr          r6, [r1, #4]
000027ba: cmp          r6, #0
000027bc: beq          #0x287e
000027be: add.w        r4, r0, #0x10
000027c2: mov          r0, r4
000027c4: blx          #0x1794
000027c8: movw         r1, #0x29f4
000027cc: movw         r3, #0x29fc
000027d0: ldr          r1, [r5, r1]
000027d2: movw         r7, #0x29f0
000027d6: movw         r2, #0x29f8
000027da: ldr          r0, [r5, r7]
000027dc: adds         r1, #1
000027de: ldr          r3, [r5, r3]
000027e0: ldr          r2, [r5, r2]
000027e2: subs         r0, r1, r0
000027e4: adds         r1, r3, #1
000027e6: subs         r1, r1, r2
000027e8: add.w        r2, r5, #0x710
000027ec: uxth         r0, r0
000027ee: uxth         r1, r1
000027f0: bl           #0x2578
000027f4: movw         r0, #0xc4b4
000027f8: vld1.32      {d16, d17}, [r6]
000027fc: add          r0, r5
000027fe: ldr.w        r1, [r5, #0x714]
00002802: vst1.32      {d16, d17}, [r0]
00002806: ldrd         r0, r2, [r6, #8]
0000280a: bfc          r1, #9, #0x17
0000280e: ldr          r3, [r5, r7]
00002810: adds         r5, r1, #1
00002812: subs         r0, r2, r0
00002814: add          r0, r3
00002816: mov          r1, r5
00002818: blx          #0x17d0
0000281c: cmp          r1, #0x23
0000281e: bhi          #0x289c
00002820: ldr          r0, [r6, #4]
00002822: movw         r7, #0x663
00002826: ldr          r1, [pc, #0x90]
00002828: ldr          r2, [pc, #0x90]
0000282a: ldr          r3, [pc, #0x94]
0000282c: add          r1, pc
0000282e: add          r2, pc
00002830: lsrs         r0, r0, #1
00002832: add          r3, pc
00002834: strd         r7, r5, [sp]
00002838: str          r0, [sp, #8]
0000283a: movs         r0, #6
0000283c: blx          #0x1614
00002840: movs         r5, #0
00002842: b            #0x289e
00002844: ldr          r5, [pc, #0x64]
00002846: movw         r6, #0x636
0000284a: ldr          r2, [pc, #0x64]
0000284c: ldr          r3, [pc, #0x64]
0000284e: add          r5, pc
00002850: add          r2, pc
00002852: strd         r6, r0, [sp]
00002856: add          r3, pc
00002858: str          r1, [sp, #8]
0000285a: movs         r0, #6
0000285c: mov          r1, r5
0000285e: blx          #0x1614
00002862: movs         r5, #0
00002864: b            #0x28a4
00002866: movs         r5, #1
00002868: b            #0x28a4
0000286a: ldr          r1, [pc, #0x64]
0000286c: movs         r5, #0
0000286e: ldr          r2, [pc, #0x64]
00002870: movw         r0, #0x641
00002874: ldr          r3, [pc, #0x60]
00002876: add          r1, pc
00002878: add          r2, pc
0000287a: add          r3, pc
0000287c: b            #0x2890
0000287e: ldr          r1, [pc, #0x44]
00002880: movs         r5, #0
00002882: ldr          r2, [pc, #0x44]
00002884: movw         r0, #0x64d
00002888: ldr          r3, [pc, #0x40]
0000288a: add          r1, pc
0000288c: add          r2, pc
0000288e: add          r3, pc
00002890: strd         r0, r5, [sp]
00002894: movs         r0, #6
00002896: blx          #0x1614
0000289a: b            #0x28a4
0000289c: movs         r5, #1
0000289e: mov          r0, r4
000028a0: blx          #0x17a0
000028a4: mov          r0, r5
000028a6: add          sp, #0xc
000028a8: pop          {r4, r5, r6, r7, pc}
000028aa: nop          
000028ac: strb         r2, [r1, r6]
000028ae: movs         r0, r0
000028b0: ldrsb        r2, [r7, r1]
000028b2: movs         r0, r0
000028b4: ldrh         r1, [r3, r4]
000028b6: movs         r0, r0
000028b8: strb         r4, [r5, r6]
000028ba: movs         r0, r0
000028bc: ldrh         r0, [r4, r5]
000028be: movs         r0, r0
000028c0: ldrh         r5, [r7, r4]
000028c2: movs         r0, r0
000028c4: strb         r6, [r1, r5]
000028c6: movs         r0, r0
000028c8: ldrh         r7, [r6, r1]
000028ca: movs         r0, r0
000028cc: ldrh         r1, [r4, r3]
000028ce: movs         r0, r0
000028d0: strb         r2, [r4, r5]
000028d2: movs         r0, r0
000028d4: ldrh         r4, [r5, r1]
000028d6: movs         r0, r0
000028d8: ldrh         r5, [r6, r3]
000028da: movs         r0, r0
