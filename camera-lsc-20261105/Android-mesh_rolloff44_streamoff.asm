00005690: push         {r4, r5, r6, r7, lr}
00005692: sub          sp, #0xc
00005694: mov          r6, r0
00005696: cbz          r6, #0x56f0
00005698: cbz          r1, #0x56f0
0000569a: movw         r0, #0x312c
0000569e: ldr          r4, [r6, r0]
000056a0: cbz          r4, #0x5712
000056a2: add.w        r5, r6, #0x10
000056a6: mov          r0, r5
000056a8: blx          #0x1794
000056ac: ldr          r0, [r6, #0xc]
000056ae: subs         r0, #1
000056b0: str          r0, [r6, #0xc]
000056b2: bne          #0x56e6
000056b4: movs         r0, #0
000056b6: movs         r7, #2
000056b8: str          r0, [r6, #0x48]
000056ba: add.w        r6, r4, #0x1520
000056be: ldr          r0, [r6]
000056c0: blx          #0x189c
000056c4: ldr          r0, [r6, #-0x8]
000056c8: blx          #0x189c
000056cc: adds         r6, #4
000056ce: subs         r7, #1
000056d0: bne          #0x56be
000056d2: mov          r0, r4
000056d4: movw         r1, #0xee1c
000056d8: blx          #0x18e4
000056dc: ldr          r0, [pc, #0x60]
000056de: movw         r1, #0xee14
000056e2: add          r0, pc
000056e4: str          r0, [r4, r1]
000056e6: mov          r0, r5
000056e8: blx          #0x17a0
000056ec: movs         r4, #1
000056ee: b            #0x572e
000056f0: ldr          r5, [pc, #0x40]
000056f2: movw         r0, #0xe16
000056f6: ldr          r2, [pc, #0x40]
000056f8: ldr          r3, [pc, #0x40]
000056fa: add          r5, pc
000056fc: add          r2, pc
000056fe: strd         r0, r6, [sp]
00005702: add          r3, pc
00005704: str          r1, [sp, #8]
00005706: movs         r0, #6
00005708: mov          r1, r5
0000570a: blx          #0x1614
0000570e: movs         r4, #0
00005710: b            #0x572e
00005712: ldr          r1, [pc, #0x30]
00005714: movs         r4, #0
00005716: ldr          r2, [pc, #0x30]
00005718: movw         r0, #0xe1c
0000571c: ldr          r3, [pc, #0x2c]
0000571e: add          r1, pc
00005720: add          r2, pc
00005722: strd         r0, r4, [sp]
00005726: add          r3, pc
00005728: movs         r0, #6
0000572a: blx          #0x1614
0000572e: mov          r0, r4
00005730: add          sp, #0xc
00005732: pop          {r4, r5, r6, r7, pc}
00005734: movs         r6, #0xde
00005736: movs         r0, r0
00005738: movs         r7, #0xce
0000573a: movs         r0, r0
0000573c: adds         r0, #0xd9
0000573e: movs         r0, r0
00005740: ldrh         r6, [r1, r2]
00005742: movs         r0, r0
00005744: movs         r6, #0xba
00005746: movs         r0, r0
00005748: cmp          r3, #0xc4
0000574a: movs         r0, r0
0000574c: adds         r0, #0xb5
0000574e: movs         r0, r0
