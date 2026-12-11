1000aecc: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1000aed0: add.w        fp, sp, #0x1c
1000aed4: bl           #0x10001d04
1000aed8: subw         sp, sp, #0xa98
1000aedc: mov          r7, sp
1000aede: sub          sp, #0x18
1000aee0: movw         sl, #0x9400
1000aee4: movt         sl, #0x100f
1000aee8: strd         r3, r1, [r7, #0x1c]
1000aeec: mvn          r3, #1
1000aef0: movw         r6, #0x5d1c
1000aef4: movt         r6, #0x100d
1000aef8: strd         r3, r3, [r7, #0x30]
1000aefc: ldr.w        r3, [r7, #0xac8]
1000af00: ldr.w        r4, [sl]
1000af04: ldr.w        sb, [r7, #0xac0]
1000af08: mov          r5, r0
1000af0a: movw         r8, #0x9598
1000af0e: movt         r8, #0x100f
1000af12: strd         r3, r5, [r7, #0x24]
1000af16: tst.w        r4, #8
1000af1a: strd         r6, r2, [r7, #0xc]
1000af1e: beq          #0x1000af32
1000af20: movw         r2, #0x2df0
1000af24: movt         r2, #0x100d
1000af28: ldrd         r0, r1, [r8]
1000af2c: mov          r3, r6
1000af2e: bl           #0x10005c90
1000af32: movs         r3, #0x27
1000af34: movw         r2, #0x432c
1000af38: movt         r2, #0x100d
1000af3c: str          r3, [sp]
1000af3e: movw         r3, #0x42a4
1000af42: movt         r3, #0x100d
1000af46: add.w        r4, r5, #0x144
1000af4a: movw         r1, #0xffff
1000af4e: movs         r0, #5
1000af50: str          r4, [r7, #0x14]
1000af52: str          r4, [r7, #8]
1000af54: str          r4, [sp, #4]
1000af56: bl           #0x10005d0c
1000af5a: movw         r2, #0xf468
1000af5e: movt         r2, #0x1007
1000af62: mov          r0, r4
1000af64: ldr          r2, [r2]
1000af66: blx          r2
1000af68: mov          r0, r5
1000af6a: bl           #0x10008714
1000af6e: mov          r4, r0
1000af70: cmp          r4, #0
1000af72: bge          #0x1000afd2
1000af74: movw         r2, #0x493
1000af78: movw         r3, #0x53b4
1000af7c: movt         r3, #0x100d
1000af80: str          r2, [sp]
1000af82: movw         r2, #0x4278
1000af86: movt         r2, #0x100d
1000af8a: str          r0, [sp, #8]
1000af8c: movw         r1, #0xffff
1000af90: movs         r0, #2
1000af92: str          r6, [sp, #4]
1000af94: bl           #0x10005d0c
1000af98: movs         r3, #0x31
1000af9a: ldr          r5, [r7, #0x14]
1000af9c: movw         r2, #0x4364
1000afa0: movt         r2, #0x100d
1000afa4: str          r3, [sp]
1000afa6: movw         r3, #0x42a4
1000afaa: movt         r3, #0x100d
1000afae: movw         r1, #0xffff
1000afb2: movs         r0, #5
1000afb4: str          r5, [sp, #4]
1000afb6: bl           #0x10005d0c
1000afba: movw         r2, #0xf46c
1000afbe: movt         r2, #0x1007
1000afc2: mov          r0, r5
1000afc4: ldr          r2, [r2]
1000afc6: blx          r2
1000afc8: ldr.w        r2, [sl]
1000afcc: tst.w        r2, #8
1000afd0: b            #0x1000b4ae
1000afd2: movs         r3, #0
1000afd4: movw         sl, #0xf080
1000afd8: movt         sl, #0x1007
1000afdc: adds.w       r4, r7, #0x48
1000afe0: movs         r5, #0x13
1000afe2: strd         r3, r3, [r7, #0x38]
1000afe6: strb.w       r3, [r7, #0x40]
1000afea: str          r3, [r7, #0x44]
1000afec: mov          r8, r3
1000afee: mvns         r6, r3
1000aff0: ldr.w        r3, [sl]
1000aff4: str          r8, [r4], #0x84
1000aff8: nop          
1000affa: sub.w        r0, r4, #0x80
1000affe: blx          r3
1000b000: subs         r5, r5, #1
1000b002: strd         r6, r6, [r4, #-0x10]
1000b006: strd         r6, r6, [r4, #-0x8]
1000b00a: cmp          r5, #0
1000b00c: strb         r8, [r4, #-0x30]
1000b010: bge          #0x1000aff0
1000b012: ldr.w        r3, [r7, #0xac4]
1000b016: cbnz         r3, #0x1000b01e
1000b018: movs         r2, #0
1000b01a: str          r2, [r7, #0x14]
1000b01c: b            #0x1000b022
1000b01e: movs         r3, #1
1000b020: str          r3, [r7, #0x14]
1000b022: ldr.w        sl, [r7, #0x28]
1000b026: movw         r6, #0x5d1c
1000b02a: movt         r6, #0x100d
1000b02e: movw         r8, #0x9598
1000b032: movt         r8, #0x100f
1000b036: ldr.w        r3, [sl, #0xe0]
1000b03a: cmp          r3, #0
1000b03c: beq.w        #0x1000b448
1000b040: ldr          r2, [r7, #0x10]
1000b042: ldr          r2, [r2, #4]
1000b044: cmp          r2, #0
1000b046: beq.w        #0x1000b448
1000b04a: ldrd         r2, r1, [r7, #0x1c]
1000b04e: mov          r0, sl
1000b050: bl           #0x1000bf58
1000b054: cmp          r0, #0
1000b056: bge          #0x1000b07e
1000b058: mov.w        r2, #0x4a0
1000b05c: movw         r1, #0x53b4
1000b060: movt         r1, #0x100d
1000b064: mov          r3, r6
1000b066: bl           #0x10005e40
1000b06a: mov          r4, r0
1000b06c: adds.w       r0, r7, #8
1000b070: bl           #0x10005ef4
1000b074: adds.w       r0, r7, #0xc
1000b078: bl           #0x10005e7c
1000b07c: b            #0x1000b4c2
1000b07e: bl           #0x1000cd8c
1000b082: movw         r3, #0x4a4
1000b086: movw         r2, #0x5d3c
1000b08a: movt         r2, #0x100d
1000b08e: str          r3, [sp]
1000b090: movw         r3, #0x53b4
1000b094: movt         r3, #0x100d
1000b098: movw         r1, #0xffff
1000b09c: movs         r0, #4
1000b09e: bl           #0x10005d0c
1000b0a2: ldrd         r4, r2, [sl, #0xdc]
1000b0a6: adds.w       r1, r7, #0x38
1000b0aa: nop          
1000b0ac: mov          r0, r4
1000b0ae: ldr          r4, [r4]
1000b0b0: ldr          r4, [r4, #0x14]
1000b0b2: blx          r4
1000b0b4: cbz          r0, #0x1000b112
1000b0b6: movw         r2, #0x4aa
1000b0ba: movw         r3, #0x53b4
1000b0be: movt         r3, #0x100d
1000b0c2: str          r2, [sp]
1000b0c4: movw         r2, #0x5d60
1000b0c8: movt         r2, #0x100d
1000b0cc: str          r0, [sp, #4]
1000b0ce: movw         r1, #0xffff
1000b0d2: movs         r0, #2
1000b0d4: bl           #0x10005d0c
1000b0d8: movw         r2, #0x4ab
1000b0dc: ldr.w        r4, [pc, #0x40c] ; 0x80004005
1000b0e0: movw         r3, #0x53b4
1000b0e4: movt         r3, #0x100d
1000b0e8: str          r2, [sp]
1000b0ea: movw         r2, #0x4278
1000b0ee: movt         r2, #0x100d
1000b0f2: movw         r1, #0xffff
1000b0f6: movs         r0, #2
1000b0f8: str          r4, [sp, #8]
1000b0fa: str          r6, [sp, #4]
1000b0fc: bl           #0x10005d0c
1000b100: adds.w       r0, r7, #8
1000b104: bl           #0x10005ef4
1000b108: adds.w       r0, r7, #0xc
1000b10c: bl           #0x10005e7c
1000b110: b            #0x1000b4c2
1000b112: movw         r3, #0x4ae
1000b116: movw         r2, #0x5d8c
1000b11a: movt         r2, #0x100d
1000b11e: str          r3, [sp]
1000b120: movw         r3, #0x53b4
1000b124: movt         r3, #0x100d
1000b128: movw         r1, #0xffff
1000b12c: movs         r0, #4
1000b12e: bl           #0x10005d0c
1000b132: bl           #0x1000cd8c
1000b136: movs         r3, #0
1000b138: str          r3, [r7, #0x18]
1000b13a: ldr.w        r3, [sl, #0xe0]
1000b13e: movw         r1, #0x5db0
1000b142: movt         r1, #0x100d
1000b146: adds.w       r2, r7, #0x18
1000b14a: mov          r0, r3
1000b14c: ldr          r3, [r3]
1000b14e: nop          
1000b150: ldr          r3, [r3, #0x14]
1000b152: blx          r3
1000b154: mov          r5, r0
1000b156: cbz          r5, #0x1000b184
1000b158: movw         r2, #0x56b0
1000b15c: movt         r2, #0x100d
1000b160: movw         r3, #0x53b4
1000b164: movt         r3, #0x100d
1000b168: str          r0, [sp, #4]
1000b16a: movw         r4, #0x4b4
1000b16e: movw         r1, #0xffff
1000b172: movs         r0, #2
1000b174: str          r4, [sp]
1000b176: bl           #0x10005d0c
1000b17a: mov          r0, r5
1000b17c: bl           #0x100072f8
1000b180: mov          r2, r4
1000b182: b            #0x1000b05c
1000b184: ldr          r3, [r7, #0x18]
1000b186: ldr.w        r8, [r7, #0x10]
1000b18a: movw         r1, #0x5dbc
1000b18e: movt         r1, #0x100d
1000b192: mov          r0, r3
1000b194: ldr          r3, [r3]
1000b196: ldr.w        r2, [r8, #4]
1000b19a: nop          
1000b19c: ldr          r3, [r3, #0x1c]
1000b19e: blx          r3
1000b1a0: mov          r5, r0
1000b1a2: cbz          r5, #0x1000b1d0
1000b1a4: movw         r2, #0x56b0
1000b1a8: movt         r2, #0x100d
1000b1ac: movw         r3, #0x53b4
1000b1b0: movt         r3, #0x100d
1000b1b4: str          r0, [sp, #4]
1000b1b6: movw         r4, #0x4b7
1000b1ba: movw         r1, #0xffff
1000b1be: movs         r0, #2
1000b1c0: str          r4, [sp]
1000b1c2: bl           #0x10005d0c
1000b1c6: mov          r0, r5
1000b1c8: bl           #0x100072f8
1000b1cc: mov          r2, r4
1000b1ce: b            #0x1000b05c
1000b1d0: movs         r3, #0
1000b1d2: str          r3, [r7, #4]
1000b1d4: movs         r2, #0
1000b1d6: str          r2, [r7]
1000b1d8: cmp.w        sb, #0
1000b1dc: beq.w        #0x1000b33c
1000b1e0: ldr.w        r3, [sb]
1000b1e4: movw         r1, #0x4f5c
1000b1e8: movt         r1, #0x100d
1000b1ec: adds         r2, r7, #4
1000b1ee: ldr          r3, [r3]
1000b1f0: mov          r0, sb
1000b1f2: blx          r3
1000b1f4: cmp          r0, #0
1000b1f6: blt.w        #0x1000b338
1000b1fa: mov          r0, r7
1000b1fc: bl           #0x10005b78
1000b200: ldr          r3, [r7, #4]
1000b202: mov          r2, r0
1000b204: movw         r1, #0x4f6c
1000b208: movt         r1, #0x100d
1000b20c: mov          r0, r3
1000b20e: ldr          r3, [r3]
1000b210: ldr          r3, [r3, #0xc]
1000b212: blx          r3
1000b214: cmp          r0, #0
1000b216: blt.w        #0x1000b338
1000b21a: movw         r3, #0x4c1
1000b21e: movw         r2, #0x5dc8
1000b222: movt         r2, #0x100d
1000b226: str          r3, [sp]
1000b228: movw         r3, #0x53b4
1000b22c: movt         r3, #0x100d
1000b230: movw         r1, #0xffff
1000b234: movs         r0, #4
1000b236: bl           #0x10005d0c
1000b23a: movs         r3, #0
1000b23c: str          r3, [r7, #0x10]
1000b23e: ldr.w        r3, [sl, #0xe0]
1000b242: movw         r1, #0x5330
1000b246: movt         r1, #0x100d
1000b24a: adds.w       r2, r7, #0x10
1000b24e: mov          r0, r3
1000b250: ldr          r3, [r3]
1000b252: ldr          r3, [r3, #0x14]
1000b254: blx          r3
1000b256: mov          r5, r0
1000b258: cbz          r5, #0x1000b2ba
1000b25a: movw         r2, #0x56b0
1000b25e: movt         r2, #0x100d
1000b262: movw         r3, #0x53b4
1000b266: movt         r3, #0x100d
1000b26a: str          r0, [sp, #4]
1000b26c: movw         r4, #0x4c3
1000b270: movw         r1, #0xffff
1000b274: movs         r0, #2
1000b276: str          r4, [sp]
1000b278: bl           #0x10005d0c
1000b27c: mov          r0, r5
1000b27e: bl           #0x100072f8
1000b282: movw         r1, #0x53b4
1000b286: movt         r1, #0x100d
1000b28a: mov          r3, r6
1000b28c: mov          r2, r4
1000b28e: bl           #0x10005e40
1000b292: mov          r4, r0
1000b294: ldr          r3, [r7]
1000b296: cbz          r3, #0x1000b2a4
1000b298: movs         r2, #0
1000b29a: str          r2, [r7]
1000b29c: mov          r0, r3
1000b29e: ldr          r3, [r3]
1000b2a0: ldr          r3, [r3, #8]
1000b2a2: blx          r3
1000b2a4: ldr          r3, [r7, #4]
1000b2a6: cmp          r3, #0
1000b2a8: beq.w        #0x1000b06c
1000b2ac: movs         r2, #0
1000b2ae: str          r2, [r7, #4]
1000b2b0: mov          r0, r3
1000b2b2: ldr          r3, [r3]
1000b2b4: ldr          r3, [r3, #8]
1000b2b6: blx          r3
1000b2b8: b            #0x1000b06c
1000b2ba: ldr          r4, [r7, #0x10]
1000b2bc: movw         r1, #0x5df0
1000b2c0: movt         r1, #0x100d
1000b2c4: movs         r3, #4
1000b2c6: mov          r0, r4
1000b2c8: ldr          r4, [r4]
1000b2ca: mov          r2, r7
1000b2cc: nop          
1000b2ce: ldr          r4, [r4, #0x70]
1000b2d0: blx          r4
1000b2d2: mov          r5, r0
1000b2d4: cmp          r5, #0
1000b2d6: beq          #0x1000b368
1000b2d8: movw         r2, #0x56b0
1000b2dc: movt         r2, #0x100d
1000b2e0: movw         r3, #0x53b4
1000b2e4: movt         r3, #0x100d
1000b2e8: str          r0, [sp, #4]
1000b2ea: movw         r4, #0x4c4
1000b2ee: movw         r1, #0xffff
1000b2f2: movs         r0, #2
1000b2f4: str          r4, [sp]
1000b2f6: bl           #0x10005d0c
1000b2fa: mov          r0, r5
1000b2fc: bl           #0x100072f8
1000b300: movw         r1, #0x53b4
1000b304: movt         r1, #0x100d
1000b308: mov          r3, r6
1000b30a: mov          r2, r4
1000b30c: bl           #0x10005e40
1000b310: mov          r4, r0
1000b312: ldr          r3, [r7]
1000b314: cbz          r3, #0x1000b322
1000b316: movs         r2, #0
1000b318: str          r2, [r7]
1000b31a: mov          r0, r3
1000b31c: ldr          r3, [r3]
1000b31e: ldr          r3, [r3, #8]
1000b320: blx          r3
1000b322: ldr          r3, [r7, #4]
1000b324: cmp          r3, #0
1000b326: beq.w        #0x1000b06c
1000b32a: movs         r2, #0
1000b32c: str          r2, [r7, #4]
1000b32e: mov          r0, r3
1000b330: ldr          r3, [r3]
1000b332: ldr          r3, [r3, #8]
1000b334: blx          r3
1000b336: b            #0x1000b06c
1000b338: ldrd         r2, r3, [r7]
1000b33c: str          r3, [sp, #0xc]
1000b33e: movs         r3, #1
1000b340: str          r3, [sp, #4]
1000b342: movw         r3, #0x4c9
1000b346: str          r3, [sp]
1000b348: movw         r3, #0x53b4
1000b34c: movt         r3, #0x100d
1000b350: str          r2, [sp, #0x10]
1000b352: movw         r2, #0x5e00
1000b356: movt         r2, #0x100d
1000b35a: movw         r1, #0xffff
1000b35e: movs         r0, #4
1000b360: str.w        sb, [sp, #8]
1000b364: bl           #0x10005d0c
1000b368: ldrd         r3, r2, [r7, #0x14]
1000b36c: mov          r1, r8
1000b36e: mov          r0, sl
1000b370: str          r3, [sp]
1000b372: adds.w       r3, r7, #0x38
1000b376: bl           #0x1000b4f4
1000b37a: movw         r1, #0x53b4
1000b37e: movt         r1, #0x100d
1000b382: mov          r3, r6
1000b384: movw         r2, #0x4cd
1000b388: mov          r4, r0
1000b38a: bl           #0x10005e40
1000b38e: cmp          r4, #0
1000b390: blt          #0x1000b3d8
1000b392: cmp.w        sb, #0
1000b396: beq          #0x1000b3d8
1000b398: ldr          r3, [r7, #0x24]
1000b39a: ldr          r2, [r7, #0x1c]
1000b39c: adds.w       r1, r7, #0x38
1000b3a0: str          r3, [sp]
1000b3a2: mov          r3, sb
1000b3a4: mov          r0, sl
1000b3a6: bl           #0x1000b74c
1000b3aa: ldr          r3, [pc, #0x144] ; 0xc00d36d6
1000b3ac: mov          r4, r0
1000b3ae: cmp          r4, r3
1000b3b0: bne          #0x1000b3d8
1000b3b2: ldr          r3, [r7]
1000b3b4: cbz          r3, #0x1000b3d8
1000b3b6: movw         r3, #0x4d7
1000b3ba: movw         r2, #0x5e64
1000b3be: movt         r2, #0x100d
1000b3c2: str          r3, [sp]
1000b3c4: movw         r3, #0x53b4
1000b3c8: movt         r3, #0x100d
1000b3cc: movw         r1, #0xffff
1000b3d0: movs         r0, #4
1000b3d2: bl           #0x10005d0c
1000b3d6: movs         r4, #0
1000b3d8: movw         r3, #0x4de
1000b3dc: movw         r2, #0x5e98
1000b3e0: movt         r2, #0x100d
1000b3e4: str          r3, [sp]
1000b3e6: movw         r3, #0x53b4
1000b3ea: movt         r3, #0x100d
1000b3ee: movw         r1, #0xffff
1000b3f2: movs         r0, #4
1000b3f4: bl           #0x10005d0c
1000b3f8: ldr.w        r3, [sl, #0xdc]
1000b3fc: adds.w       r1, r7, #0x38
1000b400: mov          r0, r3
1000b402: ldr          r3, [r3]
1000b404: ldr          r3, [r3, #0x2c]
1000b406: blx          r3
1000b408: bl           #0x1000cd8c
1000b40c: movw         r1, #0x53b4
1000b410: movt         r1, #0x100d
1000b414: mov          r3, r6
1000b416: movw         r2, #0x4e4
1000b41a: mov          r0, r4
1000b41c: bl           #0x10005e40
1000b420: mov          r4, r0
1000b422: ldr          r3, [r7]
1000b424: cbz          r3, #0x1000b432
1000b426: movs         r2, #0
1000b428: str          r2, [r7]
1000b42a: mov          r0, r3
1000b42c: ldr          r3, [r3]
1000b42e: ldr          r3, [r3, #8]
1000b430: blx          r3
1000b432: ldr          r3, [r7, #4]
1000b434: cmp          r3, #0
1000b436: beq.w        #0x1000b06c
1000b43a: movs         r2, #0
1000b43c: str          r2, [r7, #4]
1000b43e: mov          r0, r3
1000b440: ldr          r3, [r3]
1000b442: ldr          r3, [r3, #8]
1000b444: blx          r3
1000b446: b            #0x1000b06c
1000b448: movw         r3, #0x49c
1000b44c: ldr          r4, [pc, #0x9c] ; 0x80004005
1000b44e: movw         r2, #0x4278
1000b452: movt         r2, #0x100d
1000b456: str          r3, [sp]
1000b458: movw         r3, #0x53b4
1000b45c: movt         r3, #0x100d
1000b460: movw         r1, #0xffff
1000b464: movs         r0, #2
1000b466: str          r4, [sp, #8]
1000b468: str          r6, [sp, #4]
1000b46a: bl           #0x10005d0c
1000b46e: movs         r3, #0x31
1000b470: movw         r2, #0x4364
1000b474: movt         r2, #0x100d
1000b478: str          r3, [sp]
1000b47a: movw         r3, #0x42a4
1000b47e: movt         r3, #0x100d
1000b482: add.w        r5, sl, #0x144
1000b486: movw         r1, #0xffff
1000b48a: movs         r0, #5
1000b48c: str          r5, [sp, #4]
1000b48e: bl           #0x10005d0c
1000b492: movw         r3, #0xf46c
1000b496: movt         r3, #0x1007
1000b49a: mov          r0, r5
1000b49c: ldr          r3, [r3]
1000b49e: blx          r3
1000b4a0: movw         r3, #0x9400
1000b4a4: movt         r3, #0x100f
1000b4a8: ldr          r3, [r3]
1000b4aa: tst.w        r3, #8
1000b4ae: beq          #0x1000b4c2
1000b4b0: movw         r2, #0x31a8
1000b4b4: movt         r2, #0x100d
1000b4b8: ldrd         r0, r1, [r8]
1000b4bc: mov          r3, r6
1000b4be: bl           #0x10005c90
1000b4c2: mov          r0, r4
1000b4c4: add.w        sp, sp, #0xab0
1000b4c8: bl           #0x10001d1c
1000b4cc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
