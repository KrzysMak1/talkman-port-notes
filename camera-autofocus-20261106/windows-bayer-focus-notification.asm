005120c8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
005120cc: add.w        fp, sp, #0x1c
005120d0: sub          sp, #0x1c
005120d2: str          r1, [sp, #8]
005120d4: ldr          r1, [pc, #0x9c] ; literal 0x586a50 CBayerFocusStatHandler::OnStatAvailable
005120d6: mov          r4, r0
005120d8: ldr          r0, [pc, #0x94] ; literal 0x5ed394
005120da: mov          r5, r3
005120dc: mov          r6, r2
005120de: bl           #0x426700
005120e2: cbnz         r6, #0x5120ea
005120e4: cbnz         r5, #0x5120ea
005120e6: movs         r0, #1
005120e8: b            #0x512168
005120ea: movw         r3, #0x5ef0
005120ee: ldr          r2, [r4, r3]
005120f0: cmp          r2, #4
005120f2: bne          #0x5120f8
005120f4: ldr          r0, [r4, #0x20]
005120f6: b            #0x5120fa
005120f8: ldr          r0, [r4, #0x18]
005120fa: cmp          r2, #4
005120fc: bne          #0x512102
005120fe: ldr          r1, [r4, #0x24]
00512100: b            #0x512104
00512102: ldr          r1, [r4, #0x1c]
00512104: cmp          r2, #1
00512106: bne          #0x51210c
00512108: movs         r3, #1
0051210a: str          r3, [r4, #0x28]
0051210c: ldrd         r3, sl, [r4, #0x28]
00512110: ldrd         lr, r7, [r4, #0x30]
00512114: ldrd         r8, sb, [r4, #0x10]
00512118: str          r3, [sp, #0x14]
0051211a: ldr          r3, [r4, #0xc]
0051211c: str          r3, [sp, #0x10]
0051211e: ldr          r3, [r4, #8]
00512120: adds         r4, #0x38
00512122: str          r3, [sp, #0xc]
00512124: ldr          r3, [r4, #0x28]
00512126: cbnz         r3, #0x512130
00512128: ldr          r3, [r4, #0x2c]
0051212a: cbnz         r3, #0x512130
0051212c: movs         r3, #0
0051212e: b            #0x512132
00512130: movs         r3, #1
00512132: cbnz         r3, #0x512160
00512134: ldr          r3, [sp, #8]
00512136: strd         r0, r1, [r4, #0x18]
0051213a: str          r2, [sp]
0051213c: str          r3, [r4, #4]
0051213e: ldr          r3, [sp, #0xc]
00512140: mov          r2, lr
00512142: mov          r0, r4
00512144: str          r3, [r4, #8]
00512146: ldr          r3, [sp, #0x10]
00512148: strd         sl, r6, [r4, #0x24]
0051214c: strd         r8, sb, [r4, #0x10]
00512150: str          r3, [r4, #0xc]
00512152: ldr          r3, [sp, #0x14]
00512154: str          r5, [r4, #0x2c]
00512156: str          r3, [r4, #0x20]
00512158: mov          r3, r7
0051215a: bl           #0x511e38
0051215e: b            #0x512162
00512160: movs         r0, #0x20
00512162: cbnz         r0, #0x512168
00512164: ldr          r3, [sp, #0x40]
00512166: str          r4, [r3]
00512168: add          sp, #0x1c
0051216a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
