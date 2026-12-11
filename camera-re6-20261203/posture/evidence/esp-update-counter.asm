004018e8: push.w   {fp, lr}
004018ec: mov      fp, sp
004018ee: movw     r2, #0x42a9
004018f2: movt     r2, #0x40 ; =004042a9 .data:004042a9
004018f6: ldrb     r3, [r2]
004018f8: cbnz     r3, #0x40193e
004018fa: movw     r3, #0x4310
004018fe: movt     r3, #0x40 ; =00404310 .data:00404310
00401902: vldr     s0, [pc, #0x4c]
00401906: movs     r1, #0
00401908: strd     r1, r1, [r3]
0040190c: vstr     s0, [r3, #8]
00401910: vstr     s0, [r3, #0xc]
00401914: vstr     s0, [r3, #0x10]
00401918: str      r1, [r3, #0x14]
0040191a: vstr     s0, [r3, #0x18]
0040191e: vstr     s0, [r3, #0x1c]
00401922: vstr     s0, [r3, #0x20]
00401926: strd     r1, r1, [r3, #0x24]
0040192a: strb.w   r1, [r3, #0x2c]
0040192e: movs     r1, #0x64
00401930: str      r1, [r3, #0x34]
00401932: movs     r1, #1
00401934: strb     r1, [r2]
00401936: movs     r2, #1
00401938: str      r2, [r3, #0x30]
0040193a: pop.w    {fp, pc}
0040193e: movw     r2, #0x4310
00401942: movt     r2, #0x40 ; =00404310 .data:00404310
00401946: ldr      r3, [r2, #0x30]
00401948: adds     r3, r3, #1
0040194a: str      r3, [r2, #0x30]
0040194c: pop.w    {fp, pc}
