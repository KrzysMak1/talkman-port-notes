0040bdfc: push.w   {r3, r4, fp, lr}
0040be00: add.w    fp, sp, #8
0040be04: mov      r4, r0
0040be06: movs     r3, #0
0040be08: movs     r0, #1
0040be0a: mov      r2, sp
0040be0c: movs     r1, #0xb
0040be0e: strb.w   r3, [sp]
0040be12: bl       #0x406c9c
0040be16: ldrb.w   r3, [sp]
0040be1a: cmp      r3, #5
0040be1c: blt      #0x40be3e
0040be1e: cmp      r3, #6
0040be20: ble      #0x40be3a
0040be22: cmp      r3, #7
0040be24: bne      #0x40be3e
0040be26: ldr      r3, [r4, #4]
0040be28: movs     r1, #0
0040be2a: cmp      r3, #3
0040be2c: it       eq
0040be2e: moveq    r1, #0x4f
0040be30: beq      #0x40be40
0040be32: cmp      r3, #2
0040be34: bne      #0x40be40
0040be36: movs     r1, #0x2a
0040be38: b        #0x40be40
0040be3a: movs     r1, #0x17
0040be3c: b        #0x40be40
0040be3e: movs     r1, #3
0040be40: cmp      r1, #0x4f
0040be42: bls      #0x40be4e
0040be44: ldr      r1, [pc, #0x4c] ; =00435430 'Camflashdrv: requested current is not supported!'
0040be46: ldr      r0, [pc, #0x48] ; =004389d0 .rdata:004389d0
0040be48: bl       #0x403930
0040be4c: b        #0x40be58
0040be4e: movs     r2, #0
0040be50: movs     r0, #1
0040be52: bl       #0x40bce0
0040be56: cbnz     r0, #0x40be5c
0040be58: movs     r0, #0
0040be5a: b        #0x40be8a
0040be5c: mov      r0, r4
0040be5e: bl       #0x40bc34
0040be62: cmp      r0, #0
0040be64: beq      #0x40be58
0040be66: movs     r0, #1
0040be68: bl       #0x40bb24
0040be6c: cmp      r0, #0
0040be6e: beq      #0x40be58
0040be70: movs     r1, #0
0040be72: movs     r0, #1
0040be74: bl       #0x40bbc8
0040be78: cmp      r0, #0
0040be7a: beq      #0x40be58
0040be7c: movs     r1, #1
0040be7e: movs     r0, #1
0040be80: bl       #0x40bb70
0040be84: cmp      r0, #0
0040be86: beq      #0x40be58
0040be88: movs     r0, #1
