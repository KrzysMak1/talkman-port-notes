100ce1a0: push.w       {r4, r5, r6, r7, fp, lr}
100ce1a4: add.w        fp, sp, #0x10
100ce1a8: bl           #0x10036108
100ce1ac: sub          sp, #0x4c
100ce1ae: mov          r5, r0
100ce1b0: ldr          r3, [r5, #0x68]
100ce1b2: mov          r6, r1
100ce1b4: cmp          r3, #0
100ce1b6: beq          #0x100ce242
100ce1b8: movs         r3, #0
100ce1ba: strb.w       r3, [sp, #0x38]
100ce1be: str.w        r3, [sp, #0x39]
100ce1c2: str.w        r3, [sp, #0x3d]
100ce1c6: str.w        r3, [sp, #0x41]
100ce1ca: str.w        r3, [sp, #0x45]
100ce1ce: strh.w       r3, [sp, #0x49]
100ce1d2: strb.w       r3, [sp, #0x4b]
100ce1d6: movw         r3, #0x60d4
100ce1da: movt         r3, #0x1024
100ce1de: movw         r2, #0x7650
100ce1e2: movt         r2, #0x102d
100ce1e6: movs         r1, #0x14
100ce1e8: ldr          r3, [r3]
100ce1ea: add          r0, sp, #0x38
100ce1ec: blx          r3
100ce1ee: ldr          r3, [r5, #4]
100ce1f0: ldr          r6, [pc, #0x334] ; 0xfffffefe
100ce1f2: cbz          r3, #0x100ce236
100ce1f4: mov          r0, r3
100ce1f6: ldr          r3, [r3]
100ce1f8: ldr          r3, [r3, #4]
100ce1fa: blx          r3
100ce1fc: cbz          r0, #0x100ce236
100ce1fe: ldr          r3, [r5, #4]
100ce200: mov          r0, r3
100ce202: ldr          r3, [r3]
100ce204: ldr          r3, [r3, #4]
100ce206: blx          r3
100ce208: ldr          r4, [r0, #4]
100ce20a: cbz          r4, #0x100ce236
100ce20c: add          r3, sp, #0x38
100ce20e: mov          r0, r4
100ce210: ldr          r4, [r4]
100ce212: str          r3, [sp, #8]
100ce214: movw         r3, #0x943c
100ce218: movt         r3, #0x102d
100ce21c: movw         r2, #0x9460
100ce220: movt         r2, #0x102d
100ce224: movw         r1, #0x76e8
100ce228: movt         r1, #0x102d
100ce22c: ldr          r4, [r4, #0xc]
100ce22e: str          r3, [sp]
100ce230: movs         r3, #0x5f
100ce232: str          r6, [sp, #4]
100ce234: blx          r4
100ce236: mov          r0, r6
100ce238: add          sp, #0x4c
100ce23a: bl           #0x10036120
100ce23e: pop.w        {r4, r5, r6, r7, fp, pc}
100ce242: bl           #0x100bfce4
100ce246: str          r0, [r5, #0x68]
100ce248: cmp          r0, #0
100ce24a: bne          #0x100ce2de
100ce24c: movs         r3, #0
100ce24e: strb.w       r3, [sp, #0x38]
100ce252: str.w        r3, [sp, #0x39]
100ce256: str.w        r3, [sp, #0x3d]
100ce25a: str.w        r3, [sp, #0x41]
100ce25e: str.w        r3, [sp, #0x45]
100ce262: strh.w       r3, [sp, #0x49]
100ce266: strb.w       r3, [sp, #0x4b]
100ce26a: movw         r3, #0x60d4
100ce26e: movt         r3, #0x1024
100ce272: movw         r2, #0x765c
100ce276: movt         r2, #0x102d
100ce27a: movs         r1, #0x14
100ce27c: ldr          r3, [r3]
100ce27e: add          r0, sp, #0x38
100ce280: blx          r3
100ce282: ldr          r3, [r5, #4]
100ce284: mvn          r6, #0x102
100ce288: cmp          r3, #0
100ce28a: beq          #0x100ce236
100ce28c: mov          r0, r3
100ce28e: ldr          r3, [r3]
100ce290: ldr          r3, [r3, #4]
100ce292: blx          r3
100ce294: cmp          r0, #0
100ce296: beq          #0x100ce236
100ce298: ldr          r3, [r5, #4]
100ce29a: mov          r0, r3
100ce29c: ldr          r3, [r3]
100ce29e: ldr          r3, [r3, #4]
100ce2a0: blx          r3
100ce2a2: ldr          r4, [r0, #4]
100ce2a4: cmp          r4, #0
100ce2a6: beq          #0x100ce236
100ce2a8: add          r3, sp, #0x38
100ce2aa: mov          r0, r4
100ce2ac: ldr          r4, [r4]
100ce2ae: str          r3, [sp, #8]
100ce2b0: movw         r3, #0x943c
100ce2b4: movt         r3, #0x102d
100ce2b8: movw         r2, #0x9460
100ce2bc: movt         r2, #0x102d
100ce2c0: movw         r1, #0x76e8
100ce2c4: movt         r1, #0x102d
100ce2c8: ldr          r4, [r4, #0xc]
100ce2ca: str          r3, [sp]
100ce2cc: movs         r3, #0x64
100ce2ce: str          r6, [sp, #4]
100ce2d0: blx          r4
100ce2d2: mov          r0, r6
100ce2d4: add          sp, #0x4c
100ce2d6: bl           #0x10036120
100ce2da: pop.w        {r4, r5, r6, r7, fp, pc}
100ce2de: movs         r3, #0
100ce2e0: str          r3, [sp, #0x20]
100ce2e2: ldr          r3, [r6]
100ce2e4: movw         r1, #0x87ec
100ce2e8: movt         r1, #0x102d
100ce2ec: add          r2, sp, #0x20
100ce2ee: ldr.w        r3, [r3, #0xe0]
100ce2f2: mov          r0, r6
100ce2f4: blx          r3
100ce2f6: cmp          r0, #1
100ce2f8: bne          #0x100ce31a
100ce2fa: ldr          r2, [sp, #0x20]
100ce2fc: movs         r3, #0
100ce2fe: strb         r3, [r5, #8]
100ce300: cbz          r2, #0x100ce31a
100ce302: ldrsb.w      r3, [r2]
100ce306: cbz          r3, #0x100ce31a
100ce308: movw         r3, #0x60d8
100ce30c: movt         r3, #0x1024
100ce310: movs         r1, #0x1e
100ce312: add.w        r0, r5, #8
100ce316: ldr          r3, [r3]
100ce318: blx          r3
100ce31a: ldr          r4, [r6]
100ce31c: movs         r3, #0
100ce31e: strd         r3, r3, [sp, #0x14]
100ce322: str          r3, [sp, #0x10]
100ce324: ldr.w        r4, [r4, #0xec]
100ce328: movw         r1, #0x9480
100ce32c: movt         r1, #0x102d
100ce330: add          r3, sp, #0x10
100ce332: str          r3, [sp]
100ce334: ldr          r7, [r5, #0x68]
100ce336: add          r3, sp, #0x18
100ce338: add          r2, sp, #0x14
100ce33a: mov          r0, r6
100ce33c: blx          r4
100ce33e: cmp          r0, #1
100ce340: bne          #0x100ce360
100ce342: ldrd         r3, r2, [sp, #0x10]
100ce346: ldr          r4, [r7]
100ce348: movw         r1, #0x9480
100ce34c: movt         r1, #0x102d
100ce350: str          r3, [sp]
100ce352: ldr          r3, [sp, #0x18]
100ce354: ldr          r4, [r4, #0x74]
100ce356: mov          r0, r7
100ce358: blx          r4
100ce35a: cmp          r0, #0
100ce35c: bne.w        #0x100ce238
100ce360: ldr          r4, [r6]
100ce362: movs         r3, #0
100ce364: strd         r3, r3, [sp, #0x10]
100ce368: str          r3, [sp, #0x18]
100ce36a: ldr.w        r4, [r4, #0xec]
100ce36e: movw         r1, #0x93e8
100ce372: movt         r1, #0x102d
100ce376: add          r3, sp, #0x14
100ce378: str          r3, [sp]
100ce37a: add          r3, sp, #0x18
100ce37c: add          r2, sp, #0x10
100ce37e: mov          r0, r6
100ce380: blx          r4
100ce382: cmp          r0, #1
100ce384: bne          #0x100ce3a4
100ce386: ldrd         r2, r3, [sp, #0x10]
100ce38a: ldr          r4, [r7]
100ce38c: movw         r1, #0x93e8
100ce390: movt         r1, #0x102d
100ce394: str          r3, [sp]
100ce396: ldr          r3, [sp, #0x18]
100ce398: ldr          r4, [r4, #0x74]
100ce39a: mov          r0, r7
100ce39c: blx          r4
100ce39e: cmp          r0, #0
100ce3a0: bne.w        #0x100ce238
100ce3a4: ldr          r4, [r6]
100ce3a6: movs         r3, #0
100ce3a8: strd         r3, r3, [sp, #0x10]
100ce3ac: str          r3, [sp, #0x18]
100ce3ae: ldr.w        r4, [r4, #0xec]
100ce3b2: movw         r1, #0x9488
100ce3b6: movt         r1, #0x102d
100ce3ba: add          r3, sp, #0x14
100ce3bc: str          r3, [sp]
100ce3be: add          r3, sp, #0x18
100ce3c0: add          r2, sp, #0x10
100ce3c2: mov          r0, r6
100ce3c4: blx          r4
100ce3c6: cmp          r0, #1
100ce3c8: bne          #0x100ce3e8
100ce3ca: ldrd         r2, r3, [sp, #0x10]
100ce3ce: ldr          r4, [r7]
100ce3d0: movw         r1, #0x9488
100ce3d4: movt         r1, #0x102d
100ce3d8: str          r3, [sp]
100ce3da: ldr          r3, [sp, #0x18]
100ce3dc: ldr          r4, [r4, #0x74]
100ce3de: mov          r0, r7
100ce3e0: blx          r4
100ce3e2: cmp          r0, #0
100ce3e4: bne.w        #0x100ce238
100ce3e8: ldr          r4, [r6]
100ce3ea: movs         r3, #0
100ce3ec: strd         r3, r3, [sp, #0x10]
100ce3f0: str          r3, [sp, #0x18]
100ce3f2: ldr.w        r4, [r4, #0xec]
100ce3f6: movw         r1, #0x948c
100ce3fa: movt         r1, #0x102d
100ce3fe: add          r3, sp, #0x14
100ce400: str          r3, [sp]
100ce402: add          r3, sp, #0x18
100ce404: add          r2, sp, #0x10
100ce406: mov          r0, r6
100ce408: blx          r4
100ce40a: cmp          r0, #1
100ce40c: bne          #0x100ce42c
100ce40e: ldrd         r2, r3, [sp, #0x10]
100ce412: ldr          r4, [r7]
100ce414: movw         r1, #0x948c
100ce418: movt         r1, #0x102d
100ce41c: str          r3, [sp]
100ce41e: ldr          r3, [sp, #0x18]
100ce420: ldr          r4, [r4, #0x74]
100ce422: mov          r0, r7
100ce424: blx          r4
100ce426: cmp          r0, #0
100ce428: bne.w        #0x100ce238
100ce42c: ldr          r4, [r5, #0x68]
100ce42e: movs         r3, #0
100ce430: strd         r3, r3, [sp, #0x24]
100ce434: mov          r0, r4
100ce436: str          r3, [sp, #0x1c]
100ce438: strd         r3, r3, [sp, #0x30]
100ce43c: str          r3, [sp, #0x2c]
100ce43e: ldr          r4, [r4]
100ce440: movw         r1, #0x93e8
100ce444: movt         r1, #0x102d
100ce448: add          r3, sp, #0x2c
100ce44a: ldr.w        r4, [r4, #0xec]
100ce44e: str          r3, [sp]
100ce450: add          r3, sp, #0x34
100ce452: add          r2, sp, #0x24
100ce454: blx          r4
100ce456: ldr          r4, [r5, #0x68]
100ce458: movw         r1, #0x9480
100ce45c: movt         r1, #0x102d
100ce460: add          r3, sp, #0x30
100ce462: mov          r0, r4
100ce464: ldr          r4, [r4]
100ce466: str          r3, [sp]
100ce468: add          r3, sp, #0x1c
100ce46a: ldr.w        r4, [r4, #0xec]
100ce46e: add          r2, sp, #0x28
100ce470: blx          r4
100ce472: cmp          r0, #0
100ce474: bne          #0x100ce50c
100ce476: movs         r3, #0
100ce478: strb.w       r3, [sp, #0x38]
100ce47c: str.w        r3, [sp, #0x39]
100ce480: str.w        r3, [sp, #0x3d]
100ce484: str.w        r3, [sp, #0x41]
100ce488: str.w        r3, [sp, #0x45]
100ce48c: strh.w       r3, [sp, #0x49]
100ce490: strb.w       r3, [sp, #0x4b]
100ce494: movw         r3, #0x60d4
100ce498: movt         r3, #0x1024
100ce49c: movw         r2, #0x7684
100ce4a0: movt         r2, #0x102d
100ce4a4: movs         r1, #0x14
100ce4a6: ldr          r3, [r3]
100ce4a8: add          r0, sp, #0x38
100ce4aa: blx          r3
100ce4ac: ldr          r3, [r5, #4]
100ce4ae: ldr          r6, [pc, #0x74] ; 0xfffffefa
100ce4b0: cmp          r3, #0
100ce4b2: beq.w        #0x100ce236
100ce4b6: mov          r0, r3
100ce4b8: ldr          r3, [r3]
100ce4ba: ldr          r3, [r3, #4]
100ce4bc: blx          r3
100ce4be: cmp          r0, #0
100ce4c0: beq.w        #0x100ce236
100ce4c4: ldr          r3, [r5, #4]
100ce4c6: mov          r0, r3
100ce4c8: ldr          r3, [r3]
100ce4ca: ldr          r3, [r3, #4]
100ce4cc: blx          r3
100ce4ce: ldr          r4, [r0, #4]
100ce4d0: cmp          r4, #0
100ce4d2: beq.w        #0x100ce236
100ce4d6: add          r3, sp, #0x38
100ce4d8: mov          r0, r4
100ce4da: ldr          r4, [r4]
100ce4dc: str          r3, [sp, #8]
100ce4de: movw         r3, #0x943c
100ce4e2: movt         r3, #0x102d
100ce4e6: movw         r2, #0x9460
100ce4ea: movt         r2, #0x102d
100ce4ee: movw         r1, #0x76e8
100ce4f2: movt         r1, #0x102d
100ce4f6: ldr          r4, [r4, #0xc]
100ce4f8: str          r3, [sp]
100ce4fa: movs         r3, #0x7d
100ce4fc: str          r6, [sp, #4]
100ce4fe: blx          r4
100ce500: mov          r0, r6
100ce502: add          sp, #0x4c
100ce504: bl           #0x10036120
100ce508: pop.w        {r4, r5, r6, r7, fp, pc}
100ce50c: ldrd         r3, r1, [sp, #0x24]
100ce510: ldr          r2, [sp, #0x1c]
100ce512: mov          r0, r5
100ce514: bl           #0x100ce52c
100ce518: add          sp, #0x4c
100ce51a: bl           #0x10036120
100ce51e: pop.w        {r4, r5, r6, r7, fp, pc}
