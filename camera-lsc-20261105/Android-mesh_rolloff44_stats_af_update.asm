000045e8: push         {r4, r5, r6, lr}
000045ea: sub          sp, #0x10
000045ec: mov          r4, r1
000045ee: cbz          r0, #0x461c
000045f0: cbz          r4, #0x461c
000045f2: movw         r1, #0x312c
000045f6: ldr          r6, [r0, r1]
000045f8: cbz          r6, #0x463c
000045fa: add.w        r5, r0, #0x10
000045fe: mov          r0, r5
00004600: blx          #0x1794
00004604: movw         r0, #0xca68
00004608: mov          r1, r4
0000460a: add          r0, r6
0000460c: movs         r2, #0xf4
0000460e: blx          #0x17f4
00004612: mov          r0, r5
00004614: blx          #0x17a0
00004618: movs         r4, #1
0000461a: b            #0x4658
0000461c: ldr          r1, [pc, #0x40]
0000461e: movw         r6, #0xc0a
00004622: ldr          r2, [pc, #0x40]
00004624: ldr          r3, [pc, #0x40]
00004626: add          r1, pc
00004628: add          r2, pc
0000462a: strd         r6, r0, [sp]
0000462e: add          r3, pc
00004630: movs         r0, #6
00004632: str          r4, [sp, #8]
00004634: blx          #0x1614
00004638: movs         r4, #0
0000463a: b            #0x4658
0000463c: ldr          r1, [pc, #0x2c]
0000463e: movs         r4, #0
00004640: ldr          r2, [pc, #0x2c]
00004642: mov.w        r0, #0xc10
00004646: ldr          r3, [pc, #0x2c]
00004648: add          r1, pc
0000464a: add          r2, pc
0000464c: strd         r0, r4, [sp]
00004650: add          r3, pc
00004652: movs         r0, #6
00004654: blx          #0x1614
00004658: mov          r0, r4
0000465a: add          sp, #0x10
0000465c: pop          {r4, r5, r6, pc}
0000465e: nop          
00004660: adds         r7, #0xb2
00004662: movs         r0, r0
00004664: subs         r0, #0xa2
00004666: movs         r0, r0
00004668: subs         r7, #0x26
0000466a: movs         r0, r0
0000466c: adds         r7, #0x90
0000466e: movs         r0, r0
00004670: subs         r4, #0x9a
00004672: movs         r0, r0
00004674: subs         r7, #4
00004676: movs         r0, r0
