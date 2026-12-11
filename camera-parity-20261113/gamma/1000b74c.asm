1000b74c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1000b750: add.w        fp, sp, #0x1c
1000b754: sub          sp, #0x44
1000b756: mov          r7, sp
1000b758: sub          sp, #0x20
1000b75a: mov          r5, r3
1000b75c: mvn          r3, #1
1000b760: strd         r3, r3, [r7, #0x38]
1000b764: movw         r3, #0x9400
1000b768: movt         r3, #0x100f
1000b76c: movw         sl, #0x5f5c
1000b770: movt         sl, #0x100d
1000b774: movw         sb, #0x9598
1000b778: movt         sb, #0x100f
1000b77c: ldr          r4, [r3]
1000b77e: mov          r6, r2
1000b780: mov          r8, r1
1000b782: tst.w        r4, #8
1000b786: strd         r1, sl, [r7, #0x24]
1000b78a: str          r0, [r7, #0x18]
1000b78c: beq          #0x1000b7a0
1000b78e: movw         r2, #0x2df0
1000b792: movt         r2, #0x100d
1000b796: ldrd         r0, r1, [sb]
1000b79a: mov          r3, sl
1000b79c: bl           #0x10005c90
1000b7a0: ldrb.w       r2, [r8, #8]
1000b7a4: ldr.w        r3, [r8, #0xc]
1000b7a8: cbnz         r2, #0x1000b7fa
1000b7aa: str          r3, [sp, #8]
1000b7ac: mov.w        r3, #0x540
1000b7b0: str          r3, [sp]
1000b7b2: movw         r3, #0x53b4
1000b7b6: movt         r3, #0x100d
1000b7ba: str          r2, [sp, #4]
1000b7bc: movw         r2, #0x5f84
1000b7c0: movt         r2, #0x100d
1000b7c4: movw         r1, #0xffff
1000b7c8: movs         r0, #2
1000b7ca: bl           #0x10005d0c
1000b7ce: movw         r2, #0x541
1000b7d2: ldr.w        r4, [pc, #0x440] ; 0x80070057
1000b7d6: movw         r3, #0x53b4
1000b7da: movt         r3, #0x100d
1000b7de: str          r2, [sp]
1000b7e0: movw         r2, #0x4278
1000b7e4: movt         r2, #0x100d
1000b7e8: movw         r1, #0xffff
1000b7ec: movs         r0, #2
1000b7ee: str          r4, [sp, #8]
1000b7f0: str.w        sl, [sp, #4]
1000b7f4: bl           #0x10005d0c
1000b7f8: b            #0x1000bbcc
1000b7fa: cbnz         r3, #0x1000b824
1000b7fc: movs         r3, #0
1000b7fe: str          r3, [sp, #4]
1000b800: movw         r3, #0x546
1000b804: movw         r2, #0x5fc0
1000b808: movt         r2, #0x100d
1000b80c: str          r3, [sp]
1000b80e: movw         r3, #0x53b4
1000b812: movt         r3, #0x100d
1000b816: movw         r1, #0xffff
1000b81a: movs         r0, #4
1000b81c: bl           #0x10005d0c
1000b820: ldr          r4, [pc, #0x3f4] ; 0xc00d36d6
1000b822: b            #0x1000bbcc
1000b824: movs         r3, #0
1000b826: strd         r3, r3, [r7]
1000b82a: str          r3, [r7, #8]
1000b82c: ldr          r3, [r6, #0x14]
1000b82e: movs         r4, #0
1000b830: str          r4, [r7, #0x30]
1000b832: add.w        r3, r3, r3, lsr #1
1000b836: str          r3, [r7, #0x1c]
1000b838: movs         r3, #0
1000b83a: strb.w       r3, [r7, #0x34]
1000b83e: cbz          r5, #0x1000b85a
1000b840: ldr          r3, [r5]
1000b842: mov          r0, r5
1000b844: ldr          r3, [r3, #4]
1000b846: blx          r3
1000b848: ldr          r3, [r7, #0x30]
1000b84a: mov          r4, r5
1000b84c: str          r5, [r7, #0x30]
1000b84e: cbz          r3, #0x1000b85a
1000b850: mov          r0, r3
1000b852: ldr          r3, [r3]
1000b854: ldr          r3, [r3, #8]
1000b856: blx          r3
1000b858: ldr          r4, [r7, #0x30]
1000b85a: cbnz         r4, #0x1000b860
1000b85c: ldr          r4, [pc, #0x3b4] ; 0x80070057
1000b85e: b            #0x1000b87c
1000b860: mov          r0, r4
1000b862: ldr          r4, [r4]
1000b864: adds.w       r3, r7, #8
1000b868: adds         r2, r7, #4
1000b86a: ldr          r4, [r4, #0xc]
1000b86c: mov          r1, r7
1000b86e: blx          r4
1000b870: mov          r4, r0
1000b872: cmp          r4, #0
1000b874: bge          #0x1000b882
1000b876: movs         r3, #0
1000b878: strb.w       r3, [r7, #0x34]
1000b87c: movw         r3, #0x553
1000b880: b            #0x1000bb80
1000b882: movs         r3, #1
1000b884: strb.w       r3, [r7, #0x34]
1000b888: ldr          r3, [r7]
1000b88a: cmp          r3, #0
1000b88c: beq.w        #0x1000bb7a
1000b890: ldr          r3, [r7, #8]
1000b892: cmp          r3, #0
1000b894: beq.w        #0x1000bb7a
1000b898: str          r3, [sp, #8]
1000b89a: ldr          r3, [r7, #4]
1000b89c: ldr          r2, [r6, #0x18]
1000b89e: movw         r1, #0xffff
1000b8a2: str          r3, [sp, #4]
1000b8a4: movw         r3, #0x55c
1000b8a8: str          r3, [sp]
1000b8aa: movw         r3, #0x53b4
1000b8ae: movt         r3, #0x100d
1000b8b2: str          r2, [r7, #0x10]
1000b8b4: movw         r2, #0x6024
1000b8b8: movt         r2, #0x100d
1000b8bc: movs         r0, #4
1000b8be: bl           #0x10005d0c
1000b8c2: ldr.w        r3, [r8, #0xc]
1000b8c6: movw         r2, #0x6064
1000b8ca: movt         r2, #0x100d
1000b8ce: movw         r1, #0xffff
1000b8d2: str          r3, [sp, #8]
1000b8d4: ldrb.w       r3, [r8, #8]
1000b8d8: movs         r0, #4
1000b8da: str          r3, [sp, #4]
1000b8dc: movw         r3, #0x55d
1000b8e0: str          r3, [sp]
1000b8e2: movw         r3, #0x53b4
1000b8e6: movt         r3, #0x100d
1000b8ea: bl           #0x10005d0c
1000b8ee: ldr.w        r3, [r8, #0xc]
1000b8f2: mov.w        sb, #0
1000b8f6: cmp          r3, #0
1000b8f8: beq.w        #0x1000bb56
1000b8fc: add.w        r5, r8, #0x10
1000b900: movw         r4, #0x565
1000b904: ldrd         r2, r3, [r6, #0x10]
1000b908: ldr          r1, [r5, #4]
1000b90a: movs         r0, #4
1000b90c: str          r3, [sp, #0x1c]
1000b90e: ldr          r3, [r5, #0x10]
1000b910: str          r2, [sp, #0x18]
1000b912: ldr          r2, [r5, #0xc]
1000b914: str          r1, [sp, #0x14]
1000b916: ldr          r1, [r5], #0x84
1000b91a: str          r3, [sp, #0x10]
1000b91c: movw         r3, #0x53b4
1000b920: movt         r3, #0x100d
1000b924: str          r2, [sp, #0xc]
1000b926: movw         r2, #0x60a8
1000b92a: movt         r2, #0x100d
1000b92e: str          r1, [sp, #8]
1000b930: movw         r1, #0xffff
1000b934: str.w        sb, [sp, #4]
1000b938: str          r4, [sp]
1000b93a: bl           #0x10005d0c
1000b93e: ldr          r3, [r5, #-0x84]
1000b942: cmp          r3, #2
1000b944: bne          #0x1000b962
1000b946: ldr          r3, [r5, #-0x80]
1000b94a: cmp          r3, #0x17
1000b94c: bne          #0x1000b962
1000b94e: ldr          r2, [r5, #-0x78]
1000b952: ldr          r3, [r6, #0x10]
1000b954: cmp          r2, r3
1000b956: bne          #0x1000b962
1000b958: ldr          r2, [r5, #-0x74]
1000b95c: ldr          r3, [r6, #0x14]
1000b95e: cmp          r2, r3
1000b960: beq          #0x1000b970
1000b962: ldr.w        r3, [r8, #0xc]
1000b966: add.w        sb, sb, #1
1000b96a: cmp          sb, r3
1000b96c: blo          #0x1000b904
1000b96e: b            #0x1000bb56
1000b970: movw         r3, #0x56c
1000b974: movw         r2, #0x611c
1000b978: movt         r2, #0x100d
1000b97c: str          r3, [sp]
1000b97e: movw         r3, #0x53b4
1000b982: movt         r3, #0x100d
1000b986: movw         r1, #0xffff
1000b98a: movs         r0, #4
1000b98c: bl           #0x10005d0c
1000b990: movs         r3, #0
1000b992: str          r3, [r7, #0xc]
1000b994: str          r3, [r7, #0x14]
1000b996: ldr          r3, [r7, #0x18]
1000b998: adds.w       r2, r7, #0x14
1000b99c: str          r2, [sp]
1000b99e: ldr.w        r4, [r3, #0xdc]
1000b9a2: adds.w       r3, r7, #0xc
1000b9a6: mov          r2, sb
1000b9a8: mov          r0, r4
1000b9aa: ldr          r4, [r4]
1000b9ac: mov          r1, r8
1000b9ae: ldr          r4, [r4, #0x1c]
1000b9b0: blx          r4
1000b9b2: cbz          r0, #0x1000b9be
1000b9b4: movw         r2, #0x574
1000b9b8: ldr          r4, [pc, #0x254] ; 0x80004005
1000b9ba: str          r2, [sp]
1000b9bc: b            #0x1000bb82
1000b9be: movw         r3, #0xf07c
1000b9c2: movt         r3, #0x1007
1000b9c6: ldr          r4, [r7]
1000b9c8: ldr.w        r8, [r7, #0xc]
1000b9cc: ldr          r3, [r3]
1000b9ce: ldr          sl, [r5, #-0x60]
1000b9d2: sub.w        r0, r5, #0x80
1000b9d6: blx          r3
1000b9d8: ldr          r3, [r7, #0x10]
1000b9da: ldr          r5, [r7, #0x1c]
1000b9dc: movw         r2, #0x6148
1000b9e0: movt         r2, #0x100d
1000b9e4: str          r3, [sp, #0x10]
1000b9e6: ldr          r3, [r6, #0x14]
1000b9e8: str          r0, [r7, #0x20]
1000b9ea: str          r0, [sp, #0x18]
1000b9ec: str          r3, [sp, #8]
1000b9ee: ldr          r3, [r6, #0x10]
1000b9f0: movw         r1, #0xffff
1000b9f4: movs         r0, #4
1000b9f6: str          r3, [sp, #4]
1000b9f8: movw         r3, #0x57d
1000b9fc: str          r3, [sp]
1000b9fe: movw         r3, #0x53b4
1000ba02: movt         r3, #0x100d
1000ba06: str          r5, [sp, #0x14]
1000ba08: str.w        sl, [sp, #0xc]
1000ba0c: bl           #0x10005d0c
1000ba10: ldr          r2, [r7, #4]
1000ba12: ldr          r3, [r7, #0x20]
1000ba14: cmp          r3, r2
1000ba16: bls          #0x1000ba4a
1000ba18: str          r3, [sp, #8]
1000ba1a: movw         r3, #0x581
1000ba1e: str          r3, [sp]
1000ba20: movw         r3, #0x53b4
1000ba24: movt         r3, #0x100d
1000ba28: str          r2, [sp, #4]
1000ba2a: movw         r2, #0x61d0
1000ba2e: movt         r2, #0x100d
1000ba32: movw         r1, #0xffff
1000ba36: movs         r0, #2
1000ba38: bl           #0x10005d0c
1000ba3c: movw         sl, #0x5f5c
1000ba40: movt         sl, #0x100d
1000ba44: movw         r3, #0x582
1000ba48: b            #0x1000bb7e
1000ba4a: ldr          r2, [r7, #0x10]
1000ba4c: cmp          r2, sl
1000ba4e: bne          #0x1000ba5c
1000ba50: mov          r2, r3
1000ba52: mov          r1, r8
1000ba54: mov          r0, r4
1000ba56: bl           #0x1007e144
1000ba5a: b            #0x1000ba72
1000ba5c: cbz          r5, #0x1000ba72
1000ba5e: mov          r2, sl
1000ba60: mov          r1, r8
1000ba62: mov          r0, r4
1000ba64: bl           #0x1007e144
1000ba68: ldr          r3, [r6, #0x18]
1000ba6a: add          r8, sl
1000ba6c: add          r4, r3
1000ba6e: subs         r5, r5, #1
1000ba70: bne          #0x1000ba5e
1000ba72: ldr          r4, [r7, #0x68]
1000ba74: cmp          r4, #0
1000ba76: beq          #0x1000bb1a
1000ba78: movs         r3, #0
1000ba7a: str          r3, [r7, #0x10]
1000ba7c: ldr          r3, [r7, #0x14]
1000ba7e: movw         r1, #0x6224
1000ba82: movt         r1, #0x100d
1000ba86: adds.w       r2, r7, #0x10
1000ba8a: mov          r0, r3
1000ba8c: ldr          r3, [r3]
1000ba8e: ldr          r3, [r3, #0xc]
1000ba90: blx          r3
1000ba92: cbnz         r0, #0x1000baf2
1000ba94: mov          r0, r4
1000ba96: ldr          r4, [r4]
1000ba98: ldr          r2, [r7, #0x10]
1000ba9a: movw         r1, #0x6224
1000ba9e: movt         r1, #0x100d
1000baa2: ldr          r4, [r4, #0x28]
1000baa4: movs         r3, #1
1000baa6: str          r3, [sp]
1000baa8: blx          r4
1000baaa: mov          r5, r0
1000baac: cbz          r5, #0x1000bb1a
1000baae: movw         r2, #0x56b0
1000bab2: movt         r2, #0x100d
1000bab6: movw         r3, #0x53b4
1000baba: movt         r3, #0x100d
1000babe: str          r0, [sp, #4]
1000bac0: movw         r4, #0x59a
1000bac4: movw         r1, #0xffff
1000bac8: movs         r0, #2
1000baca: str          r4, [sp]
1000bacc: bl           #0x10005d0c
1000bad0: mov          r0, r5
1000bad2: bl           #0x100072f8
1000bad6: movw         sl, #0x5f5c
1000bada: movt         sl, #0x100d
1000bade: movw         r1, #0x53b4
1000bae2: movt         r1, #0x100d
1000bae6: mov          r2, r4
1000bae8: mov          r3, sl
1000baea: bl           #0x10005e40
1000baee: mov          r4, r0
1000baf0: b            #0x1000bba2
1000baf2: mvn          r3, #0x106
1000baf6: cmp          r0, r3
1000baf8: beq          #0x1000bb1a
1000bafa: movw         r3, #0x59e
1000bafe: movw         r2, #0x6230
1000bb02: movt         r2, #0x100d
1000bb06: str          r3, [sp]
1000bb08: movw         r3, #0x53b4
1000bb0c: movt         r3, #0x100d
1000bb10: movw         r1, #0xffff
1000bb14: movs         r0, #2
1000bb16: bl           #0x10005d0c
1000bb1a: movw         r3, #0x5a2
1000bb1e: movw         r2, #0x626c
1000bb22: movt         r2, #0x100d
1000bb26: str          r3, [sp]
1000bb28: movw         r3, #0x53b4
1000bb2c: movt         r3, #0x100d
1000bb30: movw         r1, #0xffff
1000bb34: movs         r0, #4
1000bb36: bl           #0x10005d0c
1000bb3a: ldr          r2, [r7, #0x18]
1000bb3c: ldr          r1, [r7, #0x24]
1000bb3e: ldr.w        r3, [r2, #0xdc]
1000bb42: mov          r2, sb
1000bb44: mov          r0, r3
1000bb46: ldr          r3, [r3]
1000bb48: ldr          r3, [r3, #0x24]
1000bb4a: blx          r3
1000bb4c: movw         sl, #0x5f5c
1000bb50: movt         sl, #0x100d
1000bb54: b            #0x1000bb76
1000bb56: movw         r3, #0x5b9
1000bb5a: movw         r2, #0x6290
1000bb5e: movt         r2, #0x100d
1000bb62: str          r3, [sp]
1000bb64: movw         r3, #0x53b4
1000bb68: movt         r3, #0x100d
1000bb6c: movw         r1, #0xffff
1000bb70: movs         r0, #2
1000bb72: bl           #0x10005d0c
1000bb76: movs         r4, #0
1000bb78: b            #0x1000bba2
1000bb7a: movw         r3, #0x557
1000bb7e: ldr          r4, [pc, #0x90] ; 0x80004005
1000bb80: str          r3, [sp]
1000bb82: movw         r3, #0x53b4
1000bb86: movt         r3, #0x100d
1000bb8a: movw         r2, #0x4278
1000bb8e: movt         r2, #0x100d
1000bb92: movw         r1, #0xffff
1000bb96: movs         r0, #2
1000bb98: str          r4, [sp, #8]
1000bb9a: str.w        sl, [sp, #4]
1000bb9e: bl           #0x10005d0c
1000bba2: ldr          r2, [r7, #0x30]
1000bba4: cbz          r2, #0x1000bbb6
1000bba6: ldrb.w       r3, [r7, #0x34]
1000bbaa: cbz          r3, #0x1000bbb6
1000bbac: ldr          r3, [r2]
1000bbae: mov          r0, r2
1000bbb0: ldr          r2, [r3, #0x10]
1000bbb2: blx          r2
1000bbb4: ldr          r2, [r7, #0x30]
1000bbb6: cbz          r2, #0x1000bbc4
1000bbb8: movs         r3, #0
1000bbba: str          r3, [r7, #0x30]
1000bbbc: mov          r0, r2
1000bbbe: ldr          r2, [r2]
1000bbc0: ldr          r2, [r2, #8]
1000bbc2: blx          r2
1000bbc4: movw         sb, #0x9598
1000bbc8: movt         sb, #0x100f
1000bbcc: movw         r3, #0x9400
1000bbd0: movt         r3, #0x100f
1000bbd4: ldr          r2, [r3]
1000bbd6: tst.w        r2, #8
1000bbda: beq          #0x1000bbee
1000bbdc: movw         r2, #0x31a8
1000bbe0: movt         r2, #0x100d
1000bbe4: ldrd         r0, r1, [sb]
1000bbe8: mov          r3, sl
1000bbea: bl           #0x10005c90
1000bbee: mov          r0, r4
1000bbf0: add          sp, #0x64
1000bbf2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
