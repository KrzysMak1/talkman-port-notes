004cbdd4: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004cbdd8: add.w        fp, sp, #0x20
004cbddc: mov          r5, r1
004cbdde: mov          r4, r0
004cbde0: cbnz         r5, #0x4cbdea
004cbde2: mvn          r0, #0x104
004cbde6: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cbdea: ldrb         r3, [r5]
004cbdec: cmp          r3, #0x10
004cbdee: beq          #0x4cbe02
004cbdf0: ldrb         r2, [r5, #2]
004cbdf2: ldrb         r3, [r5, #1]
004cbdf4: orr.w        r6, r3, r2, lsl #8
004cbdf8: ldrb         r3, [r5, #3]
004cbdfa: strb.w       r3, [r4, #0x240]
004cbdfe: movs         r3, #4
004cbe00: b            #0x4cbe1e
004cbe02: ldrb         r2, [r5, #4]
004cbe04: ldrb         r3, [r5, #3]
004cbe06: orr.w        r2, r3, r2, lsl #8
004cbe0a: ldrb         r3, [r5, #2]
004cbe0c: orr.w        r2, r3, r2, lsl #8
004cbe10: ldrb         r3, [r5, #1]
004cbe12: orr.w        r6, r3, r2, lsl #8
004cbe16: ldrb         r3, [r5, #5]
004cbe18: strb.w       r3, [r4, #0x240]
004cbe1c: movs         r3, #6
004cbe1e: adds         r7, r3, #1
004cbe20: cmp          r7, r6
004cbe22: bhi          #0x4cbe30
004cbe24: adds         r1, r3, r5
004cbe26: movs         r2, #1
004cbe28: addw         r0, r4, #0x241
004cbe2c: bl           #0x4010e0
004cbe30: add.w        r8, r7, #1
004cbe34: cmp          r8, r6
004cbe36: bhi          #0x4cbe44
004cbe38: adds         r1, r7, r5
004cbe3a: movs         r2, #1
004cbe3c: addw         r0, r4, #0x242
004cbe40: bl           #0x4010e0
004cbe44: add.w        r7, r8, #1
004cbe48: cmp          r7, r6
004cbe4a: bhi          #0x4cbe5a
004cbe4c: add.w        r1, r8, r5
004cbe50: addw         r0, r4, #0x243
004cbe54: movs         r2, #1
004cbe56: bl           #0x4010e0
004cbe5a: add.w        r8, r7, #1
004cbe5e: cmp          r8, r6
004cbe60: bhi          #0x4cbe6e
004cbe62: adds         r1, r7, r5
004cbe64: movs         r2, #1
004cbe66: add.w        r0, r4, #0x244
004cbe6a: bl           #0x4010e0
004cbe6e: ldrb.w       r2, [r4, #0x244]
004cbe72: ldrb.w       r3, [r4, #0x243]
004cbe76: ldr.w        r0, [r4, #0x254]
004cbe7a: add          r2, r3
004cbe7c: ldrb.w       r3, [r4, #0x242]
004cbe80: add          r2, r3
004cbe82: ldrb.w       r3, [r4, #0x241]
004cbe86: add          r3, r2
004cbe88: lsls         r7, r3, #2
004cbe8a: cbz          r0, #0x4cbe9c
004cbe8c: movw         r3, #0x2148
004cbe90: movt         r3, #0x5a
004cbe94: ldr.w        r1, [pc, #0x5c8] ; literal 0x7370694e
004cbe98: ldr          r3, [r3]
004cbe9a: blx          r3
004cbe9c: mov.w        sl, #0
004cbea0: str.w        sl, [r4, #0x254]
004cbea4: cmp          r7, #0
004cbea6: ble          #0x4cbed2
004cbea8: add.w        r3, r7, r8
004cbeac: cmp          r3, r6
004cbeae: bhi          #0x4cbed2
004cbeb0: mov          r0, r7
004cbeb2: bl           #0x441820
004cbeb6: str.w        r0, [r4, #0x254]
004cbeba: cbnz         r0, #0x4cbec8
004cbebc: str.w        sl, [r4, #0x254]
004cbec0: mvn          r0, #0x102
004cbec4: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cbec8: add.w        r1, r8, r5
004cbecc: mov          r2, r7
004cbece: bl           #0x4010e0
004cbed2: add.w        r3, r7, r8
004cbed6: adds         r7, r3, #2
004cbed8: cmp          r7, r6
004cbeda: bhi          #0x4cbee8
004cbedc: adds         r1, r3, r5
004cbede: movs         r2, #2
004cbee0: add.w        r0, r4, #0x264
004cbee4: bl           #0x4010e0
004cbee8: add.w        r8, r7, #2
004cbeec: cmp          r8, r6
004cbeee: bhi          #0x4cbefc
004cbef0: adds         r1, r7, r5
004cbef2: movs         r2, #2
004cbef4: addw         r0, r4, #0x266
004cbef8: bl           #0x4010e0
004cbefc: ldrh.w       r2, [r4, #0x266]
004cbf00: ldrh.w       r3, [r4, #0x264]
004cbf04: ldr.w        r0, [r4, #0x268]
004cbf08: mul          r3, r2, r3
004cbf0c: lsls         r7, r3, #3
004cbf0e: cbz          r0, #0x4cbf20
004cbf10: movw         r3, #0x2148
004cbf14: movt         r3, #0x5a
004cbf18: ldr.w        r1, [pc, #0x544] ; literal 0x7370694e
004cbf1c: ldr          r3, [r3]
004cbf1e: blx          r3
004cbf20: str.w        sl, [r4, #0x268]
004cbf24: cmp          r7, #0
004cbf26: ble          #0x4cbf52
004cbf28: add.w        r3, r7, r8
004cbf2c: cmp          r3, r6
004cbf2e: bhi          #0x4cbf52
004cbf30: mov          r0, r7
004cbf32: bl           #0x441820
004cbf36: str.w        r0, [r4, #0x268]
004cbf3a: cbnz         r0, #0x4cbf48
004cbf3c: str.w        sl, [r4, #0x268]
004cbf40: mvn          r0, #0x102
004cbf44: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cbf48: add.w        r1, r8, r5
004cbf4c: mov          r2, r7
004cbf4e: bl           #0x4010e0
004cbf52: add.w        r3, r7, r8
004cbf56: add.w        r8, r3, #1
004cbf5a: cmp          r8, r6
004cbf5c: bhi          #0x4cbf6a
004cbf5e: adds         r1, r3, r5
004cbf60: movs         r2, #1
004cbf62: addw         r0, r4, #0x245
004cbf66: bl           #0x4010e0
004cbf6a: add.w        r7, r8, #1
004cbf6e: cmp          r7, r6
004cbf70: bhi          #0x4cbf80
004cbf72: add.w        r1, r8, r5
004cbf76: addw         r0, r4, #0x246
004cbf7a: movs         r2, #1
004cbf7c: bl           #0x4010e0
004cbf80: add.w        r8, r7, #1
004cbf84: cmp          r8, r6
004cbf86: bhi          #0x4cbf94
004cbf88: adds         r1, r7, r5
004cbf8a: movs         r2, #1
004cbf8c: addw         r0, r4, #0x247
004cbf90: bl           #0x4010e0
004cbf94: add.w        sb, r8, #1
004cbf98: cmp          sb, r6
004cbf9a: bhi          #0x4cbfaa
004cbf9c: add.w        r1, r8, r5
004cbfa0: add.w        r0, r4, #0x248
004cbfa4: movs         r2, #1
004cbfa6: bl           #0x4010e0
004cbfaa: ldrb.w       r2, [r4, #0x248]
004cbfae: ldrb.w       r3, [r4, #0x247]
004cbfb2: ldr.w        r0, [r4, #0x258]
004cbfb6: add          r2, r3
004cbfb8: ldrb.w       r3, [r4, #0x246]
004cbfbc: add          r2, r3
004cbfbe: ldrb.w       r3, [r4, #0x245]
004cbfc2: add          r3, r2
004cbfc4: lsls         r7, r3, #2
004cbfc6: cbz          r0, #0x4cbfd8
004cbfc8: movw         r3, #0x2148
004cbfcc: movt         r3, #0x5a
004cbfd0: ldr.w        r1, [pc, #0x48c] ; literal 0x7370694e
004cbfd4: ldr          r3, [r3]
004cbfd6: blx          r3
004cbfd8: str.w        sl, [r4, #0x258]
004cbfdc: cmp          r7, #0
004cbfde: ble          #0x4cc00a
004cbfe0: add.w        r3, r7, sb
004cbfe4: cmp          r3, r6
004cbfe6: bhi          #0x4cc00a
004cbfe8: mov          r0, r7
004cbfea: bl           #0x441820
004cbfee: str.w        r0, [r4, #0x258]
004cbff2: cbnz         r0, #0x4cc000
004cbff4: str.w        sl, [r4, #0x258]
004cbff8: mvn          r0, #0x102
004cbffc: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc000: add.w        r1, sb, r5
004cc004: mov          r2, r7
004cc006: bl           #0x4010e0
004cc00a: add.w        r3, r7, sb
004cc00e: add.w        r8, r3, #1
004cc012: cmp          r8, r6
004cc014: bhi          #0x4cc022
004cc016: adds         r1, r3, r5
004cc018: movs         r2, #1
004cc01a: addw         r0, r4, #0x249
004cc01e: bl           #0x4010e0
004cc022: add.w        r7, r8, #1
004cc026: cmp          r7, r6
004cc028: bhi          #0x4cc038
004cc02a: add.w        r1, r8, r5
004cc02e: addw         r0, r4, #0x24a
004cc032: movs         r2, #1
004cc034: bl           #0x4010e0
004cc038: add.w        r8, r7, #1
004cc03c: cmp          r8, r6
004cc03e: bhi          #0x4cc04c
004cc040: adds         r1, r7, r5
004cc042: movs         r2, #1
004cc044: addw         r0, r4, #0x24b
004cc048: bl           #0x4010e0
004cc04c: add.w        sb, r8, #1
004cc050: cmp          sb, r6
004cc052: bhi          #0x4cc062
004cc054: add.w        r1, r8, r5
004cc058: add.w        r0, r4, #0x24c
004cc05c: movs         r2, #1
004cc05e: bl           #0x4010e0
004cc062: ldrb.w       r2, [r4, #0x24c]
004cc066: ldrb.w       r3, [r4, #0x24b]
004cc06a: ldr.w        r0, [r4, #0x25c]
004cc06e: add          r2, r3
004cc070: ldrb.w       r3, [r4, #0x24a]
004cc074: add          r2, r3
004cc076: ldrb.w       r3, [r4, #0x249]
004cc07a: add          r3, r2
004cc07c: lsls         r7, r3, #2
004cc07e: cbz          r0, #0x4cc08e
004cc080: movw         r3, #0x2148
004cc084: movt         r3, #0x5a
004cc088: ldr          r1, [pc, #0x3d4] ; literal 0x7370694e
004cc08a: ldr          r3, [r3]
004cc08c: blx          r3
004cc08e: str.w        sl, [r4, #0x25c]
004cc092: cmp          r7, #0
004cc094: ble          #0x4cc0c0
004cc096: add.w        r3, r7, sb
004cc09a: cmp          r3, r6
004cc09c: bhi          #0x4cc0c0
004cc09e: mov          r0, r7
004cc0a0: bl           #0x441820
004cc0a4: str.w        r0, [r4, #0x25c]
004cc0a8: cbnz         r0, #0x4cc0b6
004cc0aa: str.w        sl, [r4, #0x25c]
004cc0ae: mvn          r0, #0x102
004cc0b2: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc0b6: add.w        r1, sb, r5
004cc0ba: mov          r2, r7
004cc0bc: bl           #0x4010e0
004cc0c0: add.w        r3, r7, sb
004cc0c4: add.w        r8, r3, #1
004cc0c8: cmp          r8, r6
004cc0ca: bhi          #0x4cc0d8
004cc0cc: adds         r1, r3, r5
004cc0ce: movs         r2, #1
004cc0d0: addw         r0, r4, #0x24d
004cc0d4: bl           #0x4010e0
004cc0d8: add.w        r7, r8, #1
004cc0dc: cmp          r7, r6
004cc0de: bhi          #0x4cc0ee
004cc0e0: add.w        r1, r8, r5
004cc0e4: addw         r0, r4, #0x24e
004cc0e8: movs         r2, #1
004cc0ea: bl           #0x4010e0
004cc0ee: add.w        r8, r7, #1
004cc0f2: cmp          r8, r6
004cc0f4: bhi          #0x4cc102
004cc0f6: adds         r1, r7, r5
004cc0f8: movs         r2, #1
004cc0fa: addw         r0, r4, #0x24f
004cc0fe: bl           #0x4010e0
004cc102: add.w        sb, r8, #1
004cc106: cmp          sb, r6
004cc108: bhi          #0x4cc118
004cc10a: add.w        r1, r8, r5
004cc10e: add.w        r0, r4, #0x250
004cc112: movs         r2, #1
004cc114: bl           #0x4010e0
004cc118: ldrb.w       r2, [r4, #0x250]
004cc11c: ldrb.w       r3, [r4, #0x24f]
004cc120: ldr.w        r0, [r4, #0x260]
004cc124: add          r2, r3
004cc126: ldrb.w       r3, [r4, #0x24e]
004cc12a: add          r2, r3
004cc12c: ldrb.w       r3, [r4, #0x24d]
004cc130: add          r3, r2
004cc132: lsls         r7, r3, #2
004cc134: cbz          r0, #0x4cc144
004cc136: movw         r3, #0x2148
004cc13a: movt         r3, #0x5a
004cc13e: ldr          r1, [pc, #0x320] ; literal 0x7370694e
004cc140: ldr          r3, [r3]
004cc142: blx          r3
004cc144: str.w        sl, [r4, #0x260]
004cc148: cmp          r7, #0
004cc14a: ble          #0x4cc176
004cc14c: add.w        r3, r7, sb
004cc150: cmp          r3, r6
004cc152: bhi          #0x4cc176
004cc154: mov          r0, r7
004cc156: bl           #0x441820
004cc15a: str.w        r0, [r4, #0x260]
004cc15e: cbnz         r0, #0x4cc16c
004cc160: str.w        sl, [r4, #0x260]
004cc164: mvn          r0, #0x102
004cc168: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc16c: add.w        r1, sb, r5
004cc170: mov          r2, r7
004cc172: bl           #0x4010e0
004cc176: add.w        r3, r7, sb
004cc17a: add.w        r8, r3, #1
004cc17e: cmp          r8, r6
004cc180: bhi          #0x4cc18e
004cc182: adds         r1, r3, r5
004cc184: movs         r2, #1
004cc186: add.w        r0, r4, #0x668
004cc18a: bl           #0x4010e0
004cc18e: ldrb.w       r3, [r4, #0x668]
004cc192: ldr.w        r0, [r4, #0x66c]
004cc196: lsls         r7, r3, #1
004cc198: cbz          r0, #0x4cc1a8
004cc19a: movw         r3, #0x2148
004cc19e: movt         r3, #0x5a
004cc1a2: ldr          r1, [pc, #0x2bc] ; literal 0x7370694e
004cc1a4: ldr          r3, [r3]
004cc1a6: blx          r3
004cc1a8: str.w        sl, [r4, #0x66c]
004cc1ac: cmp          r7, #0
004cc1ae: ble          #0x4cc1da
004cc1b0: add.w        r3, r7, r8
004cc1b4: cmp          r3, r6
004cc1b6: bhi          #0x4cc1da
004cc1b8: mov          r0, r7
004cc1ba: bl           #0x441820
004cc1be: str.w        r0, [r4, #0x66c]
004cc1c2: cbnz         r0, #0x4cc1d0
004cc1c4: str.w        sl, [r4, #0x66c]
004cc1c8: mvn          r0, #0x102
004cc1cc: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc1d0: add.w        r1, r8, r5
004cc1d4: mov          r2, r7
004cc1d6: bl           #0x4010e0
004cc1da: add.w        r3, r7, r8
004cc1de: add.w        r8, r3, #1
004cc1e2: cmp          r8, r6
004cc1e4: bhi          #0x4cc1f2
004cc1e6: adds         r1, r3, r5
004cc1e8: movs         r2, #1
004cc1ea: add.w        r0, r4, #0x670
004cc1ee: bl           #0x4010e0
004cc1f2: ldrb.w       r3, [r4, #0x670]
004cc1f6: ldr.w        r0, [r4, #0x674]
004cc1fa: lsls         r7, r3, #1
004cc1fc: cbz          r0, #0x4cc20c
004cc1fe: movw         r3, #0x2148
004cc202: movt         r3, #0x5a
004cc206: ldr          r1, [pc, #0x258] ; literal 0x7370694e
004cc208: ldr          r3, [r3]
004cc20a: blx          r3
004cc20c: str.w        sl, [r4, #0x674]
004cc210: cmp          r7, #0
004cc212: ble          #0x4cc23e
004cc214: add.w        r3, r7, r8
004cc218: cmp          r3, r6
004cc21a: bhi          #0x4cc23e
004cc21c: mov          r0, r7
004cc21e: bl           #0x441820
004cc222: str.w        r0, [r4, #0x674]
004cc226: cbnz         r0, #0x4cc234
004cc228: str.w        sl, [r4, #0x674]
004cc22c: mvn          r0, #0x102
004cc230: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc234: add.w        r1, r8, r5
004cc238: mov          r2, r7
004cc23a: bl           #0x4010e0
004cc23e: add.w        r3, r7, r8
004cc242: add.w        r8, r3, #1
004cc246: cmp          r8, r6
004cc248: bhi          #0x4cc256
004cc24a: adds         r1, r3, r5
004cc24c: movs         r2, #1
004cc24e: add.w        r0, r4, #0x678
004cc252: bl           #0x4010e0
004cc256: ldrb.w       r3, [r4, #0x678]
004cc25a: ldr.w        r0, [r4, #0x67c]
004cc25e: lsls         r7, r3, #1
004cc260: cbz          r0, #0x4cc270
004cc262: movw         r3, #0x2148
004cc266: movt         r3, #0x5a
004cc26a: ldr          r1, [pc, #0x1f4] ; literal 0x7370694e
004cc26c: ldr          r3, [r3]
004cc26e: blx          r3
004cc270: str.w        sl, [r4, #0x67c]
004cc274: cmp          r7, #0
004cc276: ble          #0x4cc2a2
004cc278: add.w        r3, r7, r8
004cc27c: cmp          r3, r6
004cc27e: bhi          #0x4cc2a2
004cc280: mov          r0, r7
004cc282: bl           #0x441820
004cc286: str.w        r0, [r4, #0x67c]
004cc28a: cbnz         r0, #0x4cc298
004cc28c: str.w        sl, [r4, #0x67c]
004cc290: mvn          r0, #0x102
004cc294: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc298: add.w        r1, r8, r5
004cc29c: mov          r2, r7
004cc29e: bl           #0x4010e0
004cc2a2: ldrb.w       r2, [r4, #0x678]
004cc2a6: ldrb.w       r3, [r4, #0x670]
004cc2aa: ldr.w        r0, [r4, #0x680]
004cc2ae: add          r8, r7
004cc2b0: mul          r2, r2, r3
004cc2b4: ldrb.w       r3, [r4, #0x668]
004cc2b8: mul          r3, r2, r3
004cc2bc: lsls         r7, r3, #3
004cc2be: cbz          r0, #0x4cc2ce
004cc2c0: movw         r3, #0x2148
004cc2c4: movt         r3, #0x5a
004cc2c8: ldr          r1, [pc, #0x194] ; literal 0x7370694e
004cc2ca: ldr          r3, [r3]
004cc2cc: blx          r3
004cc2ce: str.w        sl, [r4, #0x680]
004cc2d2: cmp          r7, #0
004cc2d4: ble          #0x4cc300
004cc2d6: add.w        r3, r7, r8
004cc2da: cmp          r3, r6
004cc2dc: bhi          #0x4cc300
004cc2de: mov          r0, r7
004cc2e0: bl           #0x441820
004cc2e4: str.w        r0, [r4, #0x680]
004cc2e8: cbnz         r0, #0x4cc2f6
004cc2ea: str.w        sl, [r4, #0x680]
004cc2ee: mvn          r0, #0x102
004cc2f2: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc2f6: add.w        r1, r8, r5
004cc2fa: mov          r2, r7
004cc2fc: bl           #0x4010e0
004cc300: add.w        r3, r7, r8
004cc304: add.w        r8, r3, #1
004cc308: movs         r2, #0
004cc30a: cmp          r8, r6
004cc30c: strb.w       r2, [sp]
004cc310: bhi          #0x4cc32c
004cc312: adds         r1, r3, r5
004cc314: mov          r0, sp
004cc316: movs         r2, #1
004cc318: bl           #0x4010e0
004cc31c: ldrb.w       r3, [sp]
004cc320: cbz          r3, #0x4cc326
004cc322: movs         r3, #1
004cc324: b            #0x4cc328
004cc326: movs         r3, #0
004cc328: strb.w       r3, [r4, #0x684]
004cc32c: movs         r3, #0
004cc32e: add.w        r7, r8, #1
004cc332: strb.w       r3, [sp]
004cc336: cmp          r7, r6
004cc338: bhi          #0x4cc356
004cc33a: add.w        r1, r8, r5
004cc33e: mov          r0, sp
004cc340: movs         r2, #1
004cc342: bl           #0x4010e0
004cc346: ldrb.w       r3, [sp]
004cc34a: cbz          r3, #0x4cc350
004cc34c: movs         r3, #1
004cc34e: b            #0x4cc352
004cc350: movs         r3, #0
004cc352: strb.w       r3, [r4, #0x685]
004cc356: movs         r3, #0
004cc358: add.w        r8, r7, #1
004cc35c: strb.w       r3, [sp]
004cc360: cmp          r8, r6
004cc362: bhi          #0x4cc37e
004cc364: adds         r1, r7, r5
004cc366: mov          r0, sp
004cc368: movs         r2, #1
004cc36a: bl           #0x4010e0
004cc36e: ldrb.w       r3, [sp]
004cc372: cbz          r3, #0x4cc378
004cc374: movs         r3, #1
004cc376: b            #0x4cc37a
004cc378: movs         r3, #0
004cc37a: strb.w       r3, [r4, #0x686]
004cc37e: add.w        r7, r8, #2
004cc382: cmp          r7, r6
004cc384: bhi          #0x4cc394
004cc386: add.w        r1, r8, r5
004cc38a: add.w        r0, r4, #0x688
004cc38e: movs         r2, #2
004cc390: bl           #0x4010e0
004cc394: add.w        r8, r7, #2
004cc398: cmp          r8, r6
004cc39a: bhi          #0x4cc3a8
004cc39c: adds         r1, r7, r5
004cc39e: movs         r2, #2
004cc3a0: addw         r0, r4, #0x68a
004cc3a4: bl           #0x4010e0
004cc3a8: ldrh.w       r2, [r4, #0x68a]
004cc3ac: ldrh.w       r3, [r4, #0x688]
004cc3b0: ldr.w        r0, [r4, #0x68c]
004cc3b4: mul          r3, r2, r3
004cc3b8: lsls         r7, r3, #3
004cc3ba: cbz          r0, #0x4cc3ca
004cc3bc: movw         r3, #0x2148
004cc3c0: movt         r3, #0x5a
004cc3c4: ldr          r1, [pc, #0x98] ; literal 0x7370694e
004cc3c6: ldr          r3, [r3]
004cc3c8: blx          r3
004cc3ca: str.w        sl, [r4, #0x68c]
004cc3ce: cmp          r7, #0
004cc3d0: ble          #0x4cc3fc
004cc3d2: add.w        r3, r7, r8
004cc3d6: cmp          r3, r6
004cc3d8: bhi          #0x4cc3fc
004cc3da: mov          r0, r7
004cc3dc: bl           #0x441820
004cc3e0: str.w        r0, [r4, #0x68c]
004cc3e4: cbnz         r0, #0x4cc3f2
004cc3e6: str.w        sl, [r4, #0x68c]
004cc3ea: mvn          r0, #0x102
004cc3ee: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc3f2: add.w        r1, r8, r5
004cc3f6: mov          r2, r7
004cc3f8: bl           #0x4010e0
004cc3fc: ldrb.w       r2, [r4, #0x678]
004cc400: ldrb.w       r3, [r4, #0x670]
004cc404: ldr.w        r0, [r4, #0x690]
004cc408: add          r8, r7
004cc40a: mul          r2, r2, r3
004cc40e: ldrb.w       r3, [r4, #0x668]
004cc412: mul          r3, r2, r3
004cc416: lsls         r7, r3, #3
004cc418: cbz          r0, #0x4cc428
004cc41a: movw         r3, #0x2148
004cc41e: movt         r3, #0x5a
004cc422: ldr          r1, [pc, #0x3c] ; literal 0x7370694e
004cc424: ldr          r3, [r3]
004cc426: blx          r3
004cc428: str.w        sl, [r4, #0x690]
004cc42c: cmp          r7, #0
004cc42e: ble          #0x4cc45a
004cc430: add.w        r3, r7, r8
004cc434: cmp          r3, r6
004cc436: bhi          #0x4cc45a
004cc438: mov          r0, r7
004cc43a: bl           #0x441820
004cc43e: str.w        r0, [r4, #0x690]
004cc442: cbnz         r0, #0x4cc450
004cc444: str.w        sl, [r4, #0x690]
004cc448: mvn          r0, #0x102
004cc44c: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004cc450: add.w        r1, r8, r5
004cc454: mov          r2, r7
004cc456: bl           #0x4010e0
004cc45a: movs         r0, #0
004cc45c: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
