00536700: strd     r3, r3, [sp, #0x38]
00536704: strd     r3, r3, [sp, #0x30]
00536708: strd     r3, r3, [sp, #0x28]
0053670c: strd     r3, r3, [sp, #0x20]
00536710: strd     r3, r3, [sp, #0x18]
00536714: mov      sl, r3
00536716: mov      lr, r3
00536718: strd     r4, r3, [sp, #0x10]
0053671c: mov      r8, r3
0053671e: cbnz     r1, #0x53675c
00536720: cmp      r7, #0
00536722: bne.w    #0x536cdc
00536726: ldr      r3, [sp, #0x78]
00536728: cmp      r3, #0
0053672a: bne.w    #0x536cdc
0053672e: ldrb.w   r3, [sb, #0x14]
00536732: cmp      r3, #0
00536734: beq.w    #0x536cd4
00536738: ldr.w    r2, [sb, #0x10]
0053673c: ldr.w    r1, [sb, #8]
00536740: movs     r3, #0
00536742: str      r3, [sp, #8]
00536744: add      r3, sp, #8
00536746: mov      r0, sb
00536748: bl       #0x537a78
0053674c: movs     r3, #0
0053674e: strb.w   r3, [sb, #0x14]
00536752: strd     r3, r3, [sb, #8]
00536756: str.w    r3, [sb, #0x10]
0053675a: b        #0x536cd6
0053675c: ldr.w    sl, [sp, #8]
00536760: add      r1, sp, #0x10
00536762: ldr.w    r3, [sl]
00536766: mov      r0, sl
00536768: ldr      r3, [r3, #4]
0053676a: blx      r3
0053676c: ldr      r3, [sp, #0x10]
0053676e: movw     r2, #0x67b8
00536772: cmp      r0, #0
00536774: and.w    r4, r3, r2
00536778: str      r4, [sp, #0x10]
0053677a: bne.w    #0x536990
0053677e: cmp      r4, #0
