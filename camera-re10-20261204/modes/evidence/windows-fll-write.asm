00411110: cmp        r6, r0
00411112: bls        #0x411132
00411114: cbz        r0, #0x411132
00411116: ldr        r3, [pc, #0x1b4]
00411118: str.w      sb, [r4, #0x38]
0041111c: movs       r2, #0
0041111e: ldr        r3, [r3, #8]
00411120: movs       r1, #0
00411122: movs       r0, #4
00411124: blx        r3
00411126: ldr        r1, [pc, #0x1a0] ; 0042d0ac   4242 blinking condition
00411128: ldr        r0, [pc, #0x198]
0041112a: bl         #0x41f458
0041112e: ldr.w      r1, [r4, #0xa0]
00411132: ldrh.w     r2, [r1, #0x8a]
00411136: mov        r0, sp
00411138: mov.w      r1, #0x340
0041113c: strh       r2, [r4]
0041113e: bl         #0x40f138
00411142: ldr.w      r1, [r4, #0xa0]
00411146: ldrh.w     r2, [r1, #0x86]
0041114a: ldrh.w     r3, [r4, #0xb8]
0041114e: ldr        r6, [pc, #0x170]
00411150: movw       r7, #0x861
00411154: cmp        r3, r2
00411156: mov.w      sb, #0
0041115a: beq        #0x4111b4
0041115c: ldr        r3, [r6]
0041115e: cmp        r3, #1
00411160: beq        #0x411176
00411162: ldr        r3, [r4, #0x38]
00411164: ldr.w      r1, [r4, #0xa0]
00411168: cbz        r3, #0x411176
0041116a: ldrh.w     r2, [r1, #0x86]
0041116e: ldrh.w     r3, [r4, #0xb8]
