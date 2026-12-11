004b5434: push         {r0, r1, r2, r3}
004b5436: push.w       {r4, r5, fp, lr}
004b543a: add.w        fp, sp, #8
004b543e: vldr         s11, [pc, #0x22c]
004b5442: vsub.f32     s8, s2, s4
004b5446: vsub.f32     s9, s3, s5
004b544a: ldr          r4, [sp, #0x2c]
004b544c: vsub.f32     s10, s0, s11
004b5450: vsub.f32     s1, s1, s11
004b5454: ldr          r5, [sp, #0x20]
004b5456: vmul.f32     s0, s8, s10
004b545a: vmul.f32     s2, s9, s10
004b545e: vdiv.f32     s0, s0, s1
004b5462: vdiv.f32     s1, s2, s1
004b5466: vldr         s8, [pc, #0x200]
004b546a: vadd.f32     s0, s0, s4
004b546e: vmov.f32     s9, s7
004b5472: vadd.f32     s2, s1, s5
004b5476: vmul.f32     s4, s0, s8
004b547a: vmul.f32     s5, s2, s8
004b547e: vstr         s0, [r4, #8]
004b5482: vsub.f32     s1, s8, s4
004b5486: vmov.f32     s10, s6
004b548a: vsub.f32     s0, s8, s5
004b548e: vstr         s2, [r4, #0xc]
004b5492: cmp          r5, #0
004b5494: vstr         s1, [r4]
004b5498: vstr         s0, [r4, #4]
004b549c: beq          #0x4b5546
004b549e: ldr          r3, [sp, #0x24]
004b54a0: ldr          r3, [r3]
004b54a2: cmp          r3, #1
004b54a4: bne          #0x4b551e
004b54a6: ldr          r3, [sp, #0x28]
004b54a8: ldr          r3, [r3]
004b54aa: cmp          r3, #2
004b54ac: beq          #0x4b54ec
004b54ae: cmp          r3, #3
004b54b0: beq          #0x4b54ec
004b54b2: cmp          r3, #1
004b54b4: beq          #0x4b54ba
004b54b6: cmp          r3, #0
004b54b8: bne          #0x4b5546
004b54ba: vldr         s2, [r5, #8]
004b54be: vldr         s0, [pc, #0x1a4]
004b54c2: vldr         s1, [r5]
004b54c6: vldr         s3, [pc, #0x198]
004b54ca: vmul.f32     s0, s2, s0
004b54ce: vsub.f32     s0, s1, s0
004b54d2: vstr         s0, [r4]
004b54d6: ldr          r3, [r5, #4]
004b54d8: str          r3, [r4, #4]
004b54da: vldr         s0, [r5, #8]
004b54de: vmul.f32     s0, s0, s3
004b54e2: vstr         s0, [r4, #8]
004b54e6: ldr          r3, [r5, #0xc]
004b54e8: str          r3, [r4, #0xc]
004b54ea: b            #0x4b5546
004b54ec: ldr          r3, [r5]
004b54ee: vldr         s2, [pc, #0x174]
004b54f2: vldr         s3, [pc, #0x16c]
004b54f6: str          r3, [r4]
004b54f8: vldr         s0, [r5, #0xc]
004b54fc: vldr         s1, [r5, #4]
004b5500: vmul.f32     s0, s0, s2
004b5504: vsub.f32     s0, s1, s0
004b5508: vstr         s0, [r4, #4]
004b550c: ldr          r3, [r5, #8]
004b550e: str          r3, [r4, #8]
004b5510: vldr         s0, [r5, #0xc]
004b5514: vmul.f32     s0, s0, s3
004b5518: vstr         s0, [r4, #0xc]
004b551c: b            #0x4b5546
004b551e: vldr         s1, [r5, #0xc]
004b5522: vldr         s3, [r5, #4]
004b5526: vldr         s0, [r5, #8]
004b552a: vldr         s2, [r5]
004b552e: vmla.f32     s3, s1, s8
004b5532: vmla.f32     s2, s0, s8
004b5536: vsub.f32     s0, s3, s5
004b553a: vsub.f32     s1, s2, s4
004b553e: vstr         s0, [r4, #4]
004b5542: vstr         s1, [r4]
004b5546: vldr         s1, [r4, #4]
004b554a: vldr         s7, [sp, #0x1c]
004b554e: vldr         s0, [r4]
004b5552: vldr         s6, [sp, #0x18]
004b5556: vldr         s4, [r4, #8]
004b555a: vmul.f32     s3, s1, s7
004b555e: vldr         s1, [sp, #0x14]
004b5562: vldr         s5, [r4, #0xc]
004b5566: vmul.f32     s2, s0, s6
004b556a: vldr         s0, [sp, #0x10]
004b556e: vadd.f32     s11, s1, s3
004b5572: vldr         s1, [pc, #0xe8]
004b5576: vmul.f32     s4, s4, s6
004b557a: vadd.f32     s6, s0, s2
004b557e: vmul.f32     s0, s5, s7
004b5582: vcmpe.f32    s4, s1
004b5586: vstr         s11, [r4, #4]
004b558a: vstr         s6, [r4]
004b558e: vstr         s4, [r4, #8]
004b5592: vmrs         apsr_nzcv, fpscr
004b5596: vstr         s0, [r4, #0xc]
004b559a: ble          #0x4b55a0
004b559c: vstr         s1, [r4, #8]
004b55a0: vcmpe.f32    s0, s1
004b55a4: vmrs         apsr_nzcv, fpscr
004b55a8: ble          #0x4b55ae
004b55aa: vstr         s1, [r4, #0xc]
004b55ae: vldr         s2, [pc, #0xa8]
004b55b2: vcmpe.f32    s6, s2
004b55b6: vmrs         apsr_nzcv, fpscr
004b55ba: bhs          #0x4b55c0
004b55bc: vstr         s2, [r4]
004b55c0: vldr         s3, [r4, #8]
004b55c4: vldr         s0, [r4]
004b55c8: vadd.f32     s0, s0, s3
004b55cc: vcmpe.f32    s0, s1
004b55d0: vmrs         apsr_nzcv, fpscr
004b55d4: ble          #0x4b55de
004b55d6: vsub.f32     s0, s1, s3
004b55da: vstr         s0, [r4]
004b55de: vcmpe.f32    s11, s2
004b55e2: vmrs         apsr_nzcv, fpscr
004b55e6: bhs          #0x4b55ec
004b55e8: vstr         s2, [r4, #4]
004b55ec: vldr         s2, [r4, #0xc]
004b55f0: vldr         s0, [r4, #4]
004b55f4: vadd.f32     s0, s0, s2
004b55f8: vcmpe.f32    s0, s1
004b55fc: vmrs         apsr_nzcv, fpscr
004b5600: ble          #0x4b560a
004b5602: vsub.f32     s0, s1, s2
004b5606: vstr         s0, [r4, #4]
004b560a: vcmpe.f32    s3, s10
004b560e: vmrs         apsr_nzcv, fpscr
004b5612: bhs          #0x4b562c
004b5614: vldr         s1, [r4]
004b5618: vmul.f32     s0, s10, s8
004b561c: vstr         s10, [r4, #8]
004b5620: vmla.f32     s1, s3, s8
004b5624: vsub.f32     s0, s1, s0
004b5628: vstr         s0, [r4]
004b562c: vcmpe.f32    s2, s9
004b5630: vmrs         apsr_nzcv, fpscr
004b5634: bhs          #0x4b564e
004b5636: vldr         s1, [r4, #4]
004b563a: vmul.f32     s0, s9, s8
004b563e: vstr         s9, [r4, #0xc]
004b5642: vmla.f32     s1, s2, s8
004b5646: vsub.f32     s0, s1, s0
004b564a: vstr         s0, [r4, #4]
004b564e: pop.w        {r4, r5, fp}
004b5652: ldr          pc, [sp], #0x14
