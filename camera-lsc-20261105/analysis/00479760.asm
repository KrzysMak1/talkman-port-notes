00479760: push.w       {fp, lr}
00479764: mov          fp, sp
00479766: movs         r3, #0
00479768: strd         r3, r3, [r1]
0047976c: ldr          r3, [pc, #0x70] ; literal 0x10400009
0047976e: str          r3, [r1, #8]
00479770: ldr          r3, [r1]
00479772: add.w        r3, r3, r3, lsl #1
00479776: add.w        r2, r1, r3, lsl #2
0047977a: ldr          r3, [pc, #0x60] ; literal 0x10500001
0047977c: str          r3, [r2, #0xc]
0047977e: ldr          r3, [r1]
00479780: movs         r2, #0x1c
00479782: add.w        r3, r3, r3, lsl #1
00479786: add.w        r3, r1, r3, lsl #2
0047978a: str          r2, [r3, #0x10]
0047978c: ldr          r3, [r1]
0047978e: adds         r3, r3, #1
00479790: str          r3, [r1]
00479792: cmp          r3, #0xa
00479794: bhs          #0x4797ca
00479796: add.w        r3, r3, r3, lsl #1
0047979a: add.w        r2, r1, r3, lsl #2
0047979e: ldr          r3, [pc, #0x38] ; literal 0x1040000a
004797a0: str          r3, [r2, #8]
004797a2: ldr          r3, [r1]
004797a4: add.w        r3, r3, r3, lsl #1
004797a8: add.w        r2, r1, r3, lsl #2
004797ac: ldr          r3, [pc, #0x24] ; literal 0x10500002
004797ae: str          r3, [r2, #0xc]
004797b0: ldr          r3, [r1]
004797b2: movs         r2, #0xa
004797b4: add.w        r3, r3, r3, lsl #1
004797b8: add.w        r3, r1, r3, lsl #2
004797bc: str          r2, [r3, #0x10]
004797be: ldr          r3, [r1]
004797c0: adds         r3, r3, #1
004797c2: str          r3, [r1]
004797c4: movs         r0, #0
004797c6: pop.w        {fp, pc}
004797ca: mvn          r0, #0x104
004797ce: pop.w        {fp, pc}
