00496670: push.w       {r4, r5, fp, lr}
00496674: add.w        fp, sp, #8
00496678: ldrb.w       r3, [r0, #0xb0]
0049667c: movs         r5, #1
0049667e: movs         r4, #0
00496680: str          r5, [r0, #0x48]
00496682: cbz          r3, #0x4966a6
00496684: ldrb         r3, [r0, #0x12]
00496686: cbnz         r3, #0x496698
00496688: strb.w       r4, [r0, #0x38]
0049668c: strb.w       r5, [r0, #0x3a]
00496690: strb         r4, [r0, #0x10]
00496692: strb.w       r5, [r0, #0xaf]
00496696: strb         r5, [r0, #0x12]
00496698: ldrb.w       r3, [r0, #0xaf]
0049669c: cbnz         r3, #0x4966d0
0049669e: strb         r4, [r0, #0x12]
004966a0: strb.w       r4, [r0, #0xb0]
004966a4: b            #0x4966d0
004966a6: movs         r3, #2
004966a8: str          r3, [r0, #0x48]
004966aa: ldr          r3, [r0, #0x44]
004966ac: cmp          r3, #1
004966ae: bne          #0x4966d0
004966b0: strb.w       r4, [r0, #0x3a]
004966b4: ldr.w        r3, [r1, #0xb44]
004966b8: cmp          r3, #2
004966ba: beq          #0x4966c0
004966bc: cmp          r3, #3
004966be: bne          #0x4966cc
004966c0: ldrb.w       r3, [r0, #0x37]
004966c4: cbnz         r3, #0x4966cc
004966c6: strb.w       r5, [r0, #0x38]
004966ca: b            #0x4966d0
004966cc: strb.w       r4, [r0, #0x38]
004966d0: ldr          r3, [r0, #0x44]
004966d2: cbnz         r3, #0x4966f6
004966d4: ldr          r2, [r0, #0x4c]
004966d6: cmp          r2, #8
004966d8: bhi          #0x4966f6
004966da: tbb          [pc, r2]
004966de: lsls         r6, r1, #0x14
004966e0: lsrs         r4, r1, #0x10
004966e2: adds         r0, #0xc
004966e4: lsrs         r4, r1, #0x10
004966e6: rsbs         r2, r0, #0
004966e8: ldrb.w       r3, [r0, #0xad]
004966ec: cbnz         r3, #0x4966fa
004966ee: movs         r3, #5
004966f0: str          r3, [r0, #0x4c]
004966f2: strb.w       r5, [r0, #0x38]
004966f6: strb.w       r4, [r0, #0x3a]
004966fa: ldrb.w       r3, [r0, #0xb4]
004966fe: movs         r1, #0xff
00496700: strb         r4, [r0, #8]
00496702: strb         r4, [r0, #0x18]
00496704: strb.w       r4, [r0, #0x2c]
00496708: strb.w       r4, [r0, #0x24]
0049670c: strb.w       r4, [r0, #0x34]
00496710: cbnz         r3, #0x49671a
00496712: ldr          r3, [r0, #0x6c]
00496714: cmp          r3, #3
00496716: bhs          #0x49671a
00496718: strb         r1, [r0, #8]
0049671a: ldr.w        r2, [r0, #0x80]
0049671e: cmp          r2, #0x14
00496720: bhs          #0x49672e
00496722: ldr.w        r3, [r0, #0x84]
00496726: cmp          r3, #3
00496728: bhs          #0x49672e
0049672a: strb.w       r1, [r0, #0x34]
0049672e: ldr.w        r3, [r0, #0xa0]
00496732: cmp          r2, r3
00496734: bhs          #0x49673a
00496736: strb.w       r1, [r0, #0x34]
0049673a: pop.w        {r4, r5, fp, pc}
0049673e: ldr.w        r3, [r1, #0xb44]
00496742: cmp          r3, #4
00496744: beq          #0x496754
00496746: cmp          r3, #5
00496748: beq          #0x496754
0049674a: cmp          r3, #7
0049674c: beq          #0x496754
0049674e: strb.w       r5, [r0, #0x38]
00496752: b            #0x4966f6
00496754: movs         r3, #8
00496756: str          r3, [r0, #0x4c]
00496758: strb.w       r5, [r0, #0x3a]
0049675c: strb.w       r4, [r0, #0x38]
00496760: b            #0x4966fa
00496762: movs         r3, #4
00496764: str          r3, [r0, #0x48]
00496766: b            #0x4966fa
