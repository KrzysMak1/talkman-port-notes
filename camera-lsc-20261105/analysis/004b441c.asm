004b441c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b4420: add.w        fp, sp, #0x1c
004b4424: vpush        {d8}
004b4428: sub          sp, #0x74
004b442a: mov          r8, r1
004b442c: add.w        r5, r0, #0x4c
004b4430: movs         r1, #0
004b4432: mov          r7, r0
004b4434: add.w        sl, r0, #0x2e8
004b4438: mov          r0, r5
004b443a: str          r1, [sp, #0x20]
004b443c: bl           #0x4acc34
004b4440: cmp          r0, #0
004b4442: beq.w        #0x4b491e
004b4446: ldr.w        r3, [r7, #0x1a8]
004b444a: cmp          r3, #0
004b444c: blt.w        #0x4b491e
004b4450: ldrb         r3, [r7, #8]
004b4452: cmp          r3, #0
004b4454: beq.w        #0x4b491e
004b4458: ldrb.w       r3, [r7, #0x23]
004b445c: vldr         s17, [pc, #0x1a8]
004b4460: mov.w        r6, #0x39c
004b4464: mov.w        lr, #0x450
004b4468: mov          sb, r1
004b446a: cbz          r3, #0x4b44a8
004b446c: add.w        r4, r7, #0x4c0
004b4470: ldm          r4!, {r0, r1, r2, r3}
004b4472: adds         r5, r7, r6
004b4474: stm          r5!, {r0, r1, r2, r3}
004b4476: ldm          r4!, {r0, r1, r2, r3}
004b4478: stm          r5!, {r0, r1, r2, r3}
004b447a: ldm          r4!, {r0, r1, r2, r3}
004b447c: stm          r5!, {r0, r1, r2, r3}
004b447e: ldm          r4!, {r0, r1, r2, r3}
004b4480: stm          r5!, {r0, r1, r2, r3}
004b4482: ldm          r4!, {r0, r1, r2, r3}
004b4484: stm          r5!, {r0, r1, r2, r3}
004b4486: ldm          r4!, {r1, r2, r3}
004b4488: add.w        r4, r7, #0x478
004b448c: stm          r5!, {r1, r2, r3}
004b448e: add.w        r5, r7, lr
004b4492: ldm          r4!, {r0, r1, r2, r3}
004b4494: stm          r5!, {r0, r1, r2, r3}
004b4496: ldm          r4!, {r0, r1, r2, r3}
004b4498: stm          r5!, {r0, r1, r2, r3}
004b449a: ldm          r4!, {r2, r3}
004b449c: stm          r5!, {r2, r3}
004b449e: add.w        r3, r7, lr
004b44a2: str.w        sb, [r3, #8]
004b44a6: b            #0x4b468a
004b44a8: ldrb         r3, [r7, #0x19]
004b44aa: movs         r2, #1
004b44ac: cmp          r3, #0
004b44ae: ldrb.w       r3, [r7, #0x2f]
004b44b2: it           ne
004b44b4: movne        r2, #0
004b44b6: cbnz         r3, #0x4b44be
004b44b8: cmp          r2, #0
004b44ba: beq.w        #0x4b468a
004b44be: movw         r2, #0x110c
004b44c2: ldr          r3, [r7, r2]
004b44c4: add.w        r4, r7, #0x374
004b44c8: adds         r3, r3, #1
004b44ca: str          r3, [r7, r2]
004b44cc: ldr.w        r3, [r7, #0xec]
004b44d0: cbz          r3, #0x4b44f0
004b44d2: ldr.w        r3, [r7, #0xf0]
004b44d6: cbz          r3, #0x4b44f0
004b44d8: ldr.w        r3, [r7, #0xf4]
004b44dc: cbz          r3, #0x4b44f0
004b44de: ldr          r1, [r4, #0x20]
004b44e0: ldr          r0, [r4, #4]
004b44e2: add.w        r2, r7, #0x21c
004b44e6: add.w        r3, r7, #0xec
004b44ea: bl           #0x4ad930
004b44ee: b            #0x4b44fc
004b44f0: ldr          r1, [r4, #0x20]
004b44f2: ldr          r0, [r4, #4]
004b44f4: add.w        r2, r7, #0xec
004b44f8: bl           #0x4ada78
004b44fc: ldr          r3, [r4, #0x20]
004b44fe: subs         r0, r3, #1
004b4500: ldr          r3, [r4, #4]
004b4502: cmp          r0, #1
004b4504: blo          #0x4b451a
004b4506: adds         r1, r3, #4
004b4508: ldr          r2, [r1, #-0x4]
004b450c: ldr          r3, [r1], #4
004b4510: add          r3, r2
004b4512: str          r3, [r1, #-0x4]
004b4516: subs         r0, r0, #1
004b4518: bne          #0x4b4508
004b451a: ldr.w        r3, [r7, #0x1f4]
004b451e: ldrb.w       r2, [r7, #0x4b4]
004b4522: mov          r1, r4
004b4524: cmp          r3, #1
004b4526: it           gt
004b4528: movgt        r3, #1
004b452a: str          r2, [sp]
004b452c: it           le
004b452e: movle        r3, #0
004b4530: mov          r2, r5
004b4532: mov          r0, r7
004b4534: bl           #0x4adb28
004b4538: ldr.w        r3, [r7, #0x2d8]
004b453c: mov          r2, r5
004b453e: mov          r1, r4
004b4540: vldr         s1, [r3, #0x34]
004b4544: vldr         s0, [r3, #0x30]
004b4548: bl           #0x4adc24
004b454c: ldr.w        r3, [r7, #0x1f4]
004b4550: mov          r1, sl
004b4552: mov          r0, r7
004b4554: cmp          r3, #1
004b4556: ldr.w        r3, [r7, #0x2d8]
004b455a: it           gt
004b455c: movgt        r2, #1
004b455e: it           le
004b4560: movle        r2, #0
004b4562: ldr          r3, [r3, #8]
004b4564: str          r2, [sp, #8]
004b4566: add.w        r2, r7, #0x448
004b456a: str          r3, [sp, #0x10]
004b456c: ldrb.w       r3, [r7, #0x2f]
004b4570: str          r5, [sp, #4]
004b4572: str          r4, [sp]
004b4574: str          r3, [sp, #0xc]
004b4576: add.w        r3, r7, #0x2dc
004b457a: bl           #0x4ae0dc
004b457e: ldrb.w       r1, [r7, #0x20]
004b4582: mov          r0, r7
004b4584: bl           #0x4ad760
004b4588: ldr.w        r3, [r7, #0x1f4]
004b458c: cmp          r3, #1
004b458e: ble          #0x4b4596
004b4590: mov.w        lr, #1
004b4594: b            #0x4b459a
004b4596: mov.w        lr, #0
004b459a: ldr.w        r4, [r7, #0x2d8]
004b459e: ldr.w        r5, [r7, #0x39c]
004b45a2: add.w        r6, r7, #0xc
004b45a6: add.w        r3, r7, #0x5e0
004b45aa: addw         r2, r7, #0x51c
004b45ae: add.w        r1, r7, #0x3b8
004b45b2: mov          r0, r7
004b45b4: str          r4, [sp, #0xc]
004b45b6: str          r5, [sp, #4]
004b45b8: str          r6, [sp, #0x10]
004b45ba: str.w        lr, [sp, #8]
004b45be: str.w        sl, [sp]
004b45c2: bl           #0x4af17c
004b45c6: ldr.w        r3, [r7, #0x1a8]
004b45ca: vldr         s1, [sl, #0x18]
004b45ce: vldr         s10, [r7, #0x3c]
004b45d2: vcvt.f64.f32 d4, s0
004b45d6: vmov         s4, r3
004b45da: vcvt.f64.f32 d3, s1
004b45de: vcvt.f64.s32 d6, s4
004b45e2: vdiv.f64     d2, d4, d3
004b45e6: vcmpe.f32    s10, #0
004b45ea: vmov.f32     s16, s0
004b45ee: vmul.f64     d4, d2, d6
004b45f2: vmrs         apsr_nzcv, fpscr
004b45f6: ble          #0x4b462c
004b45f8: vldr         s2, [sl, #0x1c]
004b45fc: vldr         s4, [pc, #4]
004b4600: b            #0x4b460c
004b4602: trap         
004b4604: movs         r0, r0
004b4606: rors         r0, r1
004b4608: movs         r0, r0
004b460a: lsls         r0, r4
004b460c: vsub.f32     s0, s1, s10
004b4610: vmov.f32     s3, s17
004b4614: vmov.f32     s16, s10
004b4618: bl           #0x489ed0
004b461c: vcvt.f64.f32 d1, s10
004b4620: vcvt.f64.f32 d0, s0
004b4624: vdiv.f64     d0, d1, d0
004b4628: vmul.f64     d4, d0, d6
004b462c: ldrb.w       r3, [r7, #0x2f]
004b4630: ldrb.w       r2, [r7, #0x2b]
004b4634: ldr.w        r1, [r7, #0x1ac]
004b4638: vldr         s0, [pc, #0x360]
004b463c: str          r3, [sp]
004b463e: ldrb.w       r3, [r7, #0x2a]
004b4642: mov.w        r4, #0x450
004b4646: adds         r0, r7, r4
004b4648: bl           #0x4ace48
004b464c: ldr          r3, [r7, #0xc]
004b464e: ldrb         r2, [r7, #0x18]
004b4650: vmov.f64     d0, d4
004b4654: add.w        r1, r7, #0x3f0
004b4658: adds         r0, r7, r4
004b465a: bl           #0x4af564
004b465e: addw         r2, r7, #0x3ed
004b4662: vcvt.s32.f64 s0, d0
004b4666: add.w        r1, r7, #0x3ec
004b466a: vmov         r3, s0
004b466e: vmov.f32     s1, s16
004b4672: str.w        r3, [r7, #0x39c]
004b4676: ldrb.w       r3, [r7, #0x2f]
004b467a: vldr         s0, [sl, #0x18]
004b467e: bl           #0x4af3a4
004b4682: mov.w        lr, r4
004b4686: mov.w        r6, #0x39c
004b468a: ldrb.w       r3, [r7, #0x22]
004b468e: cbz          r3, #0x4b46c2
004b4690: adds         r4, r7, r6
004b4692: ldm          r4!, {r0, r1, r2, r3}
004b4694: add.w        r5, r7, #0x4c0
004b4698: stm          r5!, {r0, r1, r2, r3}
004b469a: ldm          r4!, {r0, r1, r2, r3}
004b469c: stm          r5!, {r0, r1, r2, r3}
004b469e: ldm          r4!, {r0, r1, r2, r3}
004b46a0: stm          r5!, {r0, r1, r2, r3}
004b46a2: ldm          r4!, {r0, r1, r2, r3}
004b46a4: stm          r5!, {r0, r1, r2, r3}
004b46a6: ldm          r4!, {r0, r1, r2, r3}
004b46a8: stm          r5!, {r0, r1, r2, r3}
004b46aa: ldm          r4!, {r1, r2, r3}
004b46ac: add.w        r4, r7, lr
004b46b0: stm          r5!, {r1, r2, r3}
004b46b2: add.w        r5, r7, #0x478
004b46b6: ldm          r4!, {r0, r1, r2, r3}
004b46b8: stm          r5!, {r0, r1, r2, r3}
004b46ba: ldm          r4!, {r0, r1, r2, r3}
004b46bc: stm          r5!, {r0, r1, r2, r3}
004b46be: ldm          r4!, {r2, r3}
004b46c0: stm          r5!, {r2, r3}
004b46c2: ldrb.w       lr, [r7, #0x28]
004b46c6: mov.w        r1, #0x1c0
004b46ca: cmp.w        lr, #0
004b46ce: beq          #0x4b46e2
004b46d0: ldr.w        r3, [r7, #0x3cc]
004b46d4: cmp          r3, #3
004b46d6: bne          #0x4b46e2
004b46d8: ldrb.w       r3, [r7, #0x3dc]
004b46dc: cmp          r3, #1
004b46de: beq.w        #0x4b4838
004b46e2: movs         r3, #0
004b46e4: adds         r4, r7, r1
004b46e6: strd         r3, r3, [sp, #0x28]
004b46ea: strd         r3, r3, [sp, #0x30]
004b46ee: strd         r3, r3, [sp, #0x38]
004b46f2: strb.w       r3, [sp, #0x40]
004b46f6: strb.w       r3, [sp, #0x41]
004b46fa: str          r3, [sp, #0x44]
004b46fc: ldm          r4!, {r0, r1, r2, r3}
004b46fe: add          r5, sp, #0x48
004b4700: stm          r5!, {r0, r1, r2, r3}
004b4702: ldm          r4!, {r0, r1, r2, r3}
004b4704: stm          r5!, {r0, r1, r2, r3}
004b4706: ldm          r4!, {r1, r2, r3}
004b4708: add.w        r4, r7, #0x1ec
004b470c: stm          r5!, {r1, r2, r3}
004b470e: strb.w       sb, [r7, #0x3e5]
004b4712: ldr          r3, [r4]
004b4714: cmp          r3, #0
004b4716: beq          #0x4b47dc
004b4718: ldr          r3, [r4, #4]
004b471a: cmp          r3, #1
004b471c: beq          #0x4b47dc
004b471e: cmp.w        lr, #0
004b4722: bne          #0x4b47f6
004b4724: add.w        r3, r7, #0xc
004b4728: str          r3, [sp, #0x14]
004b472a: add.w        r3, r7, #0x2a0
004b472e: str          r3, [sp, #0x10]
004b4730: add.w        r3, r7, #0x260
004b4734: str          r3, [sp, #8]
004b4736: add.w        r3, r7, #0x1a8
004b473a: str          r3, [sp, #4]
004b473c: ldr.w        r3, [r7, #0x39c]
004b4740: add          r2, sp, #0x48
004b4742: add          r1, sp, #0x28
004b4744: str          r3, [sp]
004b4746: add.w        r3, r7, #0x448
004b474a: mov          r0, r7
004b474c: str.w        sl, [sp, #0x18]
004b4750: str          r4, [sp, #0xc]
004b4752: bl           #0x4b0808
004b4756: ldr          r2, [r4]
004b4758: movw         r3, #0x101
004b475c: mov          lr, r0
004b475e: cmp          r2, r3
004b4760: str          r0, [sp, #0x20]
004b4762: beq          #0x4b476c
004b4764: cmp          r2, #1
004b4766: it           ne
004b4768: movne        r5, #0
004b476a: bne          #0x4b476e
004b476c: movs         r5, #1
004b476e: ldrd         r3, r4, [sp, #0x28]
004b4772: ldr.w        r2, [r7, #0x4a8]
004b4776: adds         r1, r7, r6
004b4778: str          r3, [r7, r6]
004b477a: ldrd         r3, r0, [sp, #0x30]
004b477e: strd         r0, r4, [r1, #0x30]
004b4782: strd         r4, r3, [r1, #0x38]
004b4786: ldrb.w       r3, [sp, #0x40]
004b478a: str          r2, [r1, #0x44]
004b478c: strb.w       r3, [r1, #0x40]
004b4790: cbz          r5, #0x4b47a0
004b4792: cmp          r4, #0
004b4794: ble          #0x4b479c
004b4796: movs         r3, #0x64
004b4798: str          r3, [r1, #0x34]
004b479a: b            #0x4b47a0
004b479c: str.w        sb, [r1, #0x34]
004b47a0: cmp.w        lr, #0
004b47a4: bne          #0x4b47d0
004b47a6: cmp          r0, #2
004b47a8: beq          #0x4b47b8
004b47aa: cmp          r0, #3
004b47ac: beq          #0x4b47b8
004b47ae: cmp          r0, #4
004b47b0: beq          #0x4b47b8
004b47b2: ldrb.w       r3, [r7, #0x4a4]
004b47b6: cbz          r3, #0x4b47f6
004b47b8: add          r4, sp, #0x48
004b47ba: ldm          r4!, {r0, r1, r2, r3}
004b47bc: mov.w        lr, #0x1c0
004b47c0: add.w        r5, r7, lr
004b47c4: stm          r5!, {r0, r1, r2, r3}
004b47c6: ldm          r4!, {r0, r1, r2, r3}
004b47c8: stm          r5!, {r0, r1, r2, r3}
004b47ca: ldm          r4!, {r1, r2, r3}
004b47cc: stm          r5!, {r1, r2, r3}
004b47ce: b            #0x4b47fa
004b47d0: mov          r0, lr
004b47d2: add          sp, #0x74
004b47d4: vpop         {d8}
004b47d8: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004b47dc: adds         r3, r7, r6
004b47de: mvn          r2, #0
004b47e2: strd         sb, r2, [r3, #0x30]
004b47e6: strd         r2, r2, [r3, #0x38]
004b47ea: strb.w       sb, [r3, #0x40]
004b47ee: strb.w       sb, [r3, #0x41]
004b47f2: str.w        sb, [r7, #0x4a8]
004b47f6: mov.w        lr, #0x1c0
004b47fa: ldr          r3, [r7, #0xc]
004b47fc: cmp          r3, #1
004b47fe: bne          #0x4b4806
004b4800: add.w        r2, r7, #0x28c
004b4804: b            #0x4b480a
004b4806: add.w        r2, r7, #0x278
004b480a: ldr.w        r3, [r7, #0x39c]
004b480e: str          r2, [sp, #4]
004b4810: add.w        r2, r7, #0x4a0
004b4814: str          r3, [sp, #0x10]
004b4816: add.w        r3, r7, #0x128
004b481a: str          r3, [sp, #0xc]
004b481c: add.w        r3, r7, #0x278
004b4820: str          r3, [sp, #8]
004b4822: add.w        r3, r7, lr
004b4826: str          r3, [sp]
004b4828: add.w        r3, r7, #0xc
004b482c: adds         r1, r7, r6
004b482e: mov          r0, r7
004b4830: bl           #0x4b0178
004b4834: mov.w        r1, #0x1c0
004b4838: ldrb.w       r3, [r7, #0x2e]
004b483c: cbz          r3, #0x4b4852
004b483e: adds         r2, r7, r6
004b4840: ldr          r3, [r2, #0x30]
004b4842: cmp          r3, #3
004b4844: bne          #0x4b4852
004b4846: strd         sb, sb, [r2, #0x30]
004b484a: strd         sb, sb, [r2, #0x38]
004b484e: strb.w       sb, [r2, #0x40]
004b4852: ldrb.w       r3, [r7, #0x2c]
004b4856: vldr         s2, [sl, #0x10]
004b485a: movs         r2, #0
004b485c: cbz          r3, #0x4b486e
004b485e: ldr.w        r3, [r7, #0x200]
004b4862: cbz          r3, #0x4b488a
004b4864: cmp          r3, #1
004b4866: beq          #0x4b48ca
004b4868: cmp          r3, #2
004b486a: bne          #0x4b48ca
004b486c: movs         r2, #1
004b486e: ldrb.w       r3, [r7, #0x21]
004b4872: strb.w       r2, [r7, #0x3dd]
004b4876: movs         r2, #0
004b4878: cbz          r3, #0x4b48d0
004b487a: ldr.w        r2, [r7, #0x3a0]
004b487e: ldr.w        r3, [r7, #0x1e8]
004b4882: cmp          r2, r3
004b4884: blt          #0x4b48ce
004b4886: movs         r2, #1
004b4888: b            #0x4b48d0
004b488a: ldrd         r3, r2, [r7, #0x3a0]
004b488e: mul          r2, r2, r3
004b4892: asrs         r3, r2, #7
004b4894: add.w        r3, r2, r3, lsr #24
004b4898: asrs         r2, r3, #8
004b489a: movw         r3, #0x7530
004b489e: cmp          r2, r3
004b48a0: bge          #0x4b486c
004b48a2: ldrb.w       r3, [r7, #0x2f]
004b48a6: cmp          r3, #0
004b48a8: bne          #0x4b486c
004b48aa: vldr         s1, [sl, #8]
004b48ae: vmul.f32     s0, s2, s17
004b48b2: vcmpe.f32    s1, s0
004b48b6: vmrs         apsr_nzcv, fpscr
004b48ba: ble          #0x4b48ca
004b48bc: vldr         s0, [pc, #0xd8]
004b48c0: vcmpe.f32    s2, s0
004b48c4: vmrs         apsr_nzcv, fpscr
004b48c8: bgt          #0x4b486c
004b48ca: movs         r2, #0
004b48cc: b            #0x4b486e
004b48ce: movs         r2, #0
004b48d0: strb.w       r2, [r7, #0x3e6]
004b48d4: ldr          r3, [r7, #0xc]
004b48d6: adds         r2, r7, r1
004b48d8: adds         r1, r7, r6
004b48da: cbz          r3, #0x4b48e0
004b48dc: cmp          r3, #2
004b48de: bne          #0x4b48ec
004b48e0: ldr          r3, [r1, #4]
004b48e2: ldr          r2, [r2, #0xc]
004b48e4: cmp          r3, r2
004b48e6: ble          #0x4b48ea
004b48e8: mov          r3, r2
004b48ea: str          r3, [r1, #4]
004b48ec: adds         r4, r7, r6
004b48ee: ldm          r4!, {r0, r1, r2, r3}
004b48f0: stm.w        r8!, {r0, r1, r2, r3}
004b48f4: ldm          r4!, {r0, r1, r2, r3}
004b48f6: stm.w        r8!, {r0, r1, r2, r3}
004b48fa: ldm          r4!, {r0, r1, r2, r3}
004b48fc: stm.w        r8!, {r0, r1, r2, r3}
004b4900: ldm          r4!, {r0, r1, r2, r3}
004b4902: stm.w        r8!, {r0, r1, r2, r3}
004b4906: ldm          r4!, {r0, r1, r2, r3}
004b4908: stm.w        r8!, {r0, r1, r2, r3}
004b490c: ldm          r4!, {r1, r2, r3}
004b490e: ldr          r0, [sp, #0x20]
004b4910: stm.w        r8, {r1, r2, r3}
004b4914: add          sp, #0x74
004b4916: vpop         {d8}
004b491a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004b491e: movw         r3, #0x3a98
004b4922: strd         r3, r3, [r8]
004b4926: mov.w        r3, #0x100
004b492a: strd         r3, r3, [r8, #8]
004b492e: movs         r3, #1
004b4930: mvn          r2, #0
004b4934: mov.w        sb, #0
004b4938: strb.w       r3, [r8, #0x1c]
004b493c: strd         r2, r2, [r8, #0x20]
004b4940: strd         r2, r2, [r8, #0x28]
004b4944: strd         sb, sb, [r8, #0x30]
004b4948: strd         sb, r2, [r8, #0x38]
004b494c: strb.w       sb, [r8, #0x40]
004b4950: strb.w       sb, [r8, #0x41]
004b4954: str.w        sb, [r8, #0x44]
004b4958: strb.w       sb, [r8, #0x48]
004b495c: strb.w       sb, [r8, #0x49]
004b4960: strb.w       sb, [r8, #0x4a]
004b4964: strh.w       r2, [r8, #0x4c]
004b4968: strb.w       r2, [r8, #0x4e]
004b496c: strb.w       sb, [r8, #0x4f]
004b4970: strb.w       sb, [r8, #0x50]
004b4974: strb.w       sb, [r8, #0x51]
004b4978: str.w        sb, [r8, #0x54]
004b497c: strb.w       sb, [r8, #0x58]
004b4980: strb.w       sb, [r8, #0x59]
004b4984: strb.w       sb, [r8, #0x5a]
004b4988: strb.w       sb, [r8, #0x5b]
004b498c: mov          r0, r1
004b498e: add          sp, #0x74
004b4990: vpop         {d8}
004b4994: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
