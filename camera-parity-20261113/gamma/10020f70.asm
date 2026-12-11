10020f70: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
10020f74: add.w        fp, sp, #0x1c
10020f78: bl           #0x10001d04
10020f7c: sub          sp, #0xa8
10020f7e: mov          r7, sp
10020f80: sub          sp, #0x18
10020f82: mvn          r3, #1
10020f86: strd         r3, r3, [r7, #0x50]
10020f8a: movw         r3, #0x9400
10020f8e: movt         r3, #0x100f
10020f92: movw         r6, #0xb540
10020f96: movt         r6, #0x100d
10020f9a: movw         sb, #0x9598
10020f9e: movt         sb, #0x100f
10020fa2: ldr          r3, [r3]
10020fa4: mov          sl, r1
10020fa6: mov          r5, r0
10020fa8: tst.w        r3, #8
10020fac: str          r6, [r7, #0x34]
10020fae: beq          #0x10020fc2
10020fb0: movw         r2, #0x2df0
10020fb4: movt         r2, #0x100d
10020fb8: ldrd         r0, r1, [sb]
10020fbc: mov          r3, r6
10020fbe: bl           #0x10005c90
10020fc2: mov.w        r8, #0
10020fc6: cmp.w        sl, #0
10020fca: bne          #0x10020fd0
10020fcc: mov.w        r8, #0xb4
10020fd0: movs         r3, #0
10020fd2: strd         r3, r3, [r7, #0x58]
10020fd6: strd         r3, r3, [r7, #0x60]
10020fda: strd         r3, r3, [r7, #0x68]
10020fde: strd         r3, r3, [r7, #0x70]
10020fe2: strd         r3, r3, [r7, #0x78]
10020fe6: strd         r3, r3, [r7, #0x80]
10020fea: strd         r3, r3, [r7, #0x88]
10020fee: strd         r3, r3, [r7, #0x90]
10020ff2: strd         r3, r3, [r7, #0x98]
10020ff6: strd         r3, r3, [r7, #0xa0]
10020ffa: strd         r3, r3, [r7]
10020ffe: mov          r3, r7
10021000: adds         r2, r7, #4
10021002: adds.w       r1, r7, #0x58
10021006: mov          r0, r5
10021008: str          r3, [sp]
1002100a: bl           #0x100216d8
1002100e: mov          r4, r0
10021010: cmp          r4, #0
10021012: movw         r1, #0xffff
10021016: bge          #0x1002103a
10021018: movw         r3, #0xbbe
1002101c: movw         r2, #0x4278
10021020: movt         r2, #0x100d
10021024: str          r3, [sp]
10021026: movw         r3, #0x8694
1002102a: movt         r3, #0x100d
1002102e: str          r0, [sp, #8]
10021030: movs         r0, #2
10021032: str          r6, [sp, #4]
10021034: bl           #0x10005d0c
10021038: b            #0x100212a0
1002103a: ldr          r3, [r7]
1002103c: movw         r2, #0xb564
10021040: movt         r2, #0x100d
10021044: movs         r0, #4
10021046: add          r3, r8
10021048: add.w        r4, r3, #0x2c
1002104c: movw         r3, #0xbc3
10021050: str          r3, [sp]
10021052: movw         r3, #0x8694
10021056: movt         r3, #0x100d
1002105a: str          r4, [r7]
1002105c: str          r4, [sp, #4]
1002105e: bl           #0x10005d0c
10021062: movs         r3, #0
10021064: strd         r3, r3, [r7, #0x10]
10021068: str          r3, [r7, #0x18]
1002106a: adds.w       r2, r7, #0x10
1002106e: add.w        r0, r5, #0x2f8
10021072: mov          r1, r4
10021074: bl           #0x1007ba2c
10021078: mov          r4, r0
1002107a: ldr.w        r8, [r7, #0x10]
1002107e: cmp          r4, #0
10021080: bge          #0x100210a8
10021082: movw         r3, #0xbc5
10021086: movw         r2, #0x4278
1002108a: movt         r2, #0x100d
1002108e: str          r3, [sp]
10021090: movw         r3, #0x8694
10021094: movt         r3, #0x100d
10021098: str          r0, [sp, #8]
1002109a: movw         r1, #0xffff
1002109e: movs         r0, #2
100210a0: str          r6, [sp, #4]
100210a2: bl           #0x10005d0c
100210a6: b            #0x1002128e
100210a8: movs         r3, #1
100210aa: str.w        r3, [r8]
100210ae: movs         r3, #0x2c
100210b0: str.w        r3, [r8, #0x28]
100210b4: movw         r3, #0xf320
100210b8: movt         r3, #0x1007
100210bc: movw         r2, #0xb588
100210c0: movt         r2, #0x100d
100210c4: movs         r1, #0x20
100210c6: ldr          r3, [r3]
100210c8: add.w        r0, r8, #4
100210cc: blx          r3
100210ce: ldr.w        r3, [r8, #0x28]
100210d2: ldr          r4, [r7]
100210d4: cmp.w        sl, #0
100210d8: add          r3, r8
100210da: str          r3, [r7, #0x2c]
100210dc: str          r3, [r7, #8]
100210de: str.w        r4, [r8, #0x24]
100210e2: bne          #0x100211a0
100210e4: ldrb.w       r3, [r5, #0x235]
100210e8: cbz          r3, #0x100210f0
100210ea: ldr.w        r3, [r5, #0xe4]
100210ee: cbnz         r3, #0x100210fa
100210f0: ldr.w        r3, [r5, #0xe4]
100210f4: adds         r3, r3, #1
100210f6: str.w        r3, [r5, #0xe4]
100210fa: ldr.w        r3, [r5, #0xe4]
100210fe: movw         r2, #0xb5a0
10021102: movt         r2, #0x100d
10021106: movw         r1, #0xffff
1002110a: str          r3, [sp, #4]
1002110c: movw         r3, #0xbd6
10021110: str          r3, [sp]
10021112: movw         r3, #0x8694
10021116: movt         r3, #0x100d
1002111a: movs         r0, #4
1002111c: bl           #0x10005d0c
10021120: ldr          r4, [r7, #0x2c]
10021122: movs         r3, #1
10021124: movw         r2, #0xb5e0
10021128: movt         r2, #0x100d
1002112c: str          r3, [r4]
1002112e: movs         r3, #0x2c
10021130: str          r3, [r4, #0x28]
10021132: movw         r3, #0xf320
10021136: movt         r3, #0x1007
1002113a: movs         r1, #0x20
1002113c: adds         r0, r4, #4
1002113e: ldr          r3, [r3]
10021140: blx          r3
10021142: movs         r3, #0xb4
10021144: str          r3, [r4, #0x24]
10021146: ldr          r3, [r4, #0x28]
10021148: add.w        sl, r4, r3
1002114c: ldr.w        r3, [r5, #0xd0]
10021150: add.w        r4, r3, #0x84
10021154: ldr.w        r3, [r5, #0xcc]
10021158: mov          r0, r3
1002115a: ldr          r3, [r3]
1002115c: ldr.w        r3, [r3, #0x80]
10021160: blx          r3
10021162: movw         r3, #0xf1d0
10021166: movt         r3, #0x1007
1002116a: ldr          r3, [r3]
1002116c: blx          r3
1002116e: ldr.w        r3, [r5, #0xe4]
10021172: mov          r2, r0
10021174: mov          r1, sl
10021176: str          r4, [sp]
10021178: bl           #0x10021930
1002117c: cmp          r0, #0
1002117e: bge          #0x10021196
10021180: movw         r1, #0x8694
10021184: movt         r1, #0x100d
10021188: mov          r3, r6
1002118a: movw         r2, #0xbd9
1002118e: movs         r0, #0
10021190: bl           #0x10005e40
10021194: b            #0x1002128c
10021196: add.w        sl, sl, #0x88
1002119a: ldr          r4, [r7]
1002119c: str.w        sl, [r7, #8]
100211a0: ldr          r3, [r7, #4]
100211a2: adds.w       r2, r7, #0x58
100211a6: adds.w       r1, r7, #8
100211aa: mov          r0, r5
100211ac: bl           #0x10021880
100211b0: cmp          r0, #0
100211b2: bge          #0x100211ca
100211b4: movw         r1, #0x8694
100211b8: movt         r1, #0x100d
100211bc: mov          r3, r6
100211be: movw         r2, #0xbe6
100211c2: movs         r0, #0
100211c4: bl           #0x10005e40
100211c8: b            #0x1002128c
100211ca: movs         r3, #0
100211cc: str          r3, [r7, #0x30]
100211ce: ldr          r3, [r5]
100211d0: mov          r0, r5
100211d2: ldr          r3, [r3, #0x18]
100211d4: blx          r3
100211d6: ldr          r3, [r0, #0xc]
100211d8: str          r3, [r7, #0x20]
100211da: cbz          r3, #0x100211e4
100211dc: mov          r0, r3
100211de: ldr          r3, [r3]
100211e0: ldr          r3, [r3, #4]
100211e2: blx          r3
100211e4: movs         r3, #0
100211e6: strd         r3, r3, [r7, #0x24]
100211ea: bl           #0x100789c8
100211ee: str          r0, [r7, #0x24]
100211f0: ldr          r3, [r7, #0x14]
100211f2: movw         r2, #0xb5f8
100211f6: movt         r2, #0x100d
100211fa: movw         r1, #0xffff
100211fe: strd         r8, r3, [sp, #8]
10021202: ldr          r3, [r7, #0x18]
10021204: movs         r0, #4
10021206: str          r4, [sp, #0x14]
10021208: str          r3, [sp, #0x10]
1002120a: movs         r3, #3
1002120c: str          r3, [sp, #4]
1002120e: movw         r3, #0xbec
10021212: str          r3, [sp]
10021214: movw         r3, #0x8694
10021218: movt         r3, #0x100d
1002121c: bl           #0x10005d0c
10021220: ldr          r3, [r7, #0x20]
10021222: cbz          r3, #0x10021270
10021224: adds.w       r3, r7, #0x38
10021228: movs         r2, #0x18
1002122a: movs         r1, #0
1002122c: strb         r1, [r3], #1
10021230: subs         r2, r2, #1
10021232: bne          #0x1002122c
10021234: ldr          r3, [r7, #0x4c]
10021236: movw         r5, #0x467c
1002123a: movt         r5, #0x100e
1002123e: adds.w       r4, r7, #0x38
10021242: orr          r3, r3, #2
10021246: str          r3, [r7, #0x4c]
10021248: ldm          r5!, {r0, r1, r2, r3}
1002124a: stm          r4!, {r0, r1, r2, r3}
1002124c: ldr          r4, [r7, #0x20]
1002124e: movs         r3, #3
10021250: str          r3, [r7, #0x48]
10021252: adds.w       r3, r7, #0x30
10021256: mov          r0, r4
10021258: ldr          r4, [r4]
1002125a: str          r3, [sp, #4]
1002125c: ldr          r3, [r7]
1002125e: ldr          r4, [r4, #0xc]
10021260: movs         r2, #0x18
10021262: str          r3, [sp]
10021264: mov          r3, r8
10021266: adds.w       r1, r7, #0x38
1002126a: blx          r4
1002126c: cmp          r0, #0
1002126e: bge          #0x10021284
10021270: movw         r1, #0x8694
10021274: movt         r1, #0x100d
10021278: mov          r3, r6
1002127a: movw         r2, #0xbed
1002127e: movs         r0, #0
10021280: bl           #0x10005e40
10021284: adds.w       r0, r7, #0x20
10021288: bl           #0x100786ac
1002128c: movs         r4, #0
1002128e: ldr          r3, [r7, #0x18]
10021290: cbz          r3, #0x100212a0
10021292: cmp.w        r8, #0
10021296: beq          #0x100212a0
10021298: mov          r1, r8
1002129a: mov          r0, r3
1002129c: bl           #0x1007bb5c
100212a0: movw         r3, #0x9400
100212a4: movt         r3, #0x100f
100212a8: ldr          r2, [r3]
100212aa: tst.w        r2, #8
100212ae: beq          #0x100212c2
100212b0: movw         r2, #0x31a8
100212b4: movt         r2, #0x100d
100212b8: ldrd         r0, r1, [sb]
100212bc: mov          r3, r6
100212be: bl           #0x10005c90
100212c2: mov          r0, r4
100212c4: add          sp, #0xc0
100212c6: bl           #0x10001d1c
100212ca: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
