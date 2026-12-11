00005764: cbz          r0, #0x5778
00005766: cbz          r1, #0x5778
00005768: movs         r0, #0x11
0000576a: movs         r2, #0xd
0000576c: str.w        r0, [r1, #0x7f8]
00005770: movs         r0, #1
00005772: str.w        r2, [r1, #0x7fc]
00005776: bx           lr
00005778: push         {r7, lr}
0000577a: sub          sp, #0x10
0000577c: ldr.w        ip, [pc, #0x24]
00005780: movw         lr, #0xe45
00005784: ldr          r2, [pc, #0x20]
00005786: ldr          r3, [pc, #0x24]
00005788: add          ip, pc
0000578a: add          r2, pc
0000578c: strd         lr, r0, [sp]
00005790: add          r3, pc
00005792: str          r1, [sp, #8]
00005794: movs         r0, #6
00005796: mov          r1, ip
00005798: blx          #0x1614
0000579c: movs         r0, #0
0000579e: add          sp, #0x10
000057a0: pop          {r7, pc}
000057a2: nop          
000057a4: movs         r6, #0x50
000057a6: movs         r0, r0
000057a8: movs         r7, #0x40
000057aa: movs         r0, r0
000057ac: adds         r0, #0x64
000057ae: movs         r0, r0
