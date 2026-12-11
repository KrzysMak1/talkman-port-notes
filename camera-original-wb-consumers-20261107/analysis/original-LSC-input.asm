0049f978: push.w       {r4, r5, r6, r7, fp, lr}
0049f97c: add.w        fp, sp, #0x10
0049f980: mov          r5, r0
0049f982: cmp          r2, #0
0049f984: beq          #0x49fa70
0049f986: ldr.w        r4, [r2, #0x710]
0049f98a: movs         r6, #0
0049f98c: add.w        r0, r0, #0x20
0049f990: str          r4, [r5, #0x10]
0049f992: ldr.w        r2, [r2, #0x6d0]
0049f996: str          r2, [r5, #0x14]
0049f998: ldrd         r2, r4, [r1, #0x124]
0049f99c: mul          r1, r4, r2
0049f9a0: movs         r4, #0
0049f9a2: asrs         r2, r1, #7
0049f9a4: add.w        r2, r1, r2, lsr #24
0049f9a8: asrs         r2, r2, #8
0049f9aa: str          r2, [r5, #0x18]
0049f9ac: cbz          r3, #0x49f9be
0049f9ae: ldr.w        r4, [r3, #0xa4]
0049f9b2: mov.w        r2, #0x19c
0049f9b6: mov          r1, r3
0049f9b8: bl           #0x4010e0
0049f9bc: b            #0x49f9c2
0049f9be: bl           #0x451564
0049f9c2: ldr          r1, [sp, #0x18]
0049f9c4: mvn          r7, #0
0049f9c8: cbz          r1, #0x49f9d8
0049f9ca: ldr          r6, [r1]
0049f9cc: add.w        r0, r5, #0x1bc
0049f9d0: movs         r2, #0x18
0049f9d2: bl           #0x4010e0
0049f9d6: b            #0x49f9e4
0049f9d8: strd         r7, r7, [r5, #0x1bc]
0049f9dc: strd         r7, r7, [r5, #0x1c4]
0049f9e0: strd         r7, r7, [r5, #0x1cc]
0049f9e4: cmp          r4, #0x32
0049f9e6: blt          #0x49f9ec
0049f9e8: cmp          r6, #0x32
0049f9ea: bge          #0x49f9f6
0049f9ec: movs         r3, #0x32
0049f9ee: cmn          r4, r3
0049f9f0: bgt          #0x49fa08
0049f9f2: cmn          r6, r3
0049f9f4: bgt          #0x49fa08
0049f9f6: adds         r3, r6, r4
0049f9f8: add.w        r3, r3, r3, lsr #31
0049f9fc: asrs         r4, r3, #1
0049f9fe: str          r4, [r5, #0x1c]
0049fa00: add.w        r0, r5, #0x10
0049fa04: pop.w        {r4, r5, r6, r7, fp, pc}
0049fa08: cmp          r4, #0x32
0049fa0a: blt          #0x49fa10
0049fa0c: cmn          r6, r3
0049fa0e: ble          #0x49fa18
0049fa10: cmn          r4, r3
0049fa12: bgt          #0x49fa40
0049fa14: cmp          r6, #0x32
0049fa16: blt          #0x49fa40
0049fa18: adds         r3, r6, r4
0049fa1a: add.w        r3, r3, r3, lsr #31
0049fa1e: asrs         r3, r3, #1
0049fa20: cmp          r3, #0
0049fa22: blt          #0x49fa32
0049fa24: add.w        r4, r3, #0x32
0049fa28: str          r4, [r5, #0x1c]
0049fa2a: add.w        r0, r5, #0x10
0049fa2e: pop.w        {r4, r5, r6, r7, fp, pc}
0049fa32: sub.w        r4, r3, #0x32
0049fa36: str          r4, [r5, #0x1c]
0049fa38: add.w        r0, r5, #0x10
0049fa3c: pop.w        {r4, r5, r6, r7, fp, pc}
0049fa40: cbz          r6, #0x49fa46
0049fa42: cmp          r6, r7
0049fa44: bne          #0x49fa4c
0049fa46: cbz          r4, #0x49fa52
0049fa48: cmp          r4, r7
0049fa4a: bne          #0x49fa66
0049fa4c: cbz          r4, #0x49fa52
0049fa4e: cmp          r4, r7
0049fa50: bne          #0x49fa64
0049fa52: cbz          r6, #0x49fa64
0049fa54: cmp          r6, r7
0049fa56: beq          #0x49fa64
0049fa58: mov          r4, r6
0049fa5a: str          r4, [r5, #0x1c]
0049fa5c: add.w        r0, r5, #0x10
0049fa60: pop.w        {r4, r5, r6, r7, fp, pc}
0049fa64: mov          r4, r7
0049fa66: str          r4, [r5, #0x1c]
0049fa68: add.w        r0, r5, #0x10
0049fa6c: pop.w        {r4, r5, r6, r7, fp, pc}
0049fa70: add.w        r0, r5, #0x10
0049fa74: pop.w        {r4, r5, r6, r7, fp, pc}
