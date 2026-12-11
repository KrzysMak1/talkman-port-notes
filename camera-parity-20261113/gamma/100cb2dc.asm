100cb2dc: push.w       {r4, r5, r6, r7, r8, fp, lr}
100cb2e0: add.w        fp, sp, #0x14
100cb2e4: bl           #0x10036108
100cb2e8: sub          sp, #0x48
100cb2ea: mov          r5, r1
100cb2ec: mov          r7, r2
100cb2ee: mov          r6, r0
100cb2f0: cbnz         r5, #0x100cb2fe
100cb2f2: ldr          r0, [pc, #0x338] ; 0xfffffefa
100cb2f4: add          sp, #0x48
100cb2f6: bl           #0x10036120
100cb2fa: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100cb2fe: ldr          r0, [r6, #4]
100cb300: cmp          r0, #0
100cb302: bne          #0x100cb38e
100cb304: movs         r3, #0
100cb306: strb.w       r3, [sp, #0x30]
100cb30a: str.w        r3, [sp, #0x31]
100cb30e: str.w        r3, [sp, #0x35]
100cb312: str.w        r3, [sp, #0x39]
100cb316: str.w        r3, [sp, #0x3d]
100cb31a: strh.w       r3, [sp, #0x41]
100cb31e: strb.w       r3, [sp, #0x43]
100cb322: movw         r3, #0x60d4
100cb326: movt         r3, #0x1024
100cb32a: movw         r2, #0x7650
100cb32e: movt         r2, #0x102d
100cb332: movs         r1, #0x14
100cb334: ldr          r3, [r3]
100cb336: add          r0, sp, #0x30
100cb338: blx          r3
100cb33a: ldr          r3, [r6, #8]
100cb33c: ldr          r5, [pc, #0x2e8] ; 0xfffffefe
100cb33e: cbz          r3, #0x100cb382
100cb340: mov          r0, r3
100cb342: ldr          r3, [r3]
100cb344: ldr          r3, [r3, #4]
100cb346: blx          r3
100cb348: cbz          r0, #0x100cb382
100cb34a: ldr          r3, [r6, #8]
100cb34c: mov          r0, r3
100cb34e: ldr          r3, [r3]
100cb350: ldr          r3, [r3, #4]
100cb352: blx          r3
100cb354: ldr          r4, [r0, #4]
100cb356: cbz          r4, #0x100cb382
100cb358: add          r3, sp, #0x30
100cb35a: mov          r0, r4
100cb35c: ldr          r4, [r4]
100cb35e: str          r3, [sp, #8]
100cb360: movw         r3, #0x8ef8
100cb364: movt         r3, #0x102d
100cb368: movw         r2, #0x8f14
100cb36c: movt         r2, #0x102d
100cb370: movw         r1, #0x76e8
100cb374: movt         r1, #0x102d
100cb378: ldr          r4, [r4, #0xc]
100cb37a: str          r3, [sp]
100cb37c: movs         r3, #0x70
100cb37e: str          r5, [sp, #4]
100cb380: blx          r4
100cb382: mov          r0, r5
100cb384: add          sp, #0x48
100cb386: bl           #0x10036120
100cb38a: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100cb38e: movs         r4, #0
100cb390: add          r1, sp, #0x30
100cb392: bl           #0x1006fff8
100cb396: ldr          r3, [sp, #0x34]
100cb398: cbz          r3, #0x100cb3bc
100cb39a: ldr          r2, [r3, #0xc]
100cb39c: cbz          r2, #0x100cb3b4
100cb39e: ldrb         r3, [r2, #8]
100cb3a0: cmp          r3, #1
100cb3a2: beq          #0x100cb3b4
100cb3a4: ldr          r1, [r2, #4]
100cb3a6: cmp          r1, r5
100cb3a8: blo          #0x100cb3b4
100cb3aa: cbz          r4, #0x100cb3b2
100cb3ac: ldr          r3, [r4, #4]
100cb3ae: cmp          r3, r1
100cb3b0: bls          #0x100cb3b4
100cb3b2: mov          r4, r2
100cb3b4: add          r0, sp, #0x30
100cb3b6: bl           #0x10070748
100cb3ba: b            #0x100cb396
100cb3bc: movw         r3, #0xa780
100cb3c0: movt         r3, #0x102e
100cb3c4: str          r3, [sp, #0x30]
100cb3c6: cbz          r4, #0x100cb3dc
100cb3c8: ldr          r3, [r4]
100cb3ca: str          r3, [r7]
100cb3cc: movs         r3, #1
100cb3ce: strb         r3, [r4, #8]
100cb3d0: movs         r0, #0
100cb3d2: add          sp, #0x48
100cb3d4: bl           #0x10036120
100cb3d8: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100cb3dc: movw         r3, #0x60e0
100cb3e0: movt         r3, #0x1024
100cb3e4: movs         r0, #0xc
100cb3e6: ldr          r3, [r3]
100cb3e8: blx          r3
100cb3ea: mov          r4, r0
100cb3ec: cmp          r4, #0
100cb3ee: beq.w        #0x100cb59a
100cb3f2: mov.w        r8, #0
100cb3f6: strd         r8, r8, [r0]
100cb3fa: strb.w       r8, [r0, #8]
100cb3fe: strb.w       r8, [r0, #9]
100cb402: movs         r0, #0
100cb404: str          r4, [sp, #0x10]
100cb406: cbz          r5, #0x100cb418
100cb408: movw         r3, #0x60e8
100cb40c: movt         r3, #0x1024
100cb410: movs         r1, #0x20
100cb412: mov          r0, r5
100cb414: ldr          r3, [r3]
100cb416: blx          r3
100cb418: str          r0, [r4]
100cb41a: ldr          r0, [sp, #0x10]
100cb41c: ldr          r3, [r0]
100cb41e: cmp          r3, #0
100cb420: bne          #0x100cb4c4
100cb422: movw         r3, #0x6010
100cb426: movt         r3, #0x1024
100cb42a: ldr          r3, [r3]
100cb42c: blx          r3
100cb42e: movs         r3, #0
100cb430: str          r3, [sp, #0x10]
100cb432: strb.w       r3, [sp, #0x18]
100cb436: str.w        r3, [sp, #0x19]
100cb43a: str.w        r3, [sp, #0x1d]
100cb43e: str.w        r3, [sp, #0x21]
100cb442: str.w        r3, [sp, #0x25]
100cb446: strh.w       r3, [sp, #0x29]
100cb44a: strb.w       r3, [sp, #0x2b]
100cb44e: movw         r3, #0x60d4
100cb452: movt         r3, #0x1024
100cb456: movw         r2, #0x765c
100cb45a: movt         r2, #0x102d
100cb45e: movs         r1, #0x14
100cb460: ldr          r3, [r3]
100cb462: add          r0, sp, #0x18
100cb464: blx          r3
100cb466: ldr          r3, [r6, #8]
100cb468: mvn          r5, #0x102
100cb46c: cmp          r3, #0
100cb46e: beq          #0x100cb382
100cb470: mov          r0, r3
100cb472: ldr          r3, [r3]
100cb474: ldr          r3, [r3, #4]
100cb476: blx          r3
100cb478: cmp          r0, #0
100cb47a: beq          #0x100cb382
100cb47c: ldr          r3, [r6, #8]
100cb47e: mov          r0, r3
100cb480: ldr          r3, [r3]
100cb482: ldr          r3, [r3, #4]
100cb484: blx          r3
100cb486: ldr          r4, [r0, #4]
100cb488: cmp          r4, #0
100cb48a: beq.w        #0x100cb382
100cb48e: add          r3, sp, #0x18
100cb490: mov          r0, r4
100cb492: ldr          r4, [r4]
100cb494: str          r3, [sp, #8]
100cb496: movw         r3, #0x8ef8
100cb49a: movt         r3, #0x102d
100cb49e: movw         r2, #0x8f14
100cb4a2: movt         r2, #0x102d
100cb4a6: movw         r1, #0x76e8
100cb4aa: movt         r1, #0x102d
100cb4ae: ldr          r4, [r4, #0xc]
100cb4b0: str          r3, [sp]
100cb4b2: movs         r3, #0xa3
100cb4b4: str          r5, [sp, #4]
100cb4b6: blx          r4
100cb4b8: mov          r0, r5
100cb4ba: add          sp, #0x48
100cb4bc: bl           #0x10036120
100cb4c0: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100cb4c4: str          r5, [r0, #4]
100cb4c6: ldr          r3, [sp, #0x10]
100cb4c8: movs         r2, #1
100cb4ca: strb         r2, [r3, #8]
100cb4cc: ldr          r0, [r6, #4]
100cb4ce: ldr          r1, [sp, #0x10]
100cb4d0: add          r2, sp, #0x10
100cb4d2: bl           #0x10070210
100cb4d6: mov          r5, r0
100cb4d8: ldr          r3, [sp, #0x10]
100cb4da: cmp          r5, #0
100cb4dc: beq          #0x100cb58a
100cb4de: ldr          r0, [r3]
100cb4e0: cbz          r0, #0x100cb4f0
100cb4e2: movw         r3, #0x60e4
100cb4e6: movt         r3, #0x1024
100cb4ea: ldr          r3, [r3]
100cb4ec: blx          r3
100cb4ee: ldr          r3, [sp, #0x10]
100cb4f0: str.w        r8, [r3]
100cb4f4: ldr          r0, [sp, #0x10]
100cb4f6: cbz          r0, #0x100cb504
100cb4f8: movw         r3, #0x6010
100cb4fc: movt         r3, #0x1024
100cb500: ldr          r3, [r3]
100cb502: blx          r3
100cb504: movs         r3, #0
100cb506: add          r1, sp, #0x18
100cb508: mov          r0, r5
100cb50a: str          r3, [sp, #0x10]
100cb50c: strb.w       r3, [sp, #0x18]
100cb510: str.w        r3, [sp, #0x19]
100cb514: str.w        r3, [sp, #0x1d]
100cb518: str.w        r3, [sp, #0x21]
100cb51c: str.w        r3, [sp, #0x25]
100cb520: strh.w       r3, [sp, #0x29]
100cb524: strb.w       r3, [sp, #0x2b]
100cb528: bl           #0x100b7898
100cb52c: ldr          r3, [r6, #8]
100cb52e: cmp          r3, #0
100cb530: beq.w        #0x100cb382
100cb534: mov          r0, r3
100cb536: ldr          r3, [r3]
100cb538: ldr          r3, [r3, #4]
100cb53a: blx          r3
100cb53c: cmp          r0, #0
100cb53e: beq.w        #0x100cb382
100cb542: ldr          r3, [r6, #8]
100cb544: mov          r0, r3
100cb546: ldr          r3, [r3]
100cb548: ldr          r3, [r3, #4]
100cb54a: blx          r3
100cb54c: ldr          r4, [r0, #4]
100cb54e: cmp          r4, #0
100cb550: beq.w        #0x100cb382
100cb554: add          r3, sp, #0x18
100cb556: mov          r0, r4
100cb558: ldr          r4, [r4]
100cb55a: str          r3, [sp, #8]
100cb55c: movw         r3, #0x8ef8
100cb560: movt         r3, #0x102d
100cb564: movw         r2, #0x8f14
100cb568: movt         r2, #0x102d
100cb56c: movw         r1, #0x76e8
100cb570: movt         r1, #0x102d
100cb574: ldr          r4, [r4, #0xc]
100cb576: str          r3, [sp]
100cb578: movs         r3, #0xb4
100cb57a: str          r5, [sp, #4]
100cb57c: blx          r4
100cb57e: mov          r0, r5
100cb580: add          sp, #0x48
100cb582: bl           #0x10036120
100cb586: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100cb58a: ldr          r3, [r3]
100cb58c: movs         r0, #0
100cb58e: str          r3, [r7]
100cb590: add          sp, #0x48
100cb592: bl           #0x10036120
100cb596: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100cb59a: movs         r3, #0
100cb59c: str          r3, [sp, #0x10]
100cb59e: strb.w       r3, [sp, #0x18]
100cb5a2: str.w        r3, [sp, #0x19]
100cb5a6: str.w        r3, [sp, #0x1d]
100cb5aa: str.w        r3, [sp, #0x21]
100cb5ae: str.w        r3, [sp, #0x25]
100cb5b2: strh.w       r3, [sp, #0x29]
100cb5b6: strb.w       r3, [sp, #0x2b]
100cb5ba: movw         r3, #0x60d4
100cb5be: movt         r3, #0x1024
100cb5c2: movw         r2, #0x765c
100cb5c6: movt         r2, #0x102d
100cb5ca: movs         r1, #0x14
100cb5cc: ldr          r3, [r3]
100cb5ce: add          r0, sp, #0x18
100cb5d0: blx          r3
100cb5d2: ldr          r3, [r6, #8]
100cb5d4: mvn          r5, #0x102
100cb5d8: cbz          r3, #0x100cb61c
100cb5da: mov          r0, r3
100cb5dc: ldr          r3, [r3]
100cb5de: ldr          r3, [r3, #4]
100cb5e0: blx          r3
100cb5e2: cbz          r0, #0x100cb61c
100cb5e4: ldr          r3, [r6, #8]
100cb5e6: mov          r0, r3
100cb5e8: ldr          r3, [r3]
100cb5ea: ldr          r3, [r3, #4]
100cb5ec: blx          r3
100cb5ee: ldr          r4, [r0, #4]
100cb5f0: cbz          r4, #0x100cb61c
100cb5f2: add          r3, sp, #0x18
100cb5f4: mov          r0, r4
100cb5f6: ldr          r4, [r4]
100cb5f8: str          r3, [sp, #8]
100cb5fa: movw         r3, #0x8ef8
100cb5fe: movt         r3, #0x102d
100cb602: movw         r2, #0x8f14
100cb606: movt         r2, #0x102d
100cb60a: movw         r1, #0x76e8
100cb60e: movt         r1, #0x102d
100cb612: ldr          r4, [r4, #0xc]
100cb614: str          r3, [sp]
100cb616: movs         r3, #0x97
100cb618: str          r5, [sp, #4]
100cb61a: blx          r4
100cb61c: mov          r0, r5
100cb61e: add          sp, #0x48
100cb620: bl           #0x10036120
100cb624: pop.w        {r4, r5, r6, r7, r8, fp, pc}
