004d5420: push         {r0, r1, r2, r3}
004d5422: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004d5426: add.w        fp, sp, #0x1c
004d542a: vpush        {d8}
004d542e: bl           #0x4018dc
004d5432: sub          sp, #0x28
004d5434: ldr.w        r4, [r0, #0x138]
004d5438: mov          r5, r0
004d543a: ldr.w        r8, [sp, #0x6c]
004d543e: adds         r4, r4, #1
004d5440: str.w        r4, [r0, #0x138]
004d5444: ldr.w        r0, [r0, #0xdc]
004d5448: mov          r6, r3
004d544a: str          r6, [sp, #0x10]
004d544c: mov          r7, r2
004d544e: mov          sb, r1
004d5450: vmov.f32     s17, s0
004d5454: mov.w        sl, #0
004d5458: cbz          r0, #0x4d5492
004d545a: ldr          r4, [r0, #0xc]
004d545c: cbz          r4, #0x4d5492
004d545e: ldrb         r4, [r0]
004d5460: movs         r6, #0
004d5462: cbz          r4, #0x4d5490
004d5464: ldr.w        r3, [r5, #0xdc]
004d5468: ldr          r2, [r3, #0xc]
004d546a: ldr.w        r0, [r2, r6, lsl #2]
004d546e: ldrd         r3, r1, [r0, #0x1c]
004d5472: ldr          r2, [r0, #0x18]
004d5474: str          r1, [sp]
004d5476: ldr          r1, [r0, #0x14]
004d5478: movw         r0, #0xb5c
004d547c: movt         r0, #0x58
004d5480: bl           #0x442b80
004d5484: ldr.w        r3, [r5, #0xdc]
004d5488: adds         r6, r6, #1
004d548a: ldrb         r2, [r3]
004d548c: cmp          r6, r2
004d548e: blt          #0x4d5464
004d5490: ldr          r6, [sp, #0x10]
004d5492: ldr.w        r3, [r5, #0xdc]
004d5496: movs         r1, #0
004d5498: cmp          r3, #0
004d549a: beq.w        #0x4d576e
004d549e: ldrb         r0, [r3]
004d54a0: cmp          r0, #0
004d54a2: beq.w        #0x4d576e
004d54a6: ldr          r3, [r3, #0xc]
004d54a8: cmp          r3, #0
004d54aa: beq.w        #0x4d576e
004d54ae: cmp          r0, #0
004d54b0: beq.w        #0x4d576e
004d54b4: ldr.w        r3, [r5, #0xdc]
004d54b8: ldr          r4, [r3, #0xc]
004d54ba: ldr          r2, [r4], #4
004d54be: ldr          r3, [r2, #0x1c]
004d54c0: cbz          r3, #0x4d54da
004d54c2: ldr          r3, [r2, #0x20]
004d54c4: cbz          r3, #0x4d54da
004d54c6: ldr          r3, [r2, #0x14]
004d54c8: cbz          r3, #0x4d54da
004d54ca: ldr          r3, [r2, #0x18]
004d54cc: cbz          r3, #0x4d54da
004d54ce: ldrh         r3, [r2]
004d54d0: cbz          r3, #0x4d54da
004d54d2: ldrh         r3, [r2, #2]
004d54d4: cmp          r3, #0
004d54d6: it           ne
004d54d8: movne        r1, #1
004d54da: subs         r0, r0, #1
004d54dc: bne          #0x4d54ba
004d54de: cmp          r1, #0
004d54e0: beq.w        #0x4d576e
004d54e4: vldr         s0, [pc, #0x2b0]
004d54e8: movs         r4, #1
004d54ea: mvn          r2, #0
004d54ee: strb.w       r4, [r5, #0x70]
004d54f2: vstr         s0, [r5, #0x74]
004d54f6: vstr         s0, [r5, #0x78]
004d54fa: vstr         s0, [r5, #0x84]
004d54fe: strd         r2, r2, [r5, #0x7c]
004d5502: ldrb.w       r3, [r8]
004d5506: mov          r0, r5
004d5508: cbz          r3, #0x4d551a
004d550a: ldr          r3, [sp, #0x7c]
004d550c: add.w        r6, r5, #0x5c
004d5510: mov          r2, r6
004d5512: mov          r1, r8
004d5514: bl           #0x4d63d4
004d5518: b            #0x4d555a
004d551a: movs         r3, #0
004d551c: strd         r3, r3, [sp, #0x10]
004d5520: ldr          r3, [sp, #0x68]
004d5522: str          r2, [sp, #0x20]
004d5524: str          r2, [sp, #0x18]
004d5526: str          r3, [sp, #0xc]
004d5528: add          r3, sp, #0x18
004d552a: str          r3, [sp, #4]
004d552c: add          r3, sp, #0x10
004d552e: str          r3, [sp]
004d5530: add          r3, sp, #0x20
004d5532: add          r2, sp, #0x14
004d5534: mov          r1, sb
004d5536: str          r6, [sp, #8]
004d5538: bl           #0x4d697c
004d553c: ldrd         r1, r2, [sp, #0x10]
004d5540: cbnz         r2, #0x4d5546
004d5542: cmp          r1, #0
004d5544: beq          #0x4d5602
004d5546: ldr          r3, [sp, #0x18]
004d5548: add.w        r6, r5, #0x5c
004d554c: str          r1, [sp]
004d554e: str          r3, [sp, #4]
004d5550: ldr          r3, [sp, #0x20]
004d5552: mov          r1, sb
004d5554: str          r6, [sp, #8]
004d5556: bl           #0x4d6cac
004d555a: mov          sl, r0
004d555c: cmp          r0, #0
004d555e: beq          #0x4d5602
004d5560: ldr.w        r7, [r5, #0xdc]
004d5564: strb.w       r4, [r5, #0x70]
004d5568: movs         r2, #0
004d556a: ldr          r4, [r7, #0xc]
004d556c: ldr          r1, [r4, #0x14]
004d556e: ldr          r3, [r1, #0x1c]
004d5570: cbz          r3, #0x4d558a
004d5572: ldr          r3, [r1, #0x20]
004d5574: cbz          r3, #0x4d558a
004d5576: ldr          r3, [r1, #0x14]
004d5578: cbz          r3, #0x4d558a
004d557a: ldr          r3, [r1, #0x18]
004d557c: cbz          r3, #0x4d558a
004d557e: ldrh         r3, [r1]
004d5580: cbz          r3, #0x4d558a
004d5582: ldrh         r3, [r1, #2]
004d5584: cbz          r3, #0x4d558a
004d5586: movs         r2, #5
004d5588: b            #0x4d55ea
004d558a: ldr          r1, [r4, #0x10]
004d558c: ldr          r3, [r1, #0x1c]
004d558e: cbz          r3, #0x4d55a8
004d5590: ldr          r3, [r1, #0x20]
004d5592: cbz          r3, #0x4d55a8
004d5594: ldr          r3, [r1, #0x14]
004d5596: cbz          r3, #0x4d55a8
004d5598: ldr          r3, [r1, #0x18]
004d559a: cbz          r3, #0x4d55a8
004d559c: ldrh         r3, [r1]
004d559e: cbz          r3, #0x4d55a8
004d55a0: ldrh         r3, [r1, #2]
004d55a2: cbz          r3, #0x4d55a8
004d55a4: movs         r2, #4
004d55a6: b            #0x4d55ea
004d55a8: ldr          r0, [r4, #0x18]
004d55aa: bl           #0x4d35ec
004d55ae: cbz          r0, #0x4d55b4
004d55b0: movs         r2, #6
004d55b2: b            #0x4d55ea
004d55b4: ldr          r0, [r4, #0xc]
004d55b6: bl           #0x4d35ec
004d55ba: cbz          r0, #0x4d55c0
004d55bc: movs         r2, #3
004d55be: b            #0x4d55ea
004d55c0: ldr          r0, [r4, #8]
004d55c2: bl           #0x4d35ec
004d55c6: cbz          r0, #0x4d55cc
004d55c8: movs         r2, #2
004d55ca: b            #0x4d55ea
004d55cc: ldr          r0, [r4, #4]
004d55ce: bl           #0x4d35ec
004d55d2: cbz          r0, #0x4d55d8
004d55d4: movs         r2, #1
004d55d6: b            #0x4d55ea
004d55d8: ldr          r0, [r4]
004d55da: bl           #0x4d35ec
004d55de: cbz          r0, #0x4d55e4
004d55e0: movs         r2, #0
004d55e2: b            #0x4d55ea
004d55e4: movs         r3, #0
004d55e6: strb.w       r3, [r5, #0x70]
004d55ea: ldrb.w       r3, [r5, #0x70]
004d55ee: cmp          r3, #0
004d55f0: beq.w        #0x4d5774
004d55f4: ldr          r3, [r7, #0xc]
004d55f6: ldr.w        r1, [r3, r2, lsl #2]
004d55fa: mov          r2, r6
004d55fc: bl           #0x4d6df0
004d5600: b            #0x4d5774
004d5602: vcmpe.f32    s17, #0
004d5606: vldr         s16, [pc, #0x18c]
004d560a: vmrs         apsr_nzcv, fpscr
004d560e: blt          #0x4d565a
004d5610: ldr.w        r3, [r5, #0xf4]
004d5614: ldrb         r0, [r3, #0xc]
004d5616: cbz          r0, #0x4d565a
004d5618: ldr          r1, [r3, #0x10]
004d561a: cbz          r1, #0x4d565a
004d561c: ldr          r2, [r3, #0x14]
004d561e: cbz          r2, #0x4d565a
004d5620: vldr         s0, [pc, #0x16c]
004d5624: vldr         s1, [pc, #0x164]
004d5628: vadd.f32     s0, s0, s17
004d562c: vcmpe.f32    s1, s0
004d5630: vmrs         apsr_nzcv, fpscr
004d5634: bls          #0x4d563a
004d5636: vmov.f32     s1, s0
004d563a: vcvt.u32.f32 s0, s1
004d563e: vmov         r3, s0
004d5642: uxth         r4, r3
004d5644: ldrh         r3, [r1]
004d5646: cmp          r4, r3
004d5648: bhi          #0x4d564e
004d564a: ldrh         r0, [r2]
004d564c: b            #0x4d572e
004d564e: mov          r3, r1
004d5650: mov          r1, r0
004d5652: mov          r0, r4
004d5654: bl           #0x4d6f88
004d5658: b            #0x4d572e
004d565a: cmp          r7, #0
004d565c: blt          #0x4d568e
004d565e: ldr.w        r3, [r5, #0xf4]
004d5662: ldrb         r4, [r3]
004d5664: cbz          r4, #0x4d568e
004d5666: ldr          r1, [r3, #4]
004d5668: cbz          r1, #0x4d568e
004d566a: ldr          r2, [r3, #8]
004d566c: cbz          r2, #0x4d568e
004d566e: movw         r3, #0xffff
004d5672: cmp          r7, r3
004d5674: it           lt
004d5676: movlt        r3, r7
004d5678: uxth         r0, r3
004d567a: ldrh         r3, [r1]
004d567c: cmp          r0, r3
004d567e: bhi          #0x4d5684
004d5680: ldrh         r0, [r2]
004d5682: b            #0x4d572e
004d5684: mov          r3, r1
004d5686: mov          r1, r4
004d5688: bl           #0x4d6f88
004d568c: b            #0x4d572e
004d568e: vcmpe.f32    s17, #0
004d5692: vmrs         apsr_nzcv, fpscr
004d5696: blt          #0x4d56f0
004d5698: movs         r3, #0
004d569a: strh.w       r3, [sp, #0x20]
004d569e: movs         r3, #0x64
004d56a0: strh.w       r3, [sp, #0x22]
004d56a4: vldr         s0, [pc, #0xe8]
004d56a8: mov.w        r3, #0x1f4
004d56ac: strh.w       r3, [sp, #0x24]
004d56b0: movs         r3, #0x32
004d56b2: vldr         s1, [pc, #0xd8]
004d56b6: strh.w       r3, [sp, #0x18]
004d56ba: movs         r3, #0x3c
004d56bc: vadd.f32     s0, s0, s17
004d56c0: strh.w       r3, [sp, #0x1a]
004d56c4: movs         r3, #0x46
004d56c6: vcmpe.f32    s1, s0
004d56ca: strh.w       r3, [sp, #0x1c]
004d56ce: vmrs         apsr_nzcv, fpscr
004d56d2: bls          #0x4d56d8
004d56d4: vmov.f32     s1, s0
004d56d8: vcvt.u32.f32 s0, s1
004d56dc: vmov         r3, s0
004d56e0: uxth         r0, r3
004d56e2: cbnz         r0, #0x4d56e8
004d56e4: movs         r0, #0x32
004d56e6: b            #0x4d572e
004d56e8: add          r3, sp, #0x20
004d56ea: add          r2, sp, #0x18
004d56ec: movs         r1, #3
004d56ee: b            #0x4d572a
004d56f0: cmp          r7, #0
004d56f2: blt          #0x4d5744
004d56f4: mov.w        r3, #0x800
004d56f8: strh.w       r3, [sp, #0x22]
004d56fc: movs         r3, #0x46
004d56fe: strh.w       r3, [sp, #0x18]
004d5702: movs         r3, #0x32
004d5704: strh.w       r3, [sp, #0x1a]
004d5708: movw         r3, #0xffff
004d570c: cmp          r7, r3
004d570e: it           lt
004d5710: movlt        r3, r7
004d5712: uxth         r0, r3
004d5714: mov.w        r2, #0x200
004d5718: cmp          r0, r2
004d571a: it           ls
004d571c: movls        r0, #0x46
004d571e: strh.w       r2, [sp, #0x20]
004d5722: bls          #0x4d572e
004d5724: add          r3, sp, #0x20
004d5726: add          r2, sp, #0x18
004d5728: movs         r1, #2
004d572a: bl           #0x4d6f88
004d572e: mov          r3, r0
004d5730: cmp          r3, #0
004d5732: ble          #0x4d5744
004d5734: vmov         s0, r0
004d5738: vldr         s1, [pc, #0x4c]
004d573c: vcvt.f32.s32 s0, s0
004d5740: vmul.f32     s16, s0, s1
004d5744: add.w        r1, r5, #0x5c
004d5748: vmov.f32     s0, s16
004d574c: mov          r0, r5
004d574e: bl           #0x4d5910
004d5752: orrs.w       r3, r0, sl
004d5756: bne          #0x4d5774
004d5758: ldrb.w       r3, [sp, #0x74]
004d575c: cmp          r3, #1
004d575e: bne          #0x4d5774
004d5760: add          r1, sp, #0x78
004d5762: add.w        r2, r5, #0x5c
004d5766: mov          r0, r5
004d5768: bl           #0x4d579c
004d576c: b            #0x4d5774
004d576e: movs         r3, #0
004d5770: strb.w       r3, [r5, #0x70]
004d5774: movs         r0, #0
004d5776: add          sp, #0x28
004d5778: bl           #0x4018f4
004d577c: vpop         {d8}
004d5780: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp}
004d5784: ldr          pc, [sp], #0x14
