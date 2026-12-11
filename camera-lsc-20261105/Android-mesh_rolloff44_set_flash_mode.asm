00004678: push         {r4, r5, r6, r7, lr}
0000467a: sub          sp, #0xc
0000467c: mov          r6, r0
0000467e: mov          r4, r1
00004680: cbz          r6, #0x46d8
00004682: cbz          r4, #0x46d8
00004684: movw         r0, #0x312c
00004688: ldr          r7, [r6, r0]
0000468a: cbz          r7, #0x46f8
0000468c: add.w        r5, r6, #0x10
00004690: mov          r0, r5
00004692: blx          #0x1794
00004696: ldr          r0, [r6, #0x48]
00004698: cbnz         r0, #0x46a6
0000469a: ldr          r0, [r4]
0000469c: ldr          r1, [r7, #4]
0000469e: cmp          r1, r0
000046a0: itt          ne
000046a2: movne        r0, #1
000046a4: strne        r0, [r6, #0x48]
000046a6: ldr          r0, [r6, #0x68]
000046a8: cmp          r0, #1
000046aa: bne          #0x46ca
000046ac: ldr          r0, [r7, #4]
000046ae: cmp          r0, #3
000046b0: beq          #0x46ca
000046b2: ldr          r0, [r4]
000046b4: cmp          r0, #3
000046b6: bne          #0x46ca
000046b8: movw         r0, #0xd93c
000046bc: add.w        r1, r7, #0x748
000046c0: add          r0, r7
000046c2: mov.w        r2, #0xdd0
000046c6: blx          #0x17f4
000046ca: ldr          r0, [r4]
000046cc: str          r0, [r7, #4]
000046ce: mov          r0, r5
000046d0: blx          #0x17a0
000046d4: movs         r4, #1
000046d6: b            #0x4714
000046d8: ldr          r1, [pc, #0x40]
000046da: movw         r0, #0xc35
000046de: ldr          r2, [pc, #0x40]
000046e0: ldr          r3, [pc, #0x40]
000046e2: add          r1, pc
000046e4: add          r2, pc
000046e6: strd         r0, r6, [sp]
000046ea: add          r3, pc
000046ec: movs         r0, #6
000046ee: str          r4, [sp, #8]
000046f0: blx          #0x1614
000046f4: movs         r4, #0
000046f6: b            #0x4714
000046f8: ldr          r1, [pc, #0x2c]
000046fa: movs         r4, #0
000046fc: ldr          r2, [pc, #0x2c]
000046fe: movw         r0, #0xc3b
00004702: ldr          r3, [pc, #0x2c]
00004704: add          r1, pc
00004706: add          r2, pc
00004708: strd         r0, r4, [sp]
0000470c: add          r3, pc
0000470e: movs         r0, #6
00004710: blx          #0x1614
00004714: mov          r0, r4
00004716: add          sp, #0xc
00004718: pop          {r4, r5, r6, r7, pc}
0000471a: nop          
0000471c: adds         r6, #0xf6
0000471e: movs         r0, r0
00004720: adds         r7, #0xe6
00004722: movs         r0, r0
00004724: subs         r6, #0x89
00004726: movs         r0, r0
00004728: adds         r6, #0xd4
0000472a: movs         r0, r0
0000472c: subs         r3, #0xde
0000472e: movs         r0, r0
00004730: subs         r6, #0x67
00004732: movs         r0, r0
