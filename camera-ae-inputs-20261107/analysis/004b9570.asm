004b9570: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b9574: add.w        fp, sp, #0x1c
004b9578: vpush        {d8}
004b957c: sub          sp, #0x7c
004b957e: mov          sb, r3
004b9580: add.w        lr, sb, #0x14
004b9584: ldm.w        lr, {r4, r5, r6, r7}
004b9588: movs         r3, #0
004b958a: strd         r3, r3, [sp, #0x28]
004b958e: strd         r3, r3, [sp, #0x30]
004b9592: add.w        r8, sp, #0x3c
004b9596: strd         r0, r2, [sp, #0x20]
004b959a: vmov.f32     s16, s0
004b959e: mov          sl, r1
004b95a0: mvns         r3, r3
004b95a2: strh.w       r3, [sp, #0x38]
004b95a6: strh.w       r3, [sp, #0x3a]
004b95aa: stm.w        r8, {r4, r5, r6, r7}
004b95ae: ldr.w        r4, [lr, #0x10]
004b95b2: ldr.w        r3, [sb, #0x20]
004b95b6: str.w        r4, [r8, #0x10]
004b95ba: str          r3, [sp, #0x48]
004b95bc: ldr.w        r3, [sb]
004b95c0: cbz          r3, #0x4b95f4
004b95c2: ldr.w        r3, [sb, #4]
004b95c6: cbz          r3, #0x4b95f4
004b95c8: ldr.w        r3, [sb, #8]
004b95cc: cbz          r3, #0x4b95f4
004b95ce: ldr.w        r3, [sb, #0xc]
004b95d2: cbz          r3, #0x4b95f4
004b95d4: ldrsh.w      r3, [sb, #0x10]
004b95d8: cmp          r3, #0
004b95da: ble          #0x4b95f4
004b95dc: ldrsh.w      r3, [sb, #0x12]
004b95e0: cmp          r3, #0
004b95e2: ble          #0x4b95f4
004b95e4: ldm.w        sb, {r0, r1, r2, r3}
004b95e8: add          r4, sp, #0x28
004b95ea: stm.w        r4, {r0, r1, r2, r3}
004b95ee: ldr.w        r3, [sb, #0x10]
004b95f2: str          r3, [r4, #0x10]
004b95f4: ldr.w        r3, [sb, #0x30]
004b95f8: add.w        r4, sb, #0x38
004b95fc: add          r5, sp, #0x60
004b95fe: str          r3, [sp, #0x58]
004b9600: ldrb.w       r3, [sb, #0x34]
004b9604: strb.w       r3, [sp, #0x5c]
004b9608: ldm.w        r4, {r0, r1, r2, r3}
004b960c: stm.w        r5, {r0, r1, r2, r3}
004b9610: ldr          r3, [r4, #0x10]
004b9612: ldr          r4, [sp, #0xb0]
004b9614: str          r3, [r5, #0x10]
004b9616: ldrb.w       r3, [sb, #0x4c]
004b961a: mov          r0, r4
004b961c: strb.w       r3, [sp, #0x74]
004b9620: ldr.w        r3, [sb, #0x28]
004b9624: str          r3, [sp, #0x50]
004b9626: ldr.w        r3, [sb, #0x2c]
004b962a: ldr.w        sb, [sp, #0xbc]
004b962e: str          r3, [sp, #0x54]
004b9630: mov          r1, sb
004b9632: bl           #0x4ba204
004b9636: ldr          r7, [sp, #0xc4]
004b9638: movs         r6, #0
004b963a: mov          r8, r0
004b963c: mov          r5, r7
004b963e: mov          lr, r6
004b9640: ldrsb.w      r3, [r4, #0xc]
004b9644: cmp          r3, #0x1c
004b9646: it           ge
004b9648: movge        r3, #0x1c
004b964a: cmp          r6, r3
004b964c: bge          #0x4b96ae
004b964e: ldr          r3, [r4]
004b9650: add.w        r2, r3, lr
004b9654: ldrsh.w      r1, [r2, #4]
004b9658: str          r1, [r5, #8]
004b965a: ldr          r0, [r4, #0x78]
004b965c: ldrsh.w      r3, [r0, lr]
004b9660: str          r3, [r5, #0x78]
004b9662: ldr          r2, [r4, #0x78]
004b9664: add.w        r1, r2, lr
004b9668: ldrsh.w      r0, [r1, #2]
004b966c: add.w        lr, lr, #6
004b9670: str.w        r0, [r5, #0xe8]
004b9674: ldr          r3, [r4, #0x7c]
004b9676: ldrsh.w      r2, [r3, r6, lsl #2]
004b967a: str.w        r2, [r5, #0x158]
004b967e: ldr          r1, [r4, #0x7c]
004b9680: add.w        r0, r1, r6, lsl #2
004b9684: ldrsh.w      r3, [r0, #2]
004b9688: str.w        r3, [r5, #0x1c8]
004b968c: ldr.w        r2, [r4, #0x80]
004b9690: ldrsh.w      r1, [r2, r6, lsl #2]
004b9694: str.w        r1, [r5, #0x238]
004b9698: ldr.w        r3, [r4, #0x80]
004b969c: add.w        r0, r3, r6, lsl #2
004b96a0: ldrsh.w      r2, [r0, #2]
004b96a4: adds         r6, r6, #1
004b96a6: str.w        r2, [r5, #0x2a8]
004b96aa: adds         r5, r5, #4
004b96ac: b            #0x4b9640
004b96ae: ldr          r6, [sp, #0xb4]
004b96b0: ldr          r5, [sp, #0xac]
004b96b2: cmp.w        r8, #0
004b96b6: bne.w        #0x4b97de
004b96ba: ldr          r1, [sp, #0xa8]
004b96bc: add          r0, sp, #0x28
004b96be: mov          r3, sb
004b96c0: mov          r2, r6
004b96c2: vmov.f32     s0, s16
004b96c6: str          r7, [sp]
004b96c8: bl           #0x4ba81c
004b96cc: ldr          r3, [r6, #0x34]
004b96ce: vldr         s1, [pc, #0x304] ; 0x3f000000 f32=0.5
004b96d2: mov          r8, r0
004b96d4: str.w        r3, [r7, #0xbfc]
004b96d8: ldr          r3, [r6, #0x38]
004b96da: str.w        r3, [r7, #0xc00]
004b96de: ldr          r3, [r6, #0x3c]
004b96e0: str.w        r3, [r7, #0xc04]
004b96e4: ldr          r3, [r6, #0x40]
004b96e6: str.w        r3, [r7, #0xc08]
004b96ea: ldr          r3, [r6, #0x44]
004b96ec: str.w        r3, [r7, #0xc0c]
004b96f0: ldr          r3, [r6, #0x48]
004b96f2: str.w        r3, [r7, #0xc10]
004b96f6: ldr          r3, [r6, #0x4c]
004b96f8: str.w        r3, [r7, #0xc14]
004b96fc: ldr          r3, [r6, #0x50]
004b96fe: str.w        r3, [r7, #0xc18]
004b9702: ldr          r3, [r6, #0x54]
004b9704: str.w        r3, [r7, #0xc1c]
004b9708: ldr          r3, [r6, #0x58]
004b970a: str.w        r3, [r7, #0xc20]
004b970e: vldr         s0, [r6, #0x5c]
004b9712: vadd.f32     s0, s0, s1
004b9716: vcvt.s32.f32 s0, s0
004b971a: vmov         r3, s0
004b971e: str.w        r3, [r7, #0xc24]
004b9722: ldr          r3, [r6, #0x60]
004b9724: str.w        r3, [r7, #0xc28]
004b9728: ldr          r3, [r6, #0x64]
004b972a: str.w        r3, [r7, #0xc2c]
004b972e: ldr          r3, [r6, #0x68]
004b9730: str.w        r3, [r7, #0xc30]
004b9734: ldr          r3, [r6, #0x6c]
004b9736: str.w        r3, [r7, #0xc34]
004b973a: ldr          r3, [r6, #0x70]
004b973c: str.w        r3, [r7, #0xc38]
004b9740: ldr          r3, [r6, #0x74]
004b9742: str.w        r3, [r7, #0xc3c]
004b9746: ldr          r3, [r6, #0x78]
004b9748: str.w        r3, [r7, #0xc40]
004b974c: ldr          r3, [r6, #0x7c]
004b974e: str.w        r3, [r7, #0xc44]
004b9752: ldr.w        r3, [r6, #0x80]
004b9756: str.w        r3, [r7, #0xc48]
004b975a: ldr.w        r3, [r6, #0x84]
004b975e: str.w        r3, [r7, #0xc4c]
004b9762: vldr         s0, [r6, #0x88]
004b9766: vadd.f32     s0, s0, s1
004b976a: vcvt.s32.f32 s0, s0
004b976e: vmov         r3, s0
004b9772: str.w        r3, [r7, #0xc50]
004b9776: ldr.w        r3, [r6, #0x8c]
004b977a: str.w        r3, [r7, #0xc54]
004b977e: ldr.w        r3, [r6, #0x90]
004b9782: str.w        r3, [r7, #0xc58]
004b9786: ldr.w        r3, [r6, #0x94]
004b978a: str.w        r3, [r7, #0xc5c]
004b978e: ldr.w        r3, [r6, #0x98]
004b9792: str.w        r3, [r7, #0xc60]
004b9796: ldr.w        r3, [r6, #0x9c]
004b979a: str.w        r3, [r7, #0xc64]
004b979e: ldr.w        r3, [r6, #0xa0]
004b97a2: str.w        r3, [r7, #0xc68]
004b97a6: ldr.w        r3, [r6, #0xa4]
004b97aa: str.w        r3, [r7, #0xc6c]
004b97ae: ldr.w        r3, [r6, #0xa8]
004b97b2: str.w        r3, [r7, #0xc70]
004b97b6: ldr.w        r3, [r6, #0xac]
004b97ba: str.w        r3, [r7, #0xc74]
004b97be: ldr.w        r3, [r6, #0xb0]
004b97c2: str.w        r3, [r7, #0xc78]
004b97c6: vldr         s0, [r6, #0xb4]
004b97ca: vadd.f32     s0, s0, s1
004b97ce: vcvt.s32.f32 s0, s0
004b97d2: vmov         r3, s0
004b97d6: str.w        r3, [r7, #0xc7c]
004b97da: ldr          r3, [r6, #0x30]
004b97dc: str          r3, [r5, #0x40]
004b97de: ldrsh.w      r3, [r5, #0xa]
004b97e2: cmp          r3, #0
004b97e4: bge          #0x4b97ee
004b97e6: mov          r1, r5
004b97e8: mov          r0, r4
004b97ea: bl           #0x4ba394
004b97ee: cmp.w        r8, #0
004b97f2: bne.w        #0x4b99ba
004b97f6: ldr          r0, [sp, #0x20]
004b97f8: cmp          r0, #6
004b97fa: bne.w        #0x4b998e
004b97fe: mov.w        r3, #0x100
004b9802: strh.w       r3, [sp, #0x20]
004b9806: strh.w       r3, [sp, #0x22]
004b980a: add          r3, sp, #0x24
004b980c: str          r3, [sp, #4]
004b980e: ldrsb.w      r2, [r4, #0xc]
004b9812: ldr          r1, [r4, #8]
004b9814: ldr          r0, [r4]
004b9816: add          r3, sp, #0x20
004b9818: str          r3, [sp]
004b981a: mov          r3, sl
004b981c: bl           #0x4a8504
004b9820: ldrsh.w      lr, [sp, #0x20]
004b9824: ldrsh.w      sb, [sp, #0x22]
004b9828: strh.w       lr, [r5]
004b982c: strh.w       sb, [r5, #2]
004b9830: ldrsb.w      r3, [r4, #0xc]
004b9834: ldr          r1, [r4]
004b9836: subs         r2, r3, #1
004b9838: cmp          r2, #0
004b983a: it           le
004b983c: movle        r3, #0
004b983e: it           gt
004b9840: movgt        r3, r2
004b9842: add.w        r3, r3, r3, lsl #1
004b9846: add.w        r3, r1, r3, lsl #1
004b984a: ldrsh.w      r3, [r3, #4]
004b984e: cmp          sl, r3
004b9850: it           le
004b9852: movle        r0, sl
004b9854: ble          #0x4b986c
004b9856: cmp          r2, #0
004b9858: it           le
004b985a: movle        r3, #0
004b985c: it           gt
004b985e: movgt        r3, r2
004b9860: add.w        r3, r3, r3, lsl #1
004b9864: add.w        r3, r1, r3, lsl #1
004b9868: ldrsh.w      r0, [r3, #4]
004b986c: ldrsh.w      r3, [r1, #4]
004b9870: cmp          r0, r3
004b9872: blt          #0x4b98a4
004b9874: cmp          r2, #0
004b9876: it           le
004b9878: movle        r3, #0
004b987a: it           gt
004b987c: movgt        r3, r2
004b987e: add.w        r3, r3, r3, lsl #1
004b9882: add.w        r3, r1, r3, lsl #1
004b9886: ldrsh.w      r3, [r3, #4]
004b988a: cmp          sl, r3
004b988c: it           le
004b988e: movle        r3, sl
004b9890: ble          #0x4b98a4
004b9892: cmp          r2, #0
004b9894: it           le
004b9896: movle        r2, #0
004b9898: add.w        r3, r2, r2, lsl #1
004b989c: add.w        r3, r1, r3, lsl #1
004b98a0: ldrsh.w      r3, [r3, #4]
004b98a4: strh         r3, [r5, #8]
004b98a6: add.w        r3, r5, #0xe
004b98aa: str          r3, [sp, #4]
004b98ac: add.w        r3, r5, #0xc
004b98b0: str          r3, [sp]
004b98b2: add.w        r3, r5, #0xa
004b98b6: mov          r1, sb
004b98b8: mov          r0, lr
004b98ba: bl           #0x4ba768
004b98be: ldr          r3, [sp, #0xc8]
004b98c0: ldrsh.w      r1, [r5, #0xa]
004b98c4: sxth         r3, r3
004b98c6: cmp          r3, r1
004b98c8: mov          r2, r3
004b98ca: it           gt
004b98cc: movgt        r2, r1
004b98ce: strh.w       r2, [r5, #0x52]
004b98d2: ldrsh.w      r2, [r5, #0xc]
004b98d6: cmp          r3, r2
004b98d8: it           le
004b98da: movle        r2, r3
004b98dc: strh.w       r2, [r5, #0x54]
004b98e0: ldrsh.w      r2, [r5, #0xe]
004b98e4: cmp          r3, r2
004b98e6: it           gt
004b98e8: movgt        r3, r2
004b98ea: strh.w       r3, [r5, #0x56]
004b98ee: movw         r3, #0x1328
004b98f2: str          r1, [r7, r3]
004b98f4: ldrsh.w      r2, [r5, #0xc]
004b98f8: adds         r3, r3, #4
004b98fa: str          r2, [r7, r3]
004b98fc: ldrsh.w      r2, [r5, #0xe]
004b9900: movw         r3, #0x1330
004b9904: str          r2, [r7, r3]
004b9906: ldrsh.w      r2, [r5, #0x52]
004b990a: adds         r3, r3, #4
004b990c: str          r2, [r7, r3]
004b990e: ldrsh.w      r2, [r5, #0x54]
004b9912: movw         r3, #0x1338
004b9916: str          r2, [r7, r3]
004b9918: ldrsh.w      r2, [r5, #0x56]
004b991c: adds         r3, r3, #4
004b991e: str          r2, [r7, r3]
004b9920: add.w        r2, r7, #0x11a0
004b9924: movs         r3, #6
004b9926: str          r3, [r2]
004b9928: ldrsh.w      r3, [r5]
004b992c: str.w        r3, [r7, #0xde0]
004b9930: ldrsh.w      r3, [r5, #2]
004b9934: str.w        r3, [r7, #0xde4]
004b9938: ldrsh.w      r3, [r5]
004b993c: str.w        r3, [r7, #0xdd8]
004b9940: ldrsh.w      r3, [r5, #2]
004b9944: str.w        sl, [r7, #0xce0]
004b9948: str.w        r3, [r7, #0xddc]
004b994c: ldrsh.w      r3, [r5]
004b9950: str.w        r3, [r7, #0xe6c]
004b9954: ldrsh.w      r3, [r5, #2]
004b9958: str.w        r3, [r7, #0xe70]
004b995c: ldrsh.w      r3, [r5]
004b9960: str.w        r3, [r2, #0x160]
004b9964: ldrsh.w      r3, [r5, #2]
004b9968: str.w        r3, [r2, #0x164]
004b996c: ldrsh.w      r3, [r5]
004b9970: str.w        r3, [r2, #0x170]
004b9974: ldrsh.w      r3, [r5, #2]
004b9978: str.w        r3, [r2, #0x174]
004b997c: ldrsh.w      r3, [r5]
004b9980: str.w        r3, [r2, #0x178]
004b9984: ldrsh.w      r3, [r5, #2]
004b9988: str.w        r3, [r2, #0x17c]
004b998c: b            #0x4b99ba
004b998e: mvn          r3, #0
004b9992: str.w        r3, [r7, #0xce0]
004b9996: ldr          r3, [sp, #0xc8]
004b9998: add          r2, sp, #0x28
004b999a: mov          r1, r4
004b999c: str          r3, [sp, #0x18]
004b999e: ldr          r3, [sp, #0xc0]
004b99a0: str          r7, [sp, #0x14]
004b99a2: str.w        sb, [sp, #0xc]
004b99a6: str          r3, [sp, #0x10]
004b99a8: ldr          r3, [sp, #0xb8]
004b99aa: str          r5, [sp, #4]
004b99ac: str          r3, [sp, #8]
004b99ae: ldr          r3, [sp, #0x24]
004b99b0: str          r3, [sp]
004b99b2: mov          r3, r6
004b99b4: bl           #0x4b99d8
004b99b8: mov          r8, r0
004b99ba: ldr          r3, [r6, #0x30]
004b99bc: mov          r0, r8
004b99be: str.w        r3, [r7, #0xbf4]
004b99c2: ldr          r3, [r5, #0x34]
004b99c4: str.w        r3, [r7, #0xbf8]
004b99c8: add          sp, #0x7c
004b99ca: vpop         {d8}
004b99ce: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
