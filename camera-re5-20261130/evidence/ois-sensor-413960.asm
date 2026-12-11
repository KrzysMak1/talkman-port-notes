00413960: beq.w    #0x413c24
00413964: movw     r1, #0x524
00413968: movw     lr, #0xfff9
0041396c: cmp      r7, #0
0041396e: bne.w    #0x413c9a
00413972: ldrb.w   r2, [sb]
00413976: ldrb.w   r3, [sb, #1]
0041397a: orr.w    r5, r3, r2, lsl #8
0041397e: cmp      r5, lr
00413980: bhs      #0x4139c0
00413982: sub.w    r3, sl, #0x10
00413986: cmp      r3, #5
00413988: bhi      #0x413992
0041398a: cmp      r8, r1
0041398c: beq      #0x4139bc
0041398e: cmp      r5, r1
00413990: beq      #0x4139bc
00413992: cmp.w    r8, #0
00413996: bne      #0x4139a6
00413998: ldrb.w   r3, [sb, #2]
0041399c: mov      r8, r5
0041399e: movs     r6, #1
004139a0: strb.w   r3, [sp, #0x30]
004139a4: b        #0x4139c4
004139a6: add.w    r3, r8, r6
004139aa: cmp      r3, r5
004139ac: bne      #0x4139bc
004139ae: ldrb.w   r3, [sb, #2]
004139b2: add      r2, sp, #0x30
004139b4: strb     r3, [r6, r2]
004139b6: adds     r3, r6, #1
004139b8: uxtb     r6, r3
004139ba: b        #0x4139c0
004139bc: movs     r3, #1
004139be: str      r3, [sp, #0x10]
004139c0: cmp      r6, #0
004139c2: beq      #0x413a66
004139c4: cmp      r6, r0
004139c6: beq      #0x4139d2
004139c8: cmp      r5, lr
004139ca: bhs      #0x4139d2
004139cc: ldr      r3, [sp, #0x10]
004139ce: cmp      r3, #1
004139d0: bne      #0x413a7c
004139d2: sub.w    r3, sl, #0x10
004139d6: cmp      r3, #5
004139d8: bhi      #0x413a20
004139da: cmp      r8, r1
004139dc: bne      #0x4139e6
004139de: bl       #0x416320
004139e2: mov      r7, r0
004139e4: b        #0x413a5c
004139e6: add      r3, sp, #0x30
004139e8: str      r3, [sp, #4]
004139ea: ldrd     r2, r0, [sp, #0x18]
004139ee: movs     r3, #0
004139f0: str      r3, [sp]
004139f2: mov      r3, r6
004139f4: mov      r1, r8
004139f6: bl       #0x40b5f4
004139fa: movs     r2, #0
004139fc: mov      r7, r0
004139fe: cbz      r6, #0x413a5c
00413a00: movs     r4, #0
00413a02: add.w    sl, sp, #0x30
00413a06: ldrb.w   r3, [r2, sl]
00413a0a: ldr      r1, [pc, #0x2e8] ; =0042e8dc 'OIS write 0x%x -> 0x%x'
00413a0c: ldr      r0, [pc, #0x378] ; =004377f4 .rdata:004377f4
00413a0e: add      r2, r8
00413a10: bl       #0x41f458
00413a14: adds     r3, r4, #1
00413a16: uxth     r2, r3
00413a18: mov      r4, r2
00413a1a: cmp      r2, r6
00413a1c: blo      #0x413a06
00413a1e: b        #0x413a58
00413a20: add      r3, sp, #0x30
00413a22: str      r3, [sp, #4]
00413a24: ldr      r0, [sp, #8]
00413a26: movs     r3, #0
00413a28: str      r3, [sp]
00413a2a: mov      r3, r6
00413a2c: mov      r2, r4
00413a2e: mov      r1, r8
00413a30: bl       #0x40b5f4
00413a34: movs     r2, #0
00413a36: mov      r7, r0
00413a38: cbz      r6, #0x413a5c
00413a3a: movs     r4, #0
00413a3c: add.w    sl, sp, #0x30
00413a40: ldrb.w   r3, [r2, sl]
00413a44: ldr      r1, [pc, #0x2a4] ; =0042e8f4 'Sensor write 0x%x -> 0x%x'
00413a46: ldr      r0, [pc, #0x33c] ; =00439f48 .rdata:00439f48
00413a48: add      r2, r8
00413a4a: bl       #0x41f458
00413a4e: adds     r3, r4, #1
00413a50: uxth     r2, r3
00413a52: mov      r4, r2
00413a54: cmp      r2, r6
00413a56: blo      #0x413a40
00413a58: ldr.w    sl, [sp, #0x24]
00413a5c: mov.w    r8, #0
00413a60: movs     r6, #0
00413a62: movw     lr, #0xfff9
00413a66: ldr      r3, [sp, #0x10]
00413a68: cmp      r3, #1
00413a6a: bne      #0x413a7c
00413a6c: ldrb.w   r3, [sb, #2]
00413a70: movs     r6, #1
00413a72: mov      r8, r5
00413a74: strb.w   r3, [sp, #0x30]
00413a78: movs     r3, #0
00413a7a: str      r3, [sp, #0x10]
00413a7c: movw     r1, #0xfffc
00413a80: cmp      r5, r1
00413a82: bgt.w    #0x413b88
00413a86: beq      #0x413b34
00413a88: cmp.w    r5, #0x100
00413a8c: beq      #0x413b10
00413a8e: cmp      r5, lr
00413a90: beq      #0x413ade
00413a92: movw     r3, #0xfffa
00413a96: cmp      r5, r3
00413a98: beq      #0x413aaa
00413a9a: adds     r3, r3, #1
00413a9c: cmp      r5, r3
00413a9e: bne.w    #0x413bdc
00413aa2: ldr      r1, [pc, #0x2dc] ; =0042ec68 'DCC: HW_MODULE_IDENTIFIER command not supported for block id %d (supported only for lens MSR blocks)'
00413aa4: ldr      r0, [pc, #0x2d4] ; =00439108 .rdata:00439108
00413aa6: mov      r2, sl
00413aa8: b        #0x413c00
00413aaa: sub.w    r3, sl, #0x10
00413aae: cmp      r3, #5
00413ab0: ldrb.w   r3, [sb, #2]
00413ab4: bhi      #0x413ac8
00413ab6: cbnz     r3, #0x413aba
00413ab8: movs     r3, #0x7c
00413aba: ldr      r1, [pc, #0x2bc] ; =0042e9b8 'DCC: OIS device address for writing registers from DCC block is set to: 0x%x '
00413abc: ldr      r0, [pc, #0x2b4] ; =004376e4 .rdata:004376e4
00413abe: str      r3, [sp, #0x1c]
00413ac0: mov      r2, r3
00413ac2: bl       #0x41f458
00413ac6: b        #0x413bdc
00413ac8: cbnz     r3, #0x413ace
00413aca: ldr      r3, [pc, #0x2a4] ; =00831eef .data:00831eef
00413acc: ldrb     r3, [r3]
00413ace: ldr      r1, [pc, #0x29c] ; =0042ea08 'DCC: device address for writing registers from DCC block is set to: 0x%x '
00413ad0: ldr      r0, [pc, #0x294] ; =00439178 .rdata:00439178
00413ad2: uxtb     r5, r3
00413ad4: mov      r2, r5
00413ad6: str      r5, [sp, #8]
00413ad8: bl       #0x41f458
00413adc: b        #0x413bde
00413ade: ldrb.w   r2, [sb, #2]
00413ae2: cmp      r2, #8
00413ae4: beq      #0x413aec
00413ae6: cmp      r2, #0x10
00413ae8: bne.w    #0x413bf8
00413aec: sub.w    r3, sl, #0x10
00413af0: cmp      r3, #5
00413af2: bhi      #0x413b00
00413af4: ldr      r3, [pc, #0x23c] ; =004370f4 .rdata:004370f4
00413af6: ldr      r1, [pc, #0x26c] ; =0042ea90 'DCC: OIS register address size for writing registers from DCC block is set to: %d '
00413af8: str      r2, [sp, #0x18]
00413afa: add.w    r0, r3, #0x30
00413afe: b        #0x413ac2
00413b00: ldr      r1, [pc, #0x25c] ; =0042eae8 'DCC: register address size for writing registers from DCC block is set to: %d '
00413b02: ldr      r0, [pc, #0x258] ; =00439778 .rdata:00439778
00413b04: mov      r4, r2
00413b06: str      r4, [sp, #0xc]
00413b08: bl       #0x41f458
00413b0c: ldr      r5, [sp, #8]
00413b0e: b        #0x413be0
00413b10: ldrb.w   r3, [sb, #2]
00413b14: cmp      r3, #1
00413b16: bne      #0x413b28
00413b18: ldr      r1, [pc, #0x23c] ; =0042e910 'DCC: Detected Sensor Streaming START!'
00413b1a: ldr      r0, [pc, #0x238] ; =00439068 .rdata:00439068
00413b1c: bl       #0x41f458
00413b20: movs     r2, #0
00413b22: ldr      r3, [pc, #0x22c] ; =00460d98 .data:00460d98
00413b24: str      r2, [r3]
00413b26: b        #0x413bdc
00413b28: ldr      r1, [pc, #0x220] ; =0042e938 'DCC: Detected Sensor Streaming STOP!'
00413b2a: ldr      r0, [pc, #0x21c] ; =004379f4 .rdata:004379f4
00413b2c: bl       #0x41f458
00413b30: movs     r2, #1
00413b32: b        #0x413b22
00413b34: ldrb.w   r2, [sb, #2]
00413b38: cmp      r2, #6
00413b3a: beq      #0x413b7a
00413b3c: cmp      r2, #0xa
00413b3e: bhi      #0x413b7a
00413b40: cmp      r2, #6
00413b42: it       hi
00413b44: subhi    r3, r2, #1
00413b46: it       ls
00413b48: movls    r3, r2
00413b4a: uxtb     r4, r3
00413b4c: ldr      r3, [pc, #0x1f4] ; =0083a5e0 .data:0083a5e0
00413b4e: ldr.w    r3, [r3, r4, lsl #3]
00413b52: cbz      r3, #0x413b74
00413b54: ldr      r1, [pc, #0x1e8] ; =0042ebbc 'DCC: Applying settings of block: %d'
00413b56: ldr      r0, [pc, #0x1e4] ; =00439b58 .rdata:00439b58
00413b58: bl       #0x41f458
00413b5c: cmp      r4, sl
00413b5e: beq      #0x413b6a
00413b60: mov      r0, r4
00413b62: bl       #0x4138dc
00413b66: orrs     r7, r0
00413b68: b        #0x413bdc
00413b6a: ldr      r1, [pc, #0x1cc] ; =0042ebe0 'DCC: Cannot load a block settings from within itself to avoid recursive situation'
00413b6c: ldr      r0, [pc, #0x1c4] ; =004370f4 .rdata:004370f4
00413b6e: bl       #0x41f458
00413b72: b        #0x413bdc
00413b74: ldr      r1, [pc, #0x1b8] ; =0042ec34 'DCC: No settings available for the block id: %d'
00413b76: ldr      r0, [pc, #0x1b4] ; =00438ef8 .rdata:00438ef8
00413b78: b        #0x413ac2
00413b7a: mov      r3, r2
00413b7c: ldr      r0, [pc, #0x1a8] ; =00439488 .rdata:00439488
00413b7e: mov      r2, r1
00413b80: ldr      r1, [pc, #0x1a0] ; =0042eb38 'ERROR: DCC: Only register setting blocks can be loaded with command 0x%x. Block id %d is either a binary block or an inv'
00413b82: bl       #0x41f458
00413b86: b        #0x413bdc
00413b88: movw     r3, #0xfffd
00413b8c: cmp      r5, r3
00413b8e: beq      #0x413bc8
00413b90: adds     r3, r3, #1
00413b92: cmp      r5, r3
00413b94: beq      #0x413bb6
00413b96: movw     r3, #0xffff
00413b9a: cmp      r5, r3
00413b9c: bne      #0x413bdc
00413b9e: ldrb.w   r2, [sb, #2]
00413ba2: ldr      r1, [pc, #0x17c] ; =0042e998 'DCC: Applying delay: %d s'
00413ba4: ldr      r0, [pc, #0x174] ; =00439938 .rdata:00439938
00413ba6: bl       #0x41f458
00413baa: ldr      r2, [pc, #0x16c] ; =000f4240 
00413bac: ldrb.w   r3, [sb, #2]
00413bb0: mul      r0, r3, r2
00413bb4: b        #0x413bd8
00413bb6: ldrb.w   r2, [sb, #2]
00413bba: ldr      r1, [pc, #0x158] ; =0042e97c 'DCC: Applying delay: %d ms'
00413bbc: ldr      r0, [pc, #0x150] ; =00437a24 .rdata:00437a24
00413bbe: bl       #0x41f458
00413bc2: mov.w    r2, #0x3e8
00413bc6: b        #0x413bac
00413bc8: ldrb.w   r2, [sb, #2]
00413bcc: ldr      r1, [pc, #0x13c] ; =0042e960 'DCC: Applying delay: %d us'
00413bce: ldr      r0, [pc, #0x138] ; =00437334 .rdata:00437334
00413bd0: bl       #0x41f458
00413bd4: ldrb.w   r0, [sb, #2]
00413bd8: bl       #0x40b88c
00413bdc: ldr      r5, [sp, #8]
00413bde: ldr      r4, [sp, #0xc]
00413be0: ldr      r2, [sp, #0x14]
00413be2: add.w    sb, sb, #3
00413be6: adds     r3, r2, #1
00413be8: uxth     r1, r3
00413bea: ldr      r3, [sp, #0x28]
00413bec: str      r1, [sp, #0x14]
00413bee: ldrh     r3, [r3, #4]
00413bf0: cmp      r1, r3
00413bf2: bhs      #0x413c08
00413bf4: ldr      r0, [sp, #0x20]
00413bf6: b        #0x413964
00413bf8: ldrb.w   r2, [sb, #2]
00413bfc: ldr      r1, [pc, #0x104] ; =0042ea54 'DCC: attempt to set unsupported register address size %d '
00413bfe: ldr      r0, [pc, #0x100] ; =004382f8 .rdata:004382f8
00413c00: bl       #0x41f458
00413c04: movs     r7, #1
00413c06: b        #0x413cbc
00413c08: cmp      r7, #0
00413c0a: bne      #0x413c9a
00413c0c: cbz      r6, #0x413c24
00413c0e: sub.w    r3, sl, #0x10
00413c12: cmp      r3, #5
00413c14: bhi      #0x413c62
00413c16: movw     r3, #0x524
00413c1a: cmp      r8, r3
00413c1c: bne      #0x413c2a
00413c1e: bl       #0x416320
00413c22: mov      r7, r0
00413c24: ldr      r1, [pc, #0xd4] ; =0042ecd0 '  %u values were succesfully written to the sensor.'
00413c26: ldr      r0, [pc, #0xd0] ; =004387a8 .rdata:004387a8
00413c28: b        #0x413c9e
00413c2a: add      r3, sp, #0x30
00413c2c: str      r3, [sp, #4]
00413c2e: ldrd     r2, r0, [sp, #0x18]
00413c32: movs     r3, #0
00413c34: str      r3, [sp]
00413c36: mov      r3, r6
00413c38: mov      r1, r8
00413c3a: bl       #0x40b5f4
00413c3e: movs     r2, #0
00413c40: mov      r7, r0
00413c42: cmp      r6, #0
00413c44: beq      #0x413c24
00413c46: movs     r4, #0
00413c48: add      r5, sp, #0x30
00413c4a: ldrb     r3, [r2, r5]
00413c4c: ldr      r1, [pc, #0xa4] ; =0042e8dc 'OIS write 0x%x -> 0x%x'
00413c4e: ldr      r0, [pc, #0xa0] ; =00437694 .rdata:00437694
00413c50: add      r2, r8
00413c52: bl       #0x41f458
00413c56: adds     r3, r4, #1
00413c58: uxth     r2, r3
00413c5a: mov      r4, r2
00413c5c: cmp      r2, r6
00413c5e: blo      #0x413c4a
00413c60: b        #0x413c24
00413c62: add      r3, sp, #0x30
00413c64: str      r3, [sp, #4]
00413c66: movs     r3, #0
00413c68: str      r3, [sp]
00413c6a: mov      r3, r6
00413c6c: mov      r2, r4
00413c6e: mov      r1, r8
00413c70: mov      r0, r5
00413c72: bl       #0x40b5f4
00413c76: movs     r2, #0
00413c78: mov      r7, r0
00413c7a: cmp      r6, #0
00413c7c: beq      #0x413c24
00413c7e: movs     r4, #0
