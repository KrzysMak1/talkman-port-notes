00029468: push         {r4, r5, r6, lr}
0002946a: sub          sp, #0x20
0002946c: mov          r4, r0
0002946e: ldr          r0, [pc, #0xf4]
00029470: add          r0, pc
00029472: ldr          r0, [r0]
00029474: ldr          r0, [r0]
00029476: str          r0, [sp, #0x1c]
00029478: movw         r0, #0x8dc8
0002947c: ldr          r1, [r4, r0]
0002947e: cbz          r1, #0x294ea
00029480: adds         r5, r4, r0
00029482: ldr          r0, [pc, #0xe4]
00029484: add          r0, pc
00029486: ldr          r0, [r0]
00029488: ldr          r1, [r0]
0002948a: subs         r1, #1
0002948c: str          r1, [r0]
0002948e: bne          #0x29502
00029490: ldr          r0, [pc, #0xd8]
00029492: add          r0, pc
00029494: ldr          r0, [r0]
00029496: ldr          r0, [r0]
00029498: cbz          r0, #0x29502
0002949a: ldr          r0, [r5]
0002949c: vmov.i32     q8, #0
000294a0: str          r0, [sp]
000294a2: movs         r0, #1
000294a4: str          r0, [sp, #4]
000294a6: mov          r0, sp
000294a8: add.w        r1, r0, #8
000294ac: vst1.64      {d16, d17}, [r1]
000294b0: blx          #0x7a1c
000294b4: ldr          r0, [pc, #0xb8]
000294b6: movs         r6, #0
000294b8: ldr          r1, [pc, #0xb8]
000294ba: add          r0, pc
000294bc: ldr          r2, [pc, #0xb8]
000294be: ldr          r3, [pc, #0xbc]
000294c0: add          r1, pc
000294c2: ldr          r0, [r0]
000294c4: add          r2, pc
000294c6: add          r3, pc
000294c8: str          r6, [r5]
000294ca: str          r6, [r0]
000294cc: movs         r0, #3
000294ce: blx          #0x6d98
000294d2: ldr          r0, [pc, #0xac]
000294d4: ldr          r1, [pc, #0xac]
000294d6: add          r0, pc
000294d8: add          r1, pc
000294da: ldr          r0, [r0]
000294dc: ldr          r1, [r1]
000294de: ldr          r2, [r0]
000294e0: ldr          r3, [r1]
000294e2: str          r6, [r0]
000294e4: subs         r2, r3, r2
000294e6: str          r2, [r1]
000294e8: b            #0x29506
000294ea: ldr          r1, [pc, #0xa4]
000294ec: movs         r0, #6
000294ee: ldr          r2, [pc, #0xa4]
000294f0: ldr          r3, [pc, #0xa4]
000294f2: add          r1, pc
000294f4: add          r2, pc
000294f6: add          r3, pc
000294f8: blx          #0x6d98
000294fc: ldr          r0, [pc, #0x9c]
000294fe: add          r0, pc
00029500: b            #0x29550
00029502: movs         r0, #0
00029504: str          r0, [r5]
00029506: movw         r1, #0x8df8
0002950a: ldr          r0, [r4, r1]
0002950c: cbz          r0, #0x29518
0002950e: adds         r5, r4, r1
00029510: blx          #0x6e28
00029514: movs         r0, #0
00029516: str          r0, [r5]
00029518: movw         r1, #0x9618
0002951c: ldr          r0, [r4, r1]
0002951e: cbz          r0, #0x2952a
00029520: adds         r5, r4, r1
00029522: blx          #0x6e28
00029526: movs         r0, #0
00029528: str          r0, [r5]
0002952a: movw         r1, #0x8dfc
0002952e: ldr          r0, [r4, r1]
00029530: cbz          r0, #0x2953c
00029532: adds         r5, r4, r1
00029534: blx          #0x6e28
00029538: movs         r0, #0
0002953a: str          r0, [r5]
0002953c: ldr          r0, [pc, #0x48]
0002953e: movs         r1, #0
00029540: add          r0, pc
00029542: ldr          r0, [r0]
00029544: str          r1, [r0]
00029546: mov          r0, r4
00029548: blx          #0x6e28
0002954c: ldr          r0, [pc, #0x3c]
0002954e: add          r0, pc
00029550: ldr          r0, [r0]
00029552: ldr          r1, [sp, #0x1c]
00029554: ldr          r0, [r0]
00029556: subs         r0, r0, r1
00029558: itt          eq
0002955a: addeq        sp, #0x20
0002955c: popeq        {r4, r5, r6, pc}
0002955e: blx          #0x6e34
00029562: nop          
00029564: str          r4, [r6, #0x5c]
00029566: movs         r1, r0
00029568: str          r4, [r2, #0x64]
0002956a: movs         r1, r0
0002956c: str          r2, [r3, #0x60]
0002956e: movs         r1, r0
00029570: str          r2, [r6, #0x5c]
00029572: movs         r1, r0
00029574: str          r4, [r7, #0x7c]
00029576: movs         r0, r0
00029578: movs         r7, #0xfe
0002957a: movs         r1, r0
0002957c: movs         r7, #0xf0
0002957e: movs         r1, r0
00029580: str          r2, [r3, #0x5c]
00029582: movs         r1, r0
00029584: str          r0, [r2, #0x5c]
00029586: movs         r1, r0
00029588: str          r4, [r3, #0x58]
0002958a: movs         r1, r0
0002958c: str          r6, [r2, #0x50]
0002958e: movs         r1, r0
00029590: str          r2, [r1, #0x7c]
00029592: movs         r0, r0
00029594: movs         r7, #0x9f
00029596: movs         r1, r0
00029598: movs         r7, #0xc0
0002959a: movs         r1, r0
0002959c: str          r6, [r4, #0x54]
0002959e: movs         r1, r0
