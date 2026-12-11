004748a0: movs     r5, r3
004748a2: asrs     r0, r0, #1
004748a4: movs     r2, r2
004748a6: asrs     r0, r2, #1
004748a8: push.w   {fp, lr}
004748ac: mov      fp, sp
004748ae: movw     r3, #0x2030
004748b2: movt     r3, #0x5a ; =005a2030 .rdata:005a2030
004748b6: ldr      r2, [pc, #0x24] ; =7370694e 
004748b8: movs     r1, #8
004748ba: ldr      r3, [r3]
004748bc: mov.w    r0, #0x200
004748c0: blx      r3
004748c2: cbz      r0, #0x4748d6
004748c4: movs     r3, #0
004748c6: str      r3, [r0, #4]
004748c8: movw     r3, #0x9c30
004748cc: movt     r3, #0x5e ; =005e9c30 .rdata:005e9c30
004748d0: str      r3, [r0]
004748d2: pop.w    {fp, pc}
004748d6: movs     r0, #0
004748d8: pop.w    {fp, pc}
004748dc: ldr      r6, [r1, #0x14]
004748de: strb     r0, [r6, #0xd]
004748e0: push.w   {r3, r4, fp, lr}
004748e4: add.w    fp, sp, #8
004748e8: movs     r3, #0
004748ea: strd     r3, r3, [r1]
004748ee: ldr      r3, [pc, #0xe4] ; =10400009 
004748f0: movs     r0, #0x24
004748f2: str      r3, [r1, #8]
004748f4: ldr      r3, [r1]
004748f6: add.w    r3, r3, r3, lsl #1
004748fa: add.w    r2, r1, r3, lsl #2
004748fe: ldr      r3, [pc, #0xd0] ; =10500018 
00474900: str      r3, [r2, #0xc]
00474902: ldr      r3, [r1]
00474904: add.w    r3, r3, r3, lsl #1
00474908: add.w    r3, r1, r3, lsl #2
0047490c: str      r0, [r3, #0x10]
0047490e: ldr      r3, [r1]
00474910: adds     r3, r3, #1
00474912: str      r3, [r1]
00474914: cmp      r3, #0xa
00474916: bhs      #0x4749b2
00474918: add.w    r3, r3, r3, lsl #1
0047491c: add.w    r2, r1, r3, lsl #2
00474920: ldr      r3, [pc, #0xa8] ; =1040000b 
00474922: str      r3, [r2, #8]
00474924: ldr      r3, [r1]
00474926: add.w    r3, r3, r3, lsl #1
0047492a: add.w    r2, r1, r3, lsl #2
0047492e: ldr      r3, [pc, #0x98] ; =1050001a 
00474930: str      r3, [r2, #0xc]
00474932: ldr      r3, [r1]
00474934: add.w    r3, r3, r3, lsl #1
00474938: add.w    r3, r1, r3, lsl #2
0047493c: str      r0, [r3, #0x10]
0047493e: ldr      r3, [r1]
00474940: adds     r3, r3, #1
00474942: str      r3, [r1]
00474944: cmp      r3, #0xa
00474946: bhs      #0x4749aa
00474948: add.w    r3, r3, r3, lsl #1
0047494c: add.w    r2, r1, r3, lsl #2
00474950: ldr      r3, [pc, #0x70] ; =1040000a 
00474952: ldr      r0, [pc, #0x6c] ; =10500003 
00474954: movs     r4, #0x16
00474956: str      r3, [r2, #8]
00474958: ldr      r3, [r1]
0047495a: add.w    r3, r3, r3, lsl #1
0047495e: add.w    r3, r1, r3, lsl #2
00474962: str      r0, [r3, #0xc]
00474964: ldr      r3, [r1]
00474966: add.w    r3, r3, r3, lsl #1
0047496a: add.w    r3, r1, r3, lsl #2
0047496e: str      r4, [r3, #0x10]
00474970: ldr      r3, [r1]
00474972: adds     r3, r3, #1
00474974: str      r3, [r1]
00474976: cmp      r3, #0xa
00474978: bhs      #0x4749aa
0047497a: add.w    r3, r3, r3, lsl #1
0047497e: add.w    r2, r1, r3, lsl #2
00474982: ldr      r3, [pc, #0x38] ; =1040000c 
00474984: str      r3, [r2, #8]
00474986: ldr      r3, [r1]
00474988: add.w    r3, r3, r3, lsl #1
0047498c: add.w    r3, r1, r3, lsl #2
00474990: str      r0, [r3, #0xc]
00474992: ldr      r3, [r1]
00474994: add.w    r3, r3, r3, lsl #1
00474998: add.w    r3, r1, r3, lsl #2
0047499c: str      r4, [r3, #0x10]
0047499e: ldr      r3, [r1]
004749a0: adds     r3, r3, #1
004749a2: str      r3, [r1]
004749a4: movs     r0, #0
004749a6: pop.w    {r3, r4, fp, pc}
004749aa: mvn      r0, #0x104
004749ae: pop.w    {r3, r4, fp, pc}
004749b2: mvn      r0, #0x104
004749b6: pop.w    {r3, r4, fp, pc}
004749ba: trap     
004749bc: movs     r4, r1
004749be: asrs     r0, r0, #1
004749c0: movs     r3, r0
004749c2: asrs     r0, r2, #1
004749c4: movs     r2, r1
004749c6: asrs     r0, r0, #1
004749c8: movs     r2, r3
004749ca: asrs     r0, r2, #1
004749cc: movs     r3, r1
004749ce: asrs     r0, r0, #1
004749d0: movs     r0, r3
004749d2: asrs     r0, r2, #1
004749d4: movs     r1, r1
004749d6: asrs     r0, r0, #1
004749d8: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
004749dc: add.w    fp, sp, #0x18
004749e0: mov      r4, r1
004749e2: ldr      r3, [r4, #4]
004749e4: mov.w    r8, #1
004749e8: ldr      r2, [pc, #0x12c] ; =10500018 
004749ea: ldr      r1, [pc, #0x128] ; =10400009 
004749ec: orr.w    r3, r3, r8
004749f0: str      r3, [r4, #4]
004749f2: movs     r3, #0x24
004749f4: mov      r0, r4
004749f6: bl       #0x46bcb4
004749fa: mov      r7, r0
004749fc: cbnz     r7, #0x474a06
004749fe: mvn      r0, #0x106
00474a02: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
00474a06: ldr      r2, [pc, #0x108] ; =1050001a 
00474a08: ldr      r1, [pc, #0x100] ; =1040000b 
00474a0a: movs     r3, #0x24
00474a0c: mov      r0, r4
00474a0e: bl       #0x46bcb4
00474a12: mov      r6, r0
00474a14: cmp      r6, #0
00474a16: beq      #0x4749fe
00474a18: ldr      r1, [pc, #0xec] ; =1040000a 
00474a1a: ldr      r2, [pc, #0xe8] ; =10500003 
00474a1c: movs     r3, #0x16
00474a1e: mov      r0, r4
