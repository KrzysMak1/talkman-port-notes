0049bd08: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049bd0c: add.w        fp, sp, #0x1c
0049bd10: sub          sp, #0x14
0049bd12: mov          r4, r1
0049bd14: movs         r6, #0
0049bd16: strb.w       r6, [r0, #0x26c]
0049bd1a: mov          r5, r2
0049bd1c: mov          r7, r0
0049bd1e: cbnz         r4, #0x49bd2a
0049bd20: ldr          r2, [pc, #0x314] ; literal 0xfffffefc
0049bd22: mov          r0, r2
0049bd24: add          sp, #0x14
0049bd26: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049bd2a: cbz          r5, #0x49bd68
0049bd2c: ldr.w        r0, [r7, #0x268]
0049bd30: cbz          r0, #0x49bd40
0049bd32: movw         r3, #0x2148
0049bd36: movt         r3, #0x5a
0049bd3a: ldr          r1, [pc, #0x300] ; literal 0x7370694e
0049bd3c: ldr          r3, [r3]
0049bd3e: blx          r3
0049bd40: movw         r3, #0x2030
0049bd44: movt         r3, #0x5a
0049bd48: ldr          r2, [pc, #0x2f0] ; literal 0x7370694e
0049bd4a: mov          r1, r5
0049bd4c: ldr          r3, [r3]
0049bd4e: mov.w        r0, #0x200
0049bd52: strd         r5, r6, [r7, #0x264]
0049bd56: blx          r3
0049bd58: str.w        r0, [r7, #0x268]
0049bd5c: cbz          r0, #0x49bdd2
0049bd5e: ldr.w        r2, [r7, #0x264]
0049bd62: mov          r1, r4
0049bd64: bl           #0x4010e0
0049bd68: add          r3, sp, #8
0049bd6a: mov          r2, r5
0049bd6c: mov          r1, r4
0049bd6e: bl           #0x49c040
0049bd72: mov          r2, r0
0049bd74: cmp          r2, #0
0049bd76: bne.w        #0x49c030
0049bd7a: ldrb.w       sl, [sp, #0xc]
0049bd7e: movs         r0, #1
0049bd80: add.w        r8, r4, #4
0049bd84: cmp.w        sl, #0
0049bd88: mov.w        sb, #0
0049bd8c: ble.w        #0x49c018
0049bd90: add.w        r4, r7, #0x50
0049bd94: cmp          r2, #0
0049bd96: bne.w        #0x49c030
0049bd9a: ldrb         r1, [r8], #4
0049bd9e: ldrb         r2, [r8, #-0x2]
0049bda2: ldrb         r3, [r8, #-0x3]
0049bda6: mov          r5, r8
0049bda8: orr.w        r3, r3, r2, lsl #8
0049bdac: ldrb         r2, [r8, #-0x1]
0049bdb0: subs         r6, r3, #4
0049bdb2: add          r8, r6
0049bdb4: cmp          r1, #0x7f
0049bdb6: bgt.w        #0x49c004
0049bdba: beq.w        #0x49bfde
0049bdbe: cmp          r1, #9
0049bdc0: bhi.w        #0x49c004
0049bdc4: tbb          [pc, r1]
0049bdc8: movs         r2, #0xa
0049bdca: ldr          r7, [pc, #0xb4] ; literal 0xe0c14602
0049bdcc: ldr          r6, [r3, #0x54]
0049bdce: bhi          #0x49bd08
0049bdd0: b            #0x49c456
0049bdd2: mvn          r0, #0x102
0049bdd6: add          sp, #0x14
0049bdd8: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049bddc: cmp          r2, #0
0049bdde: bne.w        #0x49c004
0049bde2: cmp          r6, #4
0049bde4: beq          #0x49bdea
0049bde6: ldr          r2, [pc, #0x250] ; literal 0xfffffefc
0049bde8: b            #0x49c008
0049bdea: ldrb         r2, [r5, #1]
0049bdec: ldrb         r3, [r5]
0049bdee: orr.w        r3, r3, r2, lsl #8
0049bdf2: strh         r3, [r7, #0x14]
0049bdf4: ldrb         r3, [r5, #2]
0049bdf6: adds         r2, r5, #3
0049bdf8: strb         r3, [r7, #0x16]
0049bdfa: ldrb         r3, [r2]
0049bdfc: strb         r3, [r7, #0x17]
0049bdfe: subs         r3, r2, r5
0049be00: adds         r3, r3, #1
0049be02: cmp          r3, #4
0049be04: beq.w        #0x49c000
0049be08: ldr          r2, [pc, #0x22c] ; literal 0xfffffefc
0049be0a: b            #0x49c008
0049be0c: cmp          r2, #0
0049be0e: bne.w        #0x49c004
0049be12: mov          r3, r6
0049be14: mov          r2, r5
0049be16: add.w        r1, r7, #0x18
0049be1a: bl           #0x49c0c8
0049be1e: mov          r2, r0
0049be20: b            #0x49c008
0049be22: cmp          r2, #0
0049be24: bne.w        #0x49c004
0049be28: cmp          r6, #4
0049be2a: beq          #0x49be30
0049be2c: ldr          r2, [pc, #0x208] ; literal 0xfffffefc
0049be2e: b            #0x49c008
0049be30: ldrb         r2, [r5, #3]
0049be32: ldrb         r3, [r5, #2]
0049be34: orr.w        r2, r3, r2, lsl #8
0049be38: ldrb         r3, [r5, #1]
0049be3a: orr.w        r2, r3, r2, lsl #8
0049be3e: ldrb         r3, [r5]
0049be40: orr.w        r3, r3, r2, lsl #8
0049be44: str          r3, [r7, #0x28]
0049be46: movs         r2, #0
0049be48: b            #0x49c008
0049be4a: cmp          r2, #0
0049be4c: bne.w        #0x49c004
0049be50: cmp          r6, #0x12
0049be52: beq          #0x49be58
0049be54: ldr          r2, [pc, #0x1e0] ; literal 0xfffffefc
0049be56: b            #0x49c008
0049be58: mov          r1, r5
0049be5a: add.w        r0, r7, #0x230
0049be5e: bl           #0x49c138
0049be62: mov          r2, r0
0049be64: b            #0x49c008
0049be66: cmp          r2, #0
0049be68: bne.w        #0x49c004
0049be6c: cmp          r6, #6
0049be6e: bge          #0x49be74
0049be70: ldr          r2, [pc, #0x1c4] ; literal 0xfffffefc
0049be72: b            #0x49c008
0049be74: mov          r2, r6
0049be76: mov          r1, r5
0049be78: add.w        r0, r7, #0x2c
0049be7c: bl           #0x49c1bc
0049be80: mov          r2, r0
0049be82: b            #0x49c008
0049be84: cmp          r2, #0
0049be86: bne.w        #0x49c004
0049be8a: cmp          r6, #5
0049be8c: bge          #0x49be92
0049be8e: ldr          r2, [pc, #0x1a8] ; literal 0xfffffefc
0049be90: b            #0x49c008
0049be92: mov          r2, r6
0049be94: mov          r1, r5
0049be96: add.w        r0, r7, #0x3c
0049be9a: bl           #0x49c2c4
0049be9e: mov          r2, r0
0049bea0: b            #0x49c008
0049bea2: cmp          r2, #0
0049bea4: bne.w        #0x49c004
0049bea8: cmp.w        r6, #0x194
0049beac: bge          #0x49beb2
0049beae: ldr          r2, [pc, #0x188] ; literal 0xfffffefc
0049beb0: b            #0x49c008
0049beb2: subs         r3, r4, r5
0049beb4: movs         r2, #0xc8
0049beb6: adds         r0, r3, #4
0049beb8: mov          r1, r5
0049beba: ldrb         r3, [r1]
0049bebc: strb         r3, [r0, r1]
0049bebe: adds         r1, r1, #1
0049bec0: subs         r2, r2, #1
0049bec2: bne          #0x49beba
0049bec4: add.w        r2, r4, #0xcc
0049bec8: movs         r0, #0xc8
0049beca: ldrb         r3, [r1], #1
0049bece: subs         r0, r0, #1
0049bed0: strb         r3, [r2], #1
0049bed4: bne          #0x49beca
0049bed6: ldrb         r2, [r1, #1]
0049bed8: ldrb         r3, [r1]
0049beda: orr.w        r3, r3, r2, lsl #8
0049bede: strh.w       r3, [r4, #0x194]
0049bee2: ldrb         r2, [r1, #3]
0049bee4: ldrb         r3, [r1, #2]!
0049bee8: orr.w        r3, r3, r2, lsl #8
0049beec: strh.w       r3, [r4, #0x196]
0049bef0: subs         r3, r1, r5
0049bef2: adds         r3, r3, #2
0049bef4: cmp          r3, r6
0049bef6: beq.w        #0x49c000
0049befa: ldr          r2, [pc, #0x13c] ; literal 0xfffffefc
0049befc: b            #0x49c008
0049befe: cmp          r2, #0
0049bf00: bne.w        #0x49c004
0049bf04: cmp          r6, #6
0049bf06: bge          #0x49bf0c
0049bf08: ldr          r2, [pc, #0x12c] ; literal 0xfffffefc
0049bf0a: b            #0x49c008
0049bf0c: ldrb         r2, [r5, #1]
0049bf0e: ldrb         r3, [r5]
0049bf10: adds         r4, r5, #6
0049bf12: orr.w        r3, r3, r2, lsl #8
0049bf16: strh.w       r3, [r7, #0x1ec]
0049bf1a: ldrb         r3, [r5, #2]
0049bf1c: strb.w       r3, [r7, #0x1ee]
0049bf20: ldrb         r3, [r5, #3]
0049bf22: strb.w       r3, [r7, #0x1ef]
0049bf26: ldrb         r2, [r5, #5]
0049bf28: ldrb         r3, [r5, #4]
0049bf2a: orr.w        r3, r3, r2, lsl #8
0049bf2e: strh.w       r3, [r7, #0x1f0]
0049bf32: uxth         r3, r3
0049bf34: adds         r3, r3, #3
0049bf36: lsls         r3, r3, #1
0049bf38: cmp          r3, r6
0049bf3a: beq          #0x49bf44
0049bf3c: ldr          r2, [pc, #0xf8] ; literal 0xfffffefc
0049bf3e: add.w        r4, r7, #0x50
0049bf42: b            #0x49c008
0049bf44: add.w        r0, r7, #0x1e8
0049bf48: bl           #0x49bc68
0049bf4c: mov          r2, r0
0049bf4e: cbnz         r2, #0x49bf6a
0049bf50: ldrh.w       r3, [r7, #0x1f0]
0049bf54: cbz          r3, #0x49bf6a
0049bf56: ldr.w        r1, [r7, #0x1f4]
0049bf5a: lsls         r0, r3, #1
0049bf5c: beq          #0x49bf6a
0049bf5e: ldrb         r3, [r4], #1
0049bf62: subs         r0, r0, #1
0049bf64: strb         r3, [r1], #1
0049bf68: bne          #0x49bf5e
0049bf6a: subs         r3, r4, r5
0049bf6c: cmp          r3, r6
0049bf6e: add.w        r4, r7, #0x50
0049bf72: beq          #0x49c008
0049bf74: ldr          r2, [pc, #0xc0] ; literal 0xfffffefc
0049bf76: b            #0x49c008
0049bf78: cmp          r2, #1
0049bf7a: bhi          #0x49c004
0049bf7c: str          r2, [sp]
0049bf7e: mov          r2, r5
0049bf80: mov          r3, r6
0049bf82: add.w        r1, r7, #0x1f8
0049bf86: bl           #0x49c348
0049bf8a: mov          r2, r0
0049bf8c: b            #0x49c008
0049bf8e: cbnz         r2, #0x49c004
0049bf90: cmp          r6, #8
0049bf92: beq          #0x49bf98
0049bf94: ldr          r2, [pc, #0xa0] ; literal 0xfffffefc
0049bf96: b            #0x49c008
0049bf98: ldrb         r2, [r5, #1]
0049bf9a: ldrb         r3, [r5]
0049bf9c: adds         r1, r5, #6
0049bf9e: orr.w        r3, r3, r2, lsl #8
0049bfa2: strh.w       r3, [r7, #0x24e]
0049bfa6: ldrb         r2, [r5, #3]
0049bfa8: ldrb         r3, [r5, #2]
0049bfaa: orr.w        r3, r3, r2, lsl #8
0049bfae: strh.w       r3, [r7, #0x250]
0049bfb2: ldrb         r2, [r5, #5]
0049bfb4: ldrb         r3, [r5, #4]
0049bfb6: orr.w        r3, r3, r2, lsl #8
0049bfba: strh.w       r3, [r7, #0x252]
0049bfbe: ldrb         r2, [r1, #1]
0049bfc0: ldrb         r3, [r1]
0049bfc2: orr.w        r3, r3, r2, lsl #8
0049bfc6: strh.w       r3, [r7, #0x254]
0049bfca: subs         r3, r1, r5
0049bfcc: adds         r3, r3, #2
0049bfce: cmp          r3, #8
0049bfd0: beq          #0x49bfd6
0049bfd2: ldr          r2, [pc, #0x64] ; literal 0xfffffefc
0049bfd4: b            #0x49c008
0049bfd6: strb.w       r0, [r7, #0x24c]
0049bfda: movs         r2, #0
0049bfdc: b            #0x49c008
0049bfde: cbnz         r2, #0x49c004
0049bfe0: cmp          r6, #4
0049bfe2: beq          #0x49bfe8
0049bfe4: ldr          r2, [pc, #0x50] ; literal 0xfffffefc
0049bfe6: b            #0x49c008
0049bfe8: ldrb         r2, [r5, #3]
0049bfea: ldrb         r3, [r5, #2]
0049bfec: orr.w        r2, r3, r2, lsl #8
0049bff0: ldrb         r3, [r5, #1]
0049bff2: orr.w        r2, r3, r2, lsl #8
0049bff6: ldrb         r3, [r5]
0049bff8: orr.w        r3, r3, r2, lsl #8
0049bffc: str.w        r3, [r7, #0x25c]
0049c000: movs         r2, #0
0049c002: b            #0x49c008
0049c004: mvn          r2, #0x100
0049c008: add.w        sb, sb, #1
0049c00c: cmp          sb, sl
0049c00e: mov.w        r0, #1
0049c012: blt.w        #0x49bd94
0049c016: cbnz         r2, #0x49c030
0049c018: ldr          r1, [r7, #0x1c]
0049c01a: strb.w       r0, [r7, #0x26c]
0049c01e: movw         r0, #0xfcf4
0049c022: movt         r0, #0x57
0049c026: add.w        r3, r7, #0xc
0049c02a: str          r3, [r7, #8]
0049c02c: bl           #0x442b80
0049c030: mov          r0, r2
0049c032: add          sp, #0x14
0049c034: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
