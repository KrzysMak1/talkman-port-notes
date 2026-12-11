000057b0: push         {r7, lr}
000057b2: sub          sp, #0x10
000057b4: cbz          r0, #0x57f4
000057b6: cbz          r1, #0x57f4
000057b8: ldr.w        ip, [r0, #0x50]
000057bc: ldr.w        lr, [r0, #0x68]
000057c0: cmp.w        ip, #0
000057c4: beq          #0x581c
000057c6: cmp.w        lr, #0
000057ca: beq          #0x5818
000057cc: ldr.w        ip, [r1]
000057d0: tst.w        ip, #0x200
000057d4: bne          #0x583a
000057d6: tst.w        ip, #0x1000
000057da: bne          #0x5842
000057dc: ldr          r1, [pc, #0x7c]
000057de: movw         r0, #0xe72
000057e2: ldr          r2, [pc, #0x7c]
000057e4: ldr          r3, [pc, #0x7c]
000057e6: add          r1, pc
000057e8: add          r2, pc
000057ea: strd         r0, ip, [sp]
000057ee: add          r3, pc
000057f0: movs         r0, #6
000057f2: b            #0x5810
000057f4: ldr.w        ip, [pc, #0x58]
000057f8: movw         lr, #0xe5f
000057fc: ldr          r2, [pc, #0x54]
000057fe: ldr          r3, [pc, #0x58]
00005800: add          ip, pc
00005802: strd         lr, r0, [sp]
00005806: add          r2, pc
00005808: str          r1, [sp, #8]
0000580a: add          r3, pc
0000580c: movs         r0, #6
0000580e: mov          r1, ip
00005810: blx          #0x1614
00005814: movs         r0, #0
00005816: b            #0x584c
00005818: mov.w        lr, #0
0000581c: ldr          r1, [pc, #0x48]
0000581e: movw         r0, #0xe66
00005822: ldr          r2, [pc, #0x48]
00005824: ldr          r3, [pc, #0x48]
00005826: add          r1, pc
00005828: add          r2, pc
0000582a: stm.w        sp, {r0, ip, lr}
0000582e: add          r3, pc
00005830: movs         r0, #6
00005832: blx          #0x1614
00005836: movs         r0, #1
00005838: b            #0x584c
0000583a: ldr          r0, [r1, #4]
0000583c: orr          r0, r0, #0x200
00005840: b            #0x5848
00005842: ldr          r0, [r1, #4]
00005844: orr          r0, r0, #0x1000
00005848: str          r0, [r1, #4]
0000584a: movs         r0, #1
0000584c: add          sp, #0x10
0000584e: pop          {r7, pc}
00005850: movs         r5, #0xd8
00005852: movs         r0, r0
00005854: movs         r6, #0xc4
00005856: movs         r0, r0
00005858: adds         r0, #3
0000585a: movs         r0, r0
0000585c: movs         r5, #0xf2
0000585e: movs         r0, r0
00005860: adds         r0, #0x54
00005862: movs         r0, r0
00005864: adds         r0, #0x1f
00005866: movs         r0, r0
00005868: movs         r5, #0xb2
0000586a: movs         r0, r0
0000586c: adds         r0, #7
0000586e: movs         r0, r0
00005870: cmp          r7, #0xdf
00005872: movs         r0, r0
