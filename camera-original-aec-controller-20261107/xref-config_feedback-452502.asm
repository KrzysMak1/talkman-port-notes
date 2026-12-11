004524d0: str.w        r3, [r2, #0x6d0]
004524d4: ldr          r3, [r0, #0x34]
004524d6: str.w        r3, [r2, #0x6bc]
004524da: ldr          r3, [r0, #0x40]
004524dc: str.w        r3, [r2, #0x6c8]
004524e0: ldr          r3, [r0, #0x4c]
004524e2: str.w        r3, [r2, #0x6d4]
004524e6: ldr.w        r2, [r8, #4]
004524ea: ldr          r3, [r2, #0x78]
004524ec: adds         r3, r3, #1
004524ee: movs         r4, #0
004524f0: str.w        r4, [r2, #0x94]
004524f4: str          r3, [r2, #0x78]
004524f6: ldr.w        r3, [r8, #0x14]
004524fa: add.w        r1, r3, #8
004524fe: ldr.w        r0, [r8, #4]
00452502: bl           #0x4960f0
00452506: ldr.w        r2, [r8, #4]
0045250a: mov.w        sb, #0x194
0045250e: mov.w        sl, #0x258
00452512: ldrb.w       r3, [r2, #0xa4]
00452516: cmp          r3, #0
00452518: beq.w        #0x452696
0045251c: ldr          r3, [r2, #0x4c]
