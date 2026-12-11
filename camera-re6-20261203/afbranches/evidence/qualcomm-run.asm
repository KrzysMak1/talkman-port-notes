0054bc40: push.w   {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0054bc44: add.w    fp, sp, #0x28
0054bc48: mov      r4, r0
0054bc4a: movw     r6, #0xbee8
0054bc4e: adds     r2, r4, r6
0054bc50: adds     r0, #0x20
0054bc52: bl       #0x54bf34
0054bc56: mov      r5, r0
0054bc58: movw     sb, #0xbebc
0054bc5c: cbnz     r5, #0x54bcda
0054bc5e: movw     r7, #0xc240
0054bc62: adds     r0, r4, r7
0054bc64: movw     r2, #0x2638
0054bc68: movs     r1, #0
0054bc6a: bl       #0x401040
0054bc6e: mov      r0, r4
0054bc70: bl       #0x54bd94
0054bc74: ldr.w    r0, [r4, sb]
0054bc78: adds     r2, r4, r7
0054bc7a: adds     r1, r4, r6
0054bc7c: bl       #0x64bc8c
0054bc80: cbz      r0, #0x54bcb8
0054bc82: cmp      r0, #1
0054bc84: beq      #0x54bc96
0054bc86: cmp      r0, #2
0054bc88: beq      #0x54bc92
0054bc8a: cmp      r0, #3
0054bc8c: bne      #0x54bc96
0054bc8e: movs     r5, #0xe
0054bc90: b        #0x54bc98
0054bc92: movs     r5, #2
0054bc94: b        #0x54bc98
0054bc96: movs     r5, #1
0054bc98: ldr      r3, [pc, #0x98] ; =006028bc .data:006028bc
0054bc9a: ldr      r3, [r3]
0054bc9c: tst.w    r3, #1
0054bca0: beq      #0x54bcda
0054bca2: ldr      r3, [pc, #0x8c] ; =0059c920 'af_core_process() failed with error %ul'
0054bca4: ldr      r2, [pc, #0x84] ; =0059c8a0 '..\\..\\src\\CAFElfs.cpp'
0054bca6: movs     r1, #5
0054bca8: str      r3, [sp]
0054bcaa: movw     r3, #0x1ff
0054bcae: movs     r0, #2
0054bcb0: str      r5, [sp, #4]
0054bcb2: bl       #0x543bf4
0054bcb6: b        #0x54bcda
0054bcb8: movw     r8, #0xbdd0
0054bcbc: add.w    r0, r4, r8
0054bcc0: adds     r2, r4, r6
0054bcc2: adds     r1, r4, r7
0054bcc4: bl       #0x54ce98
0054bcc8: mov      r5, r0
0054bcca: cbnz     r5, #0x54bcda
0054bccc: adds     r2, r4, r6
0054bcce: adds     r1, r4, r7
0054bcd0: add.w    r0, r4, r8
0054bcd4: bl       #0x54d458
0054bcd8: mov      r5, r0
0054bcda: movw     r3, #0xe87a
0054bcde: ldrb     r3, [r4, r3]
0054bce0: cbz      r3, #0x54bd24
0054bce2: movs     r3, #0
0054bce4: strd     r3, r3, [sp, #8]
0054bce8: ldr      r3, [r4, #0x10]
0054bcea: mov      r0, r3
0054bcec: ldr      r3, [r3]
0054bcee: ldr.w    r3, [r3, #0x658]
0054bcf2: blx      r3
0054bcf4: mov      r3, r0
0054bcf6: ldr      r3, [r3]
0054bcf8: add      r2, sp, #8
0054bcfa: movs     r1, #2
0054bcfc: ldr      r3, [r3]
0054bcfe: blx      r3
0054bd00: movw     r1, #0xbed8
0054bd04: movs     r3, #0
0054bd06: str      r3, [r4, r1]
0054bd08: ldr      r3, [sp, #0xc]
0054bd0a: adds     r2, r1, #4
0054bd0c: ldr.w    r0, [r4, sb]
0054bd10: str      r3, [r4, r2]
0054bd12: ldr      r3, [sp, #8]
0054bd14: adds     r2, #8
0054bd16: str      r3, [r4, r2]
0054bd18: movw     r3, #0xbee0
0054bd1c: adds     r2, r4, r3
0054bd1e: add      r1, r4
0054bd20: bl       #0x64bae4
0054bd24: mov      r0, r5
0054bd26: add      sp, #0x10
0054bd28: pop.w    {r4, r5, r6, r7, r8, sb, fp, pc}
