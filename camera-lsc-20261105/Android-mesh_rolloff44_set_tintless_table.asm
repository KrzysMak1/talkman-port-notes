00005008: push.w       {r4, r5, r6, r7, r8, lr}
0000500c: sub          sp, #0x10
0000500e: mov          r4, r0
00005010: mov          r6, r1
00005012: cbz          r4, #0x504a
00005014: cbz          r6, #0x504a
00005016: movw         r0, #0x312c
0000501a: ldr          r7, [r4, r0]
0000501c: cbz          r7, #0x5068
0000501e: add.w        r8, r4, #0x10
00005022: mov          r0, r8
00005024: blx          #0x1794
00005028: movw         r0, #0xcb64
0000502c: movs         r5, #1
0000502e: str          r5, [r7, r0]
00005030: movw         r0, #0xcb68
00005034: add          r0, r7
00005036: mov          r1, r6
00005038: movw         r2, #0xdd4
0000503c: blx          #0x17f4
00005040: mov          r0, r8
00005042: str          r5, [r4, #0x48]
00005044: blx          #0x17a0
00005048: b            #0x5084
0000504a: ldr          r1, [pc, #0x40]
0000504c: movw         r0, #0xd39
00005050: ldr          r2, [pc, #0x3c]
00005052: ldr          r3, [pc, #0x40]
00005054: add          r1, pc
00005056: add          r2, pc
00005058: stm.w        sp, {r0, r4, r6}
0000505c: add          r3, pc
0000505e: movs         r0, #6
00005060: blx          #0x1614
00005064: movs         r5, #0
00005066: b            #0x5084
00005068: ldr          r1, [pc, #0x2c]
0000506a: movs         r5, #0
0000506c: ldr          r2, [pc, #0x2c]
0000506e: movw         r0, #0xd3f
00005072: ldr          r3, [pc, #0x2c]
00005074: add          r1, pc
00005076: add          r2, pc
00005078: strd         r0, r5, [sp]
0000507c: add          r3, pc
0000507e: movs         r0, #6
00005080: blx          #0x1614
00005084: mov          r0, r5
00005086: add          sp, #0x10
00005088: pop.w        {r4, r5, r6, r7, r8, pc}
0000508c: cmp          r5, #0x84
0000508e: movs         r0, r0
00005090: cmp          r6, #0x74
00005092: movs         r0, r0
00005094: adds         r6, #0x27
00005096: movs         r0, r0
00005098: cmp          r5, #0x64
0000509a: movs         r0, r0
0000509c: adds         r2, #0x6e
0000509e: movs         r0, r0
000050a0: adds         r6, #7
000050a2: movs         r0, r0
