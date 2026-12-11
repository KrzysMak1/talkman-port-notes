000076b4: push.w       {r4, r5, r6, r7, r8, sb, sl, lr}
000076b8: sub.w        sp, sp, #0xca0
000076bc: sub          sp, #8
000076be: mov          r4, r0
000076c0: ldr          r0, [pc, #0x350] ; 0x3739e
000076c2: mov          r6, r1
000076c4: ldr          r1, [pc, #0x350] ; 0x27ec8
000076c6: add          r0, pc
000076c8: mov          r8, r2
000076ca: ldr          r2, [pc, #0x350] ; 0x27ee5
000076cc: add          r1, pc
000076ce: ldr          r0, [r0]
000076d0: mov          r3, r6
000076d2: add          r2, pc
000076d4: ldr          r0, [r0]
000076d6: str.w        r0, [sp, #0xca4]
000076da: movs         r0, #4
000076dc: blx          #0x5e58
000076e0: cmp          r6, #0x7f
000076e2: bgt          #0x771c
000076e4: cmp          r6, #0xf
000076e6: bgt          #0x7744
000076e8: subs         r0, r6, #1
000076ea: cmp          r0, #7
000076ec: bhi.w        #0x79c2
000076f0: tbh          [pc, r0, lsl #1]
000076f4: movs         r0, r1
000076f6: lsls         r6, r5, #1
000076f8: lsls         r7, r4, #5
000076fa: lsls         r5, r6, #1
000076fc: lsls         r7, r4, #5
000076fe: lsls         r7, r4, #5
00007700: lsls         r7, r4, #5
00007702: lsls         r1, r2, #2
00007704: movw         r0, #0x4cb8
00007708: ldr          r1, [r4, r0]
0000770a: orr          r1, r1, #1
0000770e: str          r1, [r4, r0]
00007710: movw         r1, #0x4cbc
00007714: ldr.w        r0, [r8]
00007718: str          r0, [r4, r1]
0000771a: b            #0x79c2
0000771c: cmp.w        r6, #0x800
00007720: bge          #0x7772
00007722: cmp          r6, #0x80
00007724: beq.w        #0x787a
00007728: cmp.w        r6, #0x100
0000772c: beq.w        #0x7888
00007730: cmp.w        r6, #0x400
00007734: itttt        eq
00007736: movweq       r0, #0x4cb8
0000773a: ldreq        r1, [r4, r0]
0000773c: orreq        r1, r1, #0x400
00007740: streq        r1, [r4, r0]
00007742: b            #0x79c2
00007744: cmp          r6, #0x10
00007746: beq.w        #0x78a4
0000774a: cmp          r6, #0x20
0000774c: beq.w        #0x7910
00007750: cmp          r6, #0x40
00007752: bne.w        #0x79c2
00007756: movw         r0, #0x4cb8
0000775a: movs         r2, #0x4c
0000775c: ldr          r1, [r4, r0]
0000775e: orr          r1, r1, #0x40
00007762: str          r1, [r4, r0]
00007764: movw         r0, #0x4df0
00007768: add          r0, r4
0000776a: mov          r1, r8
0000776c: blx          #0x5e7c
00007770: b            #0x79c2
00007772: beq.w        #0x7946
00007776: cmp.w        r6, #0x1000
0000777a: beq.w        #0x7974
0000777e: cmp.w        r6, #0x2000
00007782: bne.w        #0x79c2
00007786: mov          r0, r4
00007788: blx          #0x5ed0
0000778c: cmp          r0, #0
0000778e: beq.w        #0x79b0
00007792: movw         r0, #0x569c
00007796: movw         r1, #0x5a44
0000779a: add          r0, r4
0000779c: add          r1, r4
0000779e: mov.w        r2, #0x28c
000077a2: mov.w        r5, #0x28c
000077a6: blx          #0x5e7c
000077aa: movw         r0, #0x5928
000077ae: ldr          r1, [pc, #0x270] ; 0x27ecb
000077b0: str          r5, [r4, r0]
000077b2: movw         r0, #0x4cb8
000077b6: add          r1, pc
000077b8: ldr          r3, [r4, r0]
000077ba: ldr          r2, [pc, #0x268] ; 0x27df5
000077bc: orr          r3, r3, #0x2000
000077c0: str          r3, [r4, r0]
000077c2: add          r2, pc
000077c4: movs         r0, #4
000077c6: mov.w        r3, #0x28c
000077ca: blx          #0x5e58
000077ce: b            #0x79c2
000077d0: movw         r0, #0x4cb8
000077d4: ldr          r1, [r4, r0]
000077d6: orr          r1, r1, #2
000077da: str          r1, [r4, r0]
000077dc: b            #0x79c2
000077de: movw         r0, #0x4cb8
000077e2: ldr          r1, [r4, r0]
000077e4: orr          r1, r1, #4
000077e8: str          r1, [r4, r0]
000077ea: movw         r0, #0x4dc0
000077ee: add          r0, r4
000077f0: ldm.w        r8!, {r1, r2, r3, r5, r6, r7}
000077f4: stm          r0!, {r1, r2, r3, r5, r6, r7}
000077f6: ldm.w        r8, {r1, r2, r3, r5, r6, r7}
000077fa: stm          r0!, {r1, r2, r3, r5, r6, r7}
000077fc: movw         r0, #0x5a34
00007800: movw         r1, #0x5698
00007804: ldr          r0, [r4, r0]
00007806: str          r0, [r4, r1]
00007808: movw         r0, #0x8794
0000780c: ldr          r0, [r4, r0]
0000780e: movw         r1, #0x592c
00007812: str          r0, [r4, r1]
00007814: b            #0x79c2
00007816: add          r0, sp, #0x10
00007818: mov.w        r1, #0xc90
0000781c: blx          #0x5d68
00007820: movs         r0, #8
00007822: str          r0, [sp, #0x18]
00007824: vldr         d16, [r8]
00007828: ldr.w        r0, [r8, #8]
0000782c: str          r0, [sp, #0x48]
0000782e: movw         r0, #0x8794
00007832: vstr         d16, [sp, #0x40]
00007836: ldr          r0, [r4, r0]
00007838: str.w        r0, [sp, #0xc8c]
0000783c: movw         r0, #0x596c
00007840: ldr          r2, [r4, r0]
00007842: cmp          r2, #0
00007844: beq.w        #0x7982
00007848: movw         r0, #0x5968
0000784c: ldr          r1, [r4, r0]
0000784e: cmp          r1, #0
00007850: beq.w        #0x7982
00007854: add          r0, sp, #0x10
00007856: blx          r2
00007858: cmp          r0, #0
0000785a: beq.w        #0x79f4
0000785e: movw         r0, #0x3d68
00007862: ldr          r1, [pc, #0x1dc] ; 0x27d66
00007864: ldr          r2, [pc, #0x1dc] ; 0x27d49
00007866: ldr          r3, [r4, r0]
00007868: movw         r0, #0x10d4
0000786c: add          r1, pc
0000786e: add          r2, pc
00007870: str          r3, [r4, r0]
00007872: movs         r0, #4
00007874: blx          #0x5e58
00007878: b            #0x79c2
0000787a: movw         r0, #0x4cb8
0000787e: ldr          r1, [r4, r0]
00007880: orr          r1, r1, #0x80
00007884: str          r1, [r4, r0]
00007886: b            #0x79c2
00007888: movw         r0, #0x4cb8
0000788c: movs         r2, #0xf8
0000788e: ldr          r1, [r4, r0]
00007890: orr          r1, r1, #0x100
00007894: str          r1, [r4, r0]
00007896: movw         r0, #0x54ec
0000789a: add          r0, r4
0000789c: mov          r1, r8
0000789e: blx          #0x5e7c
000078a2: b            #0x79c2
000078a4: add          r6, sp, #0x10
000078a6: mov.w        r1, #0xc90
000078aa: mov          r0, r6
000078ac: blx          #0x5d68
000078b0: movs         r0, #0x10
000078b2: mov          r1, r8
000078b4: str          r0, [sp, #0x18]
000078b6: add.w        r0, r6, #0x3c
000078ba: movs         r2, #0xd4
000078bc: blx          #0x5e7c
000078c0: movw         r0, #0x10d4
000078c4: ldr          r1, [pc, #0x164] ; 0x27d79
000078c6: ldr          r0, [r4, r0]
000078c8: ldr          r2, [pc, #0x164] ; 0x27ce5
000078ca: str          r0, [sp, #0x58]
000078cc: add          r1, pc
000078ce: ldrd         r3, r0, [sp, #0x4c]
000078d2: add          r2, pc
000078d4: ldr          r6, [sp, #0x54]
000078d6: ldr          r5, [sp, #0x5c]
000078d8: strd         r6, r0, [sp]
000078dc: movs         r0, #4
000078de: str          r5, [sp, #8]
000078e0: blx          #0x5e58
000078e4: movw         r0, #0x8794
000078e8: ldr          r0, [r4, r0]
000078ea: str.w        r0, [sp, #0xc8c]
000078ee: movw         r0, #0x596c
000078f2: ldr          r2, [r4, r0]
000078f4: cmp          r2, #0
000078f6: beq          #0x7994
000078f8: movw         r0, #0x5968
000078fc: ldr          r1, [r4, r0]
000078fe: cmp          r1, #0
00007900: beq          #0x7994
00007902: add          r0, sp, #0x10
00007904: blx          r2
00007906: mov          r1, r0
00007908: mov          r0, r4
0000790a: blx          #0x5edc
0000790e: b            #0x79c2
00007910: movw         r0, #0x4cb8
00007914: ldr          r1, [r4, r0]
00007916: orr          r1, r1, #0x20
0000791a: str          r1, [r4, r0]
0000791c: movw         r0, #0x3d5c
00007920: add          r0, r4
00007922: movw         r1, #0x3d68
00007926: vld1.32      {d16, d17}, [r0]
0000792a: adds         r0, r4, r1
0000792c: movw         r1, #0x4cd0
00007930: vld1.32      {d18, d19}, [r0]
00007934: adds         r0, r4, r1
00007936: vst1.32      {d18, d19}, [r0]
0000793a: movw         r0, #0x4cc4
0000793e: add          r0, r4
00007940: vst1.32      {d16, d17}, [r0]
00007944: b            #0x79c2
00007946: cmp.w        r8, #0
0000794a: beq          #0x7960
0000794c: movw         r0, #0x55f4
00007950: ldr.w        r2, [r8, #4]
00007954: ldr.w        r1, [r8]
00007958: str          r2, [r4, r0]
0000795a: movw         r0, #0x55f0
0000795e: str          r1, [r4, r0]
00007960: movw         r0, #0x4cb8
00007964: ldr          r1, [r4, r0]
00007966: orr          r1, r1, #0x800
0000796a: str          r1, [r4, r0]
0000796c: mov          r0, r4
0000796e: blx          #0x5ee8
00007972: b            #0x79c2
00007974: movw         r0, #0x4cb8
00007978: ldr          r1, [r4, r0]
0000797a: orr          r1, r1, #0x1000
0000797e: str          r1, [r4, r0]
00007980: b            #0x79c2
00007982: ldr          r1, [pc, #0xd0] ; 0x27330
00007984: movw         r0, #0x4b2
00007988: ldr          r2, [pc, #0xcc] ; 0x27c88
0000798a: ldr          r3, [pc, #0xd0] ; 0x27c27
0000798c: add          r1, pc
0000798e: add          r2, pc
00007990: add          r3, pc
00007992: b            #0x79a4
00007994: ldr          r1, [pc, #0x9c] ; 0x2731e
00007996: movw         r0, #0x4d9
0000799a: ldr          r2, [pc, #0x9c] ; 0x27c76
0000799c: ldr          r3, [pc, #0x9c] ; 0x27c15
0000799e: add          r1, pc
000079a0: add          r2, pc
000079a2: add          r3, pc
000079a4: strd         r0, r3, [sp]
000079a8: movs         r0, #6
000079aa: blx          #0x5d98
000079ae: b            #0x79c2
000079b0: ldr          r1, [pc, #0x74] ; 0x27ceb
000079b2: movw         r0, #0x5928
000079b6: movs         r2, #0
000079b8: add          r1, pc
000079ba: str          r2, [r4, r0]
000079bc: movs         r0, #4
000079be: blx          #0x5e58
000079c2: movw         r0, #0x4cb4
000079c6: movs         r1, #1
000079c8: str          r1, [r4, r0]
000079ca: mov.w        r0, #0x10a0
000079ce: movw         r1, #0x5690
000079d2: ldr          r0, [r4, r0]
000079d4: str          r0, [r4, r1]
000079d6: ldr          r0, [pc, #0x88] ; 0x37088
000079d8: ldr.w        r1, [sp, #0xca4]
000079dc: add          r0, pc
000079de: ldr          r0, [r0]
000079e0: ldr          r0, [r0]
000079e2: subs         r0, r0, r1
000079e4: ittt         eq
000079e6: addeq.w      sp, sp, #0xca0
000079ea: addeq        sp, #8
000079ec: popeq.w      {r4, r5, r6, r7, r8, sb, sl, pc}
000079f0: blx          #0x5e34
000079f4: ldr          r3, [pc, #0x58] ; 0x27bb5
000079f6: movw         r0, #0x10d4
000079fa: ldr          r1, [pc, #0x4c] ; 0x272b6
000079fc: movw         r6, #0x4ae
00007a00: ldr          r2, [pc, #0x48] ; 0x27be0
00007a02: add          r3, pc
00007a04: ldr          r0, [r4, r0]
00007a06: add          r1, pc
00007a08: strd         r6, r3, [sp]
00007a0c: add          r2, pc
00007a0e: str          r0, [sp, #8]
00007a10: b            #0x79a8
00007a12: nop          
00007a14: strb         r6, [r3, #0xe]
00007a16: movs         r3, r0
00007a18: ldrb         r0, [r1, #0x1b]
00007a1a: movs         r2, r0
00007a1c: ldrb         r5, [r4, #0x1b]
00007a1e: movs         r2, r0
00007a20: ldrb         r3, [r1, #0x1b]
00007a22: movs         r2, r0
00007a24: ldrb         r5, [r6, #0x17]
00007a26: movs         r2, r0
00007a28: ldrb         r3, [r5, #0x13]
00007a2a: movs         r2, r0
00007a2c: ldrb         r1, [r7, #0x15]
00007a2e: movs         r2, r0
00007a30: ldrb         r5, [r4, #0x13]
00007a32: movs         r2, r0
00007a34: strb         r6, [r3, #0xc]
00007a36: movs         r2, r0
00007a38: ldrb         r6, [r6, #0x11]
00007a3a: movs         r2, r0
00007a3c: ldrb         r5, [r2, #0x10]
00007a3e: movs         r2, r0
00007a40: ldrb         r6, [r4, #0x15]
00007a42: movs         r2, r0
00007a44: ldrb         r1, [r1, #0x15]
00007a46: movs         r2, r0
00007a48: strb         r6, [r6, #0xa]
00007a4a: movs         r2, r0
00007a4c: ldrb         r0, [r4, #0xf]
00007a4e: movs         r2, r0
00007a50: ldrb         r5, [r6, #0xe]
00007a52: movs         r2, r0
00007a54: strb         r0, [r6, #0xc]
00007a56: movs         r2, r0
00007a58: ldrb         r0, [r1, #0x12]
00007a5a: movs         r2, r0
00007a5c: ldrb         r7, [r4, #0x10]
00007a5e: movs         r2, r0
00007a60: strb         r0, [r1, #2]
00007a62: movs         r3, r0
