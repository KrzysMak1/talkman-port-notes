00011a58: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00011a5c: sub          sp, #0x1c
00011a5e: mov          r4, r0
00011a60: movw         r0, #0x3b64
00011a64: ldr          r0, [r4, r0]
00011a66: movw         r5, #0x3d10
00011a6a: str          r0, [sp, #0x14]
00011a6c: movw         r0, #0x3b60
00011a70: movs         r2, #0x4c
00011a72: ldr          r0, [r4, r0]
00011a74: mov          sb, r1
00011a76: str          r0, [sp, #0x10]
00011a78: adds         r0, r4, r5
00011a7a: str          r0, [sp, #0x18]
00011a7c: blx          #0x5e7c
00011a80: movs         r0, #1
00011a82: movw         r6, #0x3d14
00011a86: str          r0, [r4, r5]
00011a88: movw         r5, #0x3d1c
00011a8c: movs         r3, #1
00011a8e: ldr          r1, [r4, r5]
00011a90: ldr          r2, [pc, #0x124] ; 0x214f0
00011a92: ldr          r0, [r4, r6]
00011a94: str          r1, [sp, #4]
00011a96: ldr          r1, [pc, #0x11c] ; 0x214c5
00011a98: add          r2, pc
00011a9a: str          r0, [sp]
00011a9c: movs         r0, #4
00011a9e: add          r1, pc
00011aa0: blx          #0x5e58
00011aa4: ldr          r0, [r4, r5]
00011aa6: add.w        fp, r4, r6
00011aaa: cmp          r0, #1
00011aac: blt          #0x11af4
00011aae: ldr          r6, [pc, #0x110] ; 0x214ca
00011ab0: add.w        r8, r4, r5
00011ab4: ldr          r5, [pc, #0x104] ; 0x214d3
00011ab6: movw         r0, #0x3d24
00011aba: add.w        sl, r4, r0
00011abe: add          r6, pc
00011ac0: add          r5, pc
00011ac2: movs         r7, #0
00011ac4: add.w        r1, sl, r7, lsl #3
00011ac8: ldrh.w       r0, [sl, r7, lsl #3]
00011acc: ldrh         r2, [r1, #-0x4]
00011ad0: ldrh         r3, [r1, #-0x2]
00011ad4: ldrh         r1, [r1, #2]
00011ad6: strd         r2, r3, [sp]
00011ada: mov          r2, r6
00011adc: strd         r0, r1, [sp, #8]
00011ae0: movs         r0, #4
00011ae2: mov          r1, r5
00011ae4: mov          r3, r7
00011ae6: blx          #0x5e58
00011aea: adds         r7, #1
00011aec: ldr.w        r0, [r8]
00011af0: cmp          r7, r0
00011af2: blt          #0x11ac4
00011af4: movw         r5, #0x3d5c
00011af8: ldr          r1, [pc, #0xc8] ; 0x214bc
00011afa: ldr          r2, [pc, #0xcc] ; 0x21484
00011afc: ldr          r3, [r4, r5]
00011afe: add          r1, pc
00011b00: ldr.w        r0, [fp]
00011b04: add          r2, pc
00011b06: str          r0, [sp]
00011b08: movs         r0, #4
00011b0a: blx          #0x5e58
00011b0e: ldr          r0, [r4, r5]
00011b10: subs         r0, #3
00011b12: cmp          r0, #2
00011b14: bhi          #0x11b24
00011b16: ldr.w        r0, [fp]
00011b1a: cmp          r0, #1
00011b1c: itt          eq
00011b1e: moveq        r0, r4
00011b20: blxeq        #0x6398
00011b24: ldrd         r1, r0, [sb, #0x10]
00011b28: ldr          r5, [sp, #0x14]
00011b2a: uxth         r2, r0
00011b2c: ldr          r6, [sp, #0x10]
00011b2e: uxtah        r2, r2, r1
00011b32: cmp          r2, r5
00011b34: bge          #0x11b5c
00011b36: lsrs         r2, r0, #0x10
00011b38: orr.w        r3, r2, r0
00011b3c: movw         r7, #0xffff
00011b40: tst          r3, r7
00011b42: beq          #0x11b5c
00011b44: add.w        r2, r2, r1, lsr #16
00011b48: cmp          r2, r6
00011b4a: bge          #0x11b5c
00011b4c: uxth         r3, r1
00011b4e: lsrs         r1, r1, #0x10
00011b50: add.w        r2, r1, r0, lsr #17
00011b54: ubfx         r0, r0, #1, #0xf
00011b58: adds         r1, r0, r3
00011b5a: b            #0x11b76
00011b5c: ldr          r1, [pc, #0x6c] ; 0x1faa1
00011b5e: movs         r0, #4
00011b60: ldr          r2, [pc, #0x6c] ; 0x21424
00011b62: add          r1, pc
00011b64: add          r2, pc
00011b66: blx          #0x5e58
00011b6a: add.w        r0, r6, r6, lsr #31
00011b6e: asrs         r2, r0, #1
00011b70: add.w        r0, r5, r5, lsr #31
00011b74: asrs         r1, r0, #1
00011b76: ldr.w        r0, [sb, #4]
00011b7a: cmp          r0, #1
00011b7c: beq          #0x11b86
00011b7e: mov          r0, r4
00011b80: blx          #0x626c
00011b84: cbz          r0, #0x11b8e
00011b86: movw         r0, #0x4c9c
00011b8a: movs         r1, #0
00011b8c: b            #0x11ba2
00011b8e: ldr          r1, [pc, #0x44] ; 0x21443
00011b90: movs         r0, #4
00011b92: ldr          r2, [pc, #0x44] ; 0x213f2
00011b94: add          r1, pc
00011b96: add          r2, pc
00011b98: blx          #0x5e58
00011b9c: movw         r0, #0x4c9c
00011ba0: movs         r1, #1
00011ba2: str          r1, [r4, r0]
00011ba4: mov          r0, r4
00011ba6: movs         r1, #0x40
00011ba8: ldr          r2, [sp, #0x18]
00011baa: add          sp, #0x1c
00011bac: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00011bb0: b.w          #0x2df88
00011bb4: asrs         r5, r0, #0x13
00011bb6: movs         r2, r0
00011bb8: asrs         r0, r6, #0x13
00011bba: movs         r2, r0
00011bbc: asrs         r3, r2, #0x13
00011bbe: movs         r2, r0
00011bc0: asrs         r2, r1, #0x13
00011bc2: movs         r2, r0
00011bc4: asrs         r4, r7, #0x12
00011bc6: movs         r2, r0
00011bc8: asrs         r4, r0, #0x12
00011bca: movs         r2, r0
