00018678: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0001867c: sub          sp, #0xa4
0001867e: cbz          r0, #0x18686
00018680: cbz          r1, #0x18686
00018682: cbz          r2, #0x18686
00018684: cbnz         r3, #0x186a8
00018686: str          r1, [sp, #8]
00018688: mov.w        r4, #0x180
0001868c: str          r2, [sp, #0xc]
0001868e: str          r3, [sp, #0x10]
00018690: ldr          r1, [pc, #0x2dc] ; 0xe118
00018692: ldr          r2, [pc, #0x2e0] ; 0xfdfc
00018694: ldr          r3, [pc, #0x2e0] ; 0x16464
00018696: str          r0, [sp, #4]
00018698: movs         r0, #6
0001869a: str          r4, [sp]
0001869c: add          r1, pc
0001869e: add          r2, pc
000186a0: add          r3, pc
000186a2: blx          #0x4fb8
000186a6: b            #0x186f2
000186a8: ldr.w        r4, [r2, #0xe0]
000186ac: cbnz         r4, #0x186c4
000186ae: ldr          r1, [pc, #0x2cc] ; 0xe0f8
000186b0: mov.w        r3, #0x18a
000186b4: str          r3, [sp]
000186b6: movs         r0, #6
000186b8: ldr          r2, [pc, #0x2c4] ; 0x11f0c
000186ba: ldr          r3, [pc, #0x2c8] ; 0x16444
000186bc: add          r1, pc
000186be: add          r2, pc
000186c0: add          r3, pc
000186c2: b            #0x18710
000186c4: ldr          r3, [r1, #0xc]
000186c6: orr          r4, r3, #0x100
000186ca: ldr.w        r3, [r1, #0xb8]
000186ce: str          r4, [r1, #0xc]
000186d0: movw         r4, #0x5e90
000186d4: cmp          r3, r4
000186d6: beq          #0x186f6
000186d8: ldr          r1, [pc, #0x2ac] ; 0xe0cc
000186da: mov.w        r2, #0x192
000186de: stm.w        sp, {r2, r3, r4}
000186e2: ldr          r2, [pc, #0x2a8] ; 0x11efe
000186e4: movs         r0, #6
000186e6: ldr          r3, [pc, #0x2a8] ; 0x16418
000186e8: add          r1, pc
000186ea: add          r2, pc
000186ec: add          r3, pc
000186ee: blx          #0x4fb8
000186f2: movs         r4, #0
000186f4: b            #0x18966
000186f6: ldr.w        r4, [r1, #0xb4]
000186fa: cbnz         r4, #0x18716
000186fc: ldr          r1, [pc, #0x294] ; 0xe0aa
000186fe: movw         r0, #0x197
00018702: ldr          r2, [pc, #0x294] ; 0x11f0b
00018704: ldr          r3, [pc, #0x294] ; 0x163f6
00018706: str          r0, [sp]
00018708: movs         r0, #6
0001870a: add          r1, pc
0001870c: add          r2, pc
0001870e: add          r3, pc
00018710: blx          #0x4fb8
00018714: b            #0x18966
00018716: str.w        r3, [r1, #0xbc]
0001871a: movs         r5, #8
0001871c: str.w        r5, [r1, #0xb0]
00018720: add.w        r5, r4, #0x10
00018724: ldr.w        r6, [r2, #0xe8]
00018728: ldr.w        r7, [r2, #0xec]
0001872c: str          r6, [sp, #0x58]
0001872e: add.w        r6, r4, #0x7f0
00018732: str          r7, [sp, #0x28]
00018734: add.w        r7, r4, #0xbe0
00018738: ldr.w        r3, [r2, #0xf0]
0001873c: str          r6, [sp, #0x90]
0001873e: add.w        r6, r4, #0x2740
00018742: str          r7, [sp, #0x94]
00018744: add.w        r7, r4, #0x2f40
00018748: ldr.w        r1, [r2, #0xe4]
0001874c: adds         r6, #0x30
0001874e: str          r3, [sp, #0x5c]
00018750: adds         r7, #0x10
00018752: str          r5, [sp, #0x88]
00018754: add.w        r3, r4, #0xfd0
00018758: str          r6, [sp, #0x34]
0001875a: add.w        r5, r4, #0x17a0
0001875e: str          r7, [sp, #0x38]
00018760: add.w        r6, r4, #0x3f00
00018764: str          r1, [sp, #0x54]
00018766: add.w        r7, r4, #0x4680
0001876a: str          r3, [sp, #0x98]
0001876c: add.w        r1, r4, #0x400
00018770: str          r1, [sp, #0x8c]
00018772: adds         r5, #0x10
00018774: str          r5, [sp, #0x2c]
00018776: add.w        r3, r4, #0x3340
0001877a: str          r3, [sp, #0x9c]
0001877c: adds         r6, #0x10
0001877e: str          r6, [sp, #0x44]
00018780: adds         r7, #0x70
00018782: ldr          r6, [r4, #4]
00018784: add.w        r1, r4, #0x1f80
00018788: str          r7, [sp, #0x48]
0001878a: add.w        r5, r4, #0x3700
0001878e: ldr          r7, [sp, #0x58]
00018790: add.w        r3, r4, #0x4e80
00018794: ldr.w        r2, [r2, #0xb58]
00018798: adds         r1, #0x10
0001879a: str          r1, [sp, #0x30]
0001879c: adds         r5, #0x30
0001879e: str          r5, [sp, #0x3c]
000187a0: adds         r3, #0x50
000187a2: str          r3, [sp, #0x4c]
000187a4: add.w        r1, r4, #0x3b00
000187a8: ldr          r3, [sp, #0x54]
000187aa: add.w        r5, r4, #0x5680
000187ae: add          r6, r7
000187b0: adds         r1, #0x20
000187b2: str          r1, [sp, #0x40]
000187b4: adds         r5, #0x30
000187b6: str          r5, [sp, #0x50]
000187b8: adds         r6, #1
000187ba: subs         r5, r6, r3
000187bc: movs         r1, #1
000187be: strb         r1, [r4, #0xc]
000187c0: str          r5, [r4, #4]
000187c2: str          r2, [r4]
000187c4: ldr          r2, [sp, #0x5c]
000187c6: ldr          r1, [sp, #0x28]
000187c8: str          r2, [r4, #8]
000187ca: movs         r2, #0
000187cc: ldr          r7, [sp, #0x28]
000187ce: mov          r5, r2
000187d0: lsls         r6, r1, #2
000187d2: mov          r1, r2
000187d4: lsls         r3, r7, #3
000187d6: str          r6, [sp, #0x78]
000187d8: str          r3, [sp, #0x68]
000187da: str          r2, [sp, #0x24]
000187dc: ldr          r7, [sp, #0x3c]
000187de: ldr          r3, [sp, #0x9c]
000187e0: ldr          r6, [sp, #0x40]
000187e2: add          r7, r1
000187e4: add          r3, r1
000187e6: add          r6, r1
000187e8: str          r7, [sp, #0x80]
000187ea: str          r3, [sp, #0x7c]
000187ec: ldr          r7, [sp, #0x94]
000187ee: ldr          r3, [sp, #0x90]
000187f0: str          r6, [sp, #0x84]
000187f2: ldr          r6, [sp, #0x38]
000187f4: add          r7, r1
000187f6: add          r3, r1
000187f8: add          r6, r1
000187fa: str          r7, [sp, #0x70]
000187fc: str          r3, [sp, #0x6c]
000187fe: ldr          r7, [sp, #0x88]
00018800: ldr          r3, [sp, #0x50]
00018802: str          r6, [sp, #0x74]
00018804: ldr          r6, [sp, #0x8c]
00018806: add          r7, r1
00018808: add          r3, r2
0001880a: add          r6, r1
0001880c: str          r7, [sp, #0x60]
0001880e: str          r3, [sp, #0x20]
00018810: ldr          r7, [sp, #0x48]
00018812: ldr          r3, [sp, #0x44]
00018814: str          r6, [sp, #0x64]
00018816: ldr          r6, [sp, #0x4c]
00018818: add.w        ip, r7, r2
0001881c: add.w        r8, r3, r2
00018820: ldr          r7, [sp, #0x30]
00018822: ldr          r3, [sp, #0x2c]
00018824: add.w        lr, r6, r2
00018828: ldr          r6, [sp, #0x34]
0001882a: add.w        sl, r7, r2
0001882e: add.w        fp, r3, r2
00018832: ldr          r7, [sp, #0x24]
00018834: ldr          r3, [sp, #0x5c]
00018836: add.w        sb, r6, r2
0001883a: ldr          r6, [sp, #0x98]
0001883c: cmp          r7, r3
0001883e: add          r6, r2
00018840: str          r6, [sp, #0x1c]
00018842: beq.w        #0x1895e
00018846: movs         r3, #0
00018848: ldr          r6, [sp, #0x28]
0001884a: cmp          r3, r6
0001884c: beq          #0x1894e
0001884e: ldr          r7, [sp, #0x54]
00018850: cmp          r3, r7
00018852: blo          #0x18926
00018854: ldr          r6, [sp, #0x58]
00018856: cmp          r3, r6
00018858: bhi          #0x18926
0001885a: ldr          r7, [r0]
0001885c: adds         r0, #0x38
0001885e: ldr          r6, [sp, #0x60]
00018860: bic          r7, r7, #0xff000000
00018864: str.w        r7, [r6, r3, lsl #2]
00018868: ldr          r7, [r0, #-0x34]
0001886c: ldr          r6, [sp, #0x64]
0001886e: bic          r7, r7, #0xff000000
00018872: str.w        r7, [r6, r3, lsl #2]
00018876: ldr          r7, [r0, #-0x30]
0001887a: ldr          r6, [sp, #0x6c]
0001887c: bic          r7, r7, #0xff000000
00018880: str.w        r7, [r6, r3, lsl #2]
00018884: ldr          r7, [r0, #-0x2c]
00018888: ldr          r6, [sp, #0x70]
0001888a: bic          r7, r7, #0xff000000
0001888e: str.w        r7, [r6, r3, lsl #2]
00018892: ldr          r6, [sp, #0x1c]
00018894: ldr          r7, [r0, #-0x28]
00018898: str          r5, [r6, #4]
0001889a: str          r7, [r6]
0001889c: ldr          r7, [r0, #-0x24]
000188a0: str.w        r5, [fp, #4]
000188a4: str.w        r7, [fp]
000188a8: ldr          r6, [r0, #-0x20]
000188ac: str.w        r5, [sl, #4]
000188b0: str.w        r6, [sl]
000188b4: ldr          r7, [r0, #-0x1c]
000188b8: ldr          r6, [sp, #0x74]
000188ba: str.w        r7, [sb]
000188be: str.w        r5, [sb, #4]
000188c2: ldrh         r7, [r0, #-0x18]
000188c6: str.w        r7, [r6, r3, lsl #2]
000188ca: ldr          r6, [sp, #0x7c]
000188cc: ldrh         r7, [r0, #-0x16]
000188d0: str.w        r7, [r6, r3, lsl #2]
000188d4: ldr          r6, [sp, #0x80]
000188d6: ldrh         r7, [r0, #-0x14]
000188da: str.w        r7, [r6, r3, lsl #2]
000188de: ldrh         r7, [r0, #-0x12]
000188e2: ldr          r6, [sp, #0x84]
000188e4: str.w        r7, [r6, r3, lsl #2]
000188e8: ldr          r7, [r0, #-0x10]
000188ec: str.w        r5, [r8, #4]
000188f0: bic          r6, r7, #0xff000000
000188f4: str.w        r6, [r8]
000188f8: ldr          r7, [r0, #-0xc]
000188fc: str.w        r5, [ip, #4]
00018900: bic          r6, r7, #0xff000000
00018904: str.w        r6, [ip]
00018908: ldr          r7, [r0, #-0x8]
0001890c: str.w        r5, [lr, #4]
00018910: bic          r6, r7, #0xff000000
00018914: str.w        r6, [lr]
00018918: ldr          r7, [r0, #-0x4]
0001891c: ldr          r6, [sp, #0x20]
0001891e: bic          r7, r7, #0xff000000
00018922: str          r7, [r6]
00018924: str          r5, [r6, #4]
00018926: ldr          r7, [sp, #0x1c]
00018928: add.w        fp, fp, #8
0001892c: ldr          r6, [sp, #0x20]
0001892e: add.w        sl, sl, #8
00018932: adds         r7, #8
00018934: add.w        sb, sb, #8
00018938: str          r7, [sp, #0x1c]
0001893a: adds         r6, #8
0001893c: str          r6, [sp, #0x20]
0001893e: add.w        r8, r8, #8
00018942: add.w        ip, ip, #8
00018946: add.w        lr, lr, #8
0001894a: adds         r3, #1
0001894c: b            #0x18848
0001894e: ldr          r7, [sp, #0x24]
00018950: ldr          r3, [sp, #0x78]
00018952: ldr          r6, [sp, #0x68]
00018954: adds         r7, #1
00018956: str          r7, [sp, #0x24]
00018958: add          r1, r3
0001895a: add          r2, r6
0001895c: b            #0x187dc
0001895e: mov          r0, r4
00018960: movs         r4, #1
00018962: bl           #0x183c4
00018966: mov          r0, r4
00018968: add          sp, #0xa4
0001896a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0001896e: nop          
00018970: b            #0x18ba4
00018972: movs         r0, r0
00018974: ldc2l        p0, c0, [ip, #0]!
00018978: str          r4, [r4, #0x44]
0001897a: movs         r1, r0
0001897c: b            #0x18b70
0001897e: movs         r0, r0
00018980: subs         r4, r1, #4
00018982: movs         r1, r0
00018984: str          r4, [r0, #0x44]
00018986: movs         r1, r0
00018988: b            #0x18b24
0001898a: movs         r0, r0
0001898c: subs         r6, r7, #3
0001898e: movs         r1, r0
00018990: str          r0, [r3, #0x40]
00018992: movs         r1, r0
00018994: b            #0x18aec
00018996: movs         r0, r0
00018998: subs         r3, r1, #4
0001899a: movs         r1, r0
0001899c: str          r6, [r6, #0x3c]
0001899e: movs         r1, r0
