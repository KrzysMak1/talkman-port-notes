00005750: ldr          r1, [pc, #0xc]
00005752: movw         r2, #0xee14
00005756: add          r1, pc
00005758: str          r1, [r0, r2]
0000575a: movs         r0, #1
0000575c: bx           lr
0000575e: nop          
00005760: ldrh         r2, [r3, r0]
00005762: movs         r0, r0
