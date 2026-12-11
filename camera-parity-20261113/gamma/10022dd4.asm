10022dd4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10022dd8: add.w        fp, sp, #0x1c
10022ddc: sub          sp, #0x24
10022dde: mov          r7, sp
10022de0: sub          sp, #0x10
10022de2: mvn          r3, #1
10022de6: strd         r3, r3, [r7, #0x10]
10022dea: movw         r3, #0x9400
10022dee: movt         r3, #0x100f
10022df2: movw         r6, #0xba90
10022df6: movt         r6, #0x100d
10022dfa: movw         sb, #0x9598
10022dfe: movt         sb, #0x100f
10022e02: ldr          r3, [r3]
10022e04: mov          r8, r0
10022e06: str          r6, [r7, #8]
10022e08: tst.w        r3, #8
10022e0c: beq          #0x10022e20
10022e0e: movw         r2, #0x2df0
10022e12: movt         r2, #0x100d
10022e16: ldrd         r0, r1, [sb]
10022e1a: mov          r3, r6
10022e1c: bl           #0x10005c90
10022e20: ldr.w        r3, [r8, #0xcc]
10022e24: cbz          r3, #0x10022e50
10022e26: movw         r3, #0xdf7
10022e2a: ldr.w        r4, [pc, #0x474] ; 0x8007139f
10022e2e: movw         r2, #0x4278
10022e32: movt         r2, #0x100d
10022e36: str          r3, [sp]
10022e38: movw         r3, #0x8694
10022e3c: movt         r3, #0x100d
10022e40: movw         r1, #0xffff
10022e44: movs         r0, #2
10022e46: str          r4, [sp, #8]
10022e48: str          r6, [sp, #4]
10022e4a: bl           #0x10005d0c
10022e4e: b            #0x10023260
10022e50: ldr.w        r3, [r8, #0x4cc]
10022e54: cbz          r3, #0x10022e84
10022e56: cmp          r3, #1
10022e58: beq          #0x10022e84
10022e5a: movw         r3, #0xdfd
10022e5e: ldr.w        r4, [pc, #0x440] ; 0x8007139f
10022e62: movw         r2, #0x4278
10022e66: movt         r2, #0x100d
10022e6a: str          r3, [sp]
10022e6c: movw         r3, #0x8694
10022e70: movt         r3, #0x100d
10022e74: movw         r1, #0xffff
10022e78: movs         r0, #2
10022e7a: str          r4, [sp, #8]
10022e7c: str          r6, [sp, #4]
10022e7e: bl           #0x10005d0c
10022e82: b            #0x10023260
10022e84: movs         r3, #1
10022e86: str.w        r3, [r8, #0x4cc]
10022e8a: movw         r3, #0xf24c
10022e8e: movt         r3, #0x1007
10022e92: add.w        r0, r8, #0xcc
10022e96: ldr          r3, [r3]
10022e98: blx          r3
10022e9a: mov          r4, r0
10022e9c: cbz          r4, #0x10022ef0
10022e9e: movw         r2, #0x56b0
10022ea2: movt         r2, #0x100d
10022ea6: movw         r3, #0x8694
10022eaa: movt         r3, #0x100d
10022eae: str          r0, [sp, #4]
10022eb0: movw         r5, #0xe03
10022eb4: movw         r1, #0xffff
10022eb8: movs         r0, #2
10022eba: str          r5, [sp]
10022ebc: bl           #0x10005d0c
10022ec0: mov          r0, r4
10022ec2: bl           #0x100072f8
10022ec6: mov          r4, r0
10022ec8: cmp          r4, #0
10022eca: bge.w        #0x10023260
10022ece: movw         r2, #0x4278
10022ed2: movt         r2, #0x100d
10022ed6: movw         r3, #0x8694
10022eda: movt         r3, #0x100d
10022ede: str          r0, [sp, #8]
10022ee0: movw         r1, #0xffff
10022ee4: movs         r0, #2
10022ee6: str          r6, [sp, #4]
10022ee8: str          r5, [sp]
10022eea: bl           #0x10005d0c
10022eee: b            #0x10023260
10022ef0: ldr.w        r3, [r8, #0xcc]
10022ef4: add.w        r1, r8, #0xec
10022ef8: mov          r0, r3
10022efa: ldr          r3, [r3]
10022efc: ldr          r3, [r3, #0x68]
10022efe: blx          r3
10022f00: mov          r4, r0
10022f02: cbz          r4, #0x10022f56
10022f04: movw         r2, #0x56b0
10022f08: movt         r2, #0x100d
10022f0c: movw         r3, #0x8694
10022f10: movt         r3, #0x100d
10022f14: str          r0, [sp, #4]
10022f16: movw         r5, #0xe06
10022f1a: movw         r1, #0xffff
10022f1e: movs         r0, #2
10022f20: str          r5, [sp]
10022f22: bl           #0x10005d0c
10022f26: mov          r0, r4
10022f28: bl           #0x100072f8
10022f2c: mov          r4, r0
10022f2e: cmp          r4, #0
10022f30: bge.w        #0x10023260
10022f34: movw         r2, #0x4278
10022f38: movt         r2, #0x100d
10022f3c: movw         r3, #0x8694
10022f40: movt         r3, #0x100d
10022f44: str          r0, [sp, #8]
10022f46: movw         r1, #0xffff
10022f4a: movs         r0, #2
10022f4c: str          r6, [sp, #4]
10022f4e: str          r5, [sp]
10022f50: bl           #0x10005d0c
10022f54: b            #0x10023260
10022f56: ldr.w        r3, [r8]
10022f5a: mov          r0, r8
10022f5c: ldr          r3, [r3, #0x18]
10022f5e: blx          r3
10022f60: ldr          r1, [r0, #0xc]
10022f62: adds.w       r0, r7, #0x18
10022f66: bl           #0x1007866c
10022f6a: movs         r3, #0
10022f6c: str          r3, [r7]
10022f6e: adds         r3, r7, #4
10022f70: str          r3, [sp]
10022f72: mov          r3, r7
10022f74: adds.w       r0, r7, #0x18
10022f78: movs         r2, #1
10022f7a: bl           #0x100787ac
10022f7e: cmp          r0, #0
10022f80: bge          #0x10022f98
10022f82: movw         r1, #0x8694
10022f86: movt         r1, #0x100d
10022f8a: mov          r3, r6
10022f8c: movw         r2, #0xe0f
10022f90: bl           #0x10005e40
10022f94: mov          r4, r0
10022f96: b            #0x10023248
10022f98: ldr          r2, [r7]
10022f9a: mov.w        sb, #0
10022f9e: str.w        sb, [r7, #4]
10022fa2: ldr          r3, [r2, #0x28]
10022fa4: adds         r5, r3, r2
10022fa6: ldr          r3, [r2, #0x24]
10022fa8: adds         r6, r3, r2
10022faa: cmp          r5, r6
10022fac: bhs          #0x10023002
10022fae: movw         r1, #0xe1e
10022fb2: ldrd         r2, r3, [r5, #0x24]
10022fb6: mov          r0, r5
10022fb8: adds         r4, r0, #4
10022fba: add.w        sl, r5, r3
10022fbe: ldr          r3, [r0, #0x24]
10022fc0: add          r5, r2
10022fc2: movw         r2, #0xbab0
10022fc6: movt         r2, #0x100d
10022fca: str          r3, [sp, #8]
10022fcc: movw         r3, #0x8694
10022fd0: movt         r3, #0x100d
10022fd4: str          r1, [sp]
10022fd6: movw         r1, #0xffff
10022fda: movs         r0, #4
10022fdc: str          r4, [sp, #4]
10022fde: bl           #0x10005d0c
10022fe2: movw         r0, #0xbadc
10022fe6: movt         r0, #0x100d
10022fea: mov          r1, r4
10022fec: bl           #0x1007e15c
10022ff0: cbz          r0, #0x10022ffc
10022ff2: cmp          r5, r6
10022ff4: movw         r1, #0xe1e
10022ff8: blo          #0x10022fb2
10022ffa: b            #0x10023002
10022ffc: mov          sb, sl
10022ffe: str.w        sl, [r7, #4]
10023002: movs         r3, #0
10023004: str.w        r3, [r8, #0x434]
10023008: cmp.w        sb, #0
1002300c: beq.w        #0x10023226
10023010: ldr.w        r2, [sb, #0x58]
10023014: cmp          r2, #0
10023016: beq.w        #0x10023226
1002301a: ldr.w        r3, [sb]
1002301e: movw         r1, #0xffff
10023022: cmp          r3, #1
10023024: beq          #0x10023046
10023026: movw         r3, #0xe31
1002302a: movw         r2, #0xbb20
1002302e: movt         r2, #0x100d
10023032: str          r3, [sp]
10023034: movw         r3, #0x8694
10023038: movt         r3, #0x100d
1002303c: movs         r0, #4
1002303e: bl           #0x10005d0c
10023042: ldr          r4, [pc, #0x258] ; 0x80004005
10023044: b            #0x10023248
10023046: ldrb.w       r3, [sb, #4]
1002304a: cbnz         r3, #0x1002306c
1002304c: movw         r3, #0xe37
10023050: movw         r2, #0xbb58
10023054: movt         r2, #0x100d
10023058: str          r3, [sp]
1002305a: movw         r3, #0x8694
1002305e: movt         r3, #0x100d
10023062: movs         r0, #4
10023064: bl           #0x10005d0c
10023068: ldr          r4, [pc, #0x230] ; 0x80004005
1002306a: b            #0x10023248
1002306c: movw         r3, #0xe3d
10023070: str          r3, [sp]
10023072: movw         r3, #0x8694
10023076: movt         r3, #0x100d
1002307a: str.w        r2, [r8, #0x434]
1002307e: str          r2, [sp, #4]
10023080: movw         r2, #0xbb8c
10023084: movt         r2, #0x100d
10023088: movs         r0, #4
1002308a: bl           #0x10005d0c
1002308e: ldr.w        r3, [sb, #0x58]
10023092: movs         r4, #2
10023094: mov.w        sl, #0
10023098: cmp          r3, #0
1002309a: beq.w        #0x100231dc
1002309e: mov          r5, r8
100230a0: add.w        sb, sb, #8
100230a4: movs         r6, #3
100230a6: cmp.w        sl, #0xa
100230aa: bhs.w        #0x100231dc
100230ae: ldr.w        r3, [r8, #0xcc]
100230b2: ldrd         r1, r2, [sb]
100230b6: mov          r0, r3
100230b8: ldr          r3, [r3]
100230ba: ldr          r3, [r3, #0x54]
100230bc: blx          r3
100230be: cmp          r0, #0
100230c0: bne          #0x1002317c
100230c2: movs         r3, #1
100230c4: strd         r4, r3, [r5, #0x320]
100230c8: str.w        r6, [r5, #0x328]
100230cc: ldr.w        r3, [r5, #0x320]
100230d0: movs         r4, #0
100230d2: cbz          r3, #0x100230fa
100230d4: mov          r6, r5
100230d6: ldr.w        r3, [r8, #0xcc]
100230da: ldr.w        r2, [r6, #0x324]
100230de: ldr.w        r1, [sb]
100230e2: mov          r0, r3
100230e4: ldr          r3, [r3]
100230e6: ldr          r3, [r3, #0x58]
100230e8: blx          r3
100230ea: cbnz         r0, #0x10023114
100230ec: ldr.w        r3, [r5, #0x320]
100230f0: adds         r4, r4, #1
100230f2: adds         r6, r6, #4
100230f4: cmp          r4, r3
100230f6: blo          #0x100230d6
100230f8: movs         r6, #3
100230fa: ldr          r3, [sb], #8
100230fe: add.w        sl, sl, #1
10023102: str.w        r3, [r5, #0x31c]
10023106: ldr          r3, [r7, #4]
10023108: adds         r5, #0x1c
1002310a: ldr          r3, [r3, #0x58]
1002310c: cmp          sl, r3
1002310e: bhs          #0x100231da
10023110: movs         r4, #2
10023112: b            #0x100230a6
10023114: rsb          r3, sl, sl, lsl #3
10023118: add          r3, r4
1002311a: add.w        r3, r8, r3, lsl #2
1002311e: ldr.w        r3, [r3, #0x324]
10023122: movw         r2, #0xbc18
10023126: movt         r2, #0x100d
1002312a: str          r0, [sp, #0xc]
1002312c: str          r3, [sp, #8]
1002312e: ldr.w        r3, [sb]
10023132: movw         r1, #0xffff
10023136: movs         r0, #4
10023138: str          r3, [sp, #4]
1002313a: movw         r3, #0xe56
1002313e: str          r3, [sp]
10023140: movw         r3, #0x8694
10023144: movt         r3, #0x100d
10023148: bl           #0x10005d0c
1002314c: movw         r3, #0xe57
10023150: ldr          r4, [pc, #0x148] ; 0x80004005
10023152: movw         r6, #0xba90
10023156: movt         r6, #0x100d
1002315a: movw         r2, #0x4278
1002315e: movt         r2, #0x100d
10023162: str          r3, [sp]
10023164: movw         r3, #0x8694
10023168: movt         r3, #0x100d
1002316c: movw         r1, #0xffff
10023170: movs         r0, #2
10023172: str          r4, [sp, #8]
10023174: str          r6, [sp, #4]
10023176: bl           #0x10005d0c
1002317a: b            #0x10023250
1002317c: ldr.w        r3, [sb, #4]
10023180: movw         r2, #0xbbc0
10023184: movt         r2, #0x100d
10023188: str          r0, [sp, #0xc]
1002318a: str          r3, [sp, #8]
1002318c: ldr.w        r3, [sb]
10023190: movw         r1, #0xffff
10023194: movs         r0, #4
10023196: str          r3, [sp, #4]
10023198: movw         r3, #0xe46
1002319c: str          r3, [sp]
1002319e: movw         r3, #0x8694
100231a2: movt         r3, #0x100d
100231a6: bl           #0x10005d0c
100231aa: movw         r3, #0xe47
100231ae: ldr          r4, [pc, #0xec] ; 0x80004005
100231b0: movw         r6, #0xba90
100231b4: movt         r6, #0x100d
100231b8: movw         r2, #0x4278
100231bc: movt         r2, #0x100d
100231c0: str          r3, [sp]
100231c2: movw         r3, #0x8694
100231c6: movt         r3, #0x100d
100231ca: movw         r1, #0xffff
100231ce: movs         r0, #2
100231d0: str          r4, [sp, #8]
100231d2: str          r6, [sp, #4]
100231d4: bl           #0x10005d0c
100231d8: b            #0x10023250
100231da: movs         r4, #2
100231dc: movs         r1, #1
100231de: mov          r0, r8
100231e0: bl           #0x10020f70
100231e4: cmp          r0, #0
100231e6: bge          #0x10023206
100231e8: movw         r6, #0xba90
100231ec: movt         r6, #0x100d
100231f0: movw         r1, #0x8694
100231f4: movt         r1, #0x100d
100231f8: movw         r2, #0xe5f
100231fc: mov          r3, r6
100231fe: bl           #0x10005e40
10023202: mov          r4, r0
10023204: b            #0x10023250
10023206: add.w        r0, r8, #0x448
1002320a: str.w        r4, [r8, #0x4cc]
1002320e: bl           #0x10078ec4
10023212: ldr.w        r3, [r8]
10023216: mov          r0, r8
10023218: ldr          r3, [r3, #0x18]
1002321a: blx          r3
1002321c: add.w        r1, r8, #0x448
10023220: bl           #0x10070158
10023224: b            #0x10023246
10023226: movw         r3, #0xe2b
1002322a: movw         r2, #0xbaf4
1002322e: movt         r2, #0x100d
10023232: str          r3, [sp]
10023234: movw         r3, #0x8694
10023238: movt         r3, #0x100d
1002323c: movw         r1, #0xffff
10023240: movs         r0, #4
10023242: bl           #0x10005d0c
10023246: movs         r4, #0
10023248: movw         r6, #0xba90
1002324c: movt         r6, #0x100d
10023250: adds.w       r0, r7, #0x18
10023254: bl           #0x100786ac
10023258: movw         sb, #0x9598
1002325c: movt         sb, #0x100f
10023260: movw         r3, #0x9400
10023264: movt         r3, #0x100f
10023268: ldr          r2, [r3]
1002326a: tst.w        r2, #8
1002326e: beq          #0x10023282
10023270: movw         r2, #0x31a8
10023274: movt         r2, #0x100d
10023278: ldrd         r0, r1, [sb]
1002327c: mov          r3, r6
1002327e: bl           #0x10005c90
10023282: mov          r0, r4
10023284: add          sp, #0x34
10023286: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
