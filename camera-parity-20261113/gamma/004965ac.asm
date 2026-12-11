004965ac: push.w       {r3, r4, fp, lr}
004965b0: add.w        fp, sp, #8
004965b4: ldr          r3, [r0, #0x58]
004965b6: cmp          r3, #0x19
004965b8: bls          #0x4965ce
004965ba: movs         r2, #1
004965bc: movs         r4, #0
004965be: movs         r3, #4
004965c0: str          r3, [r0, #0x50]
004965c2: strb.w       r2, [r0, #0xb1]
004965c6: strb         r4, [r0, #0x13]
004965c8: strb.w       r2, [r0, #0x38]
004965cc: b            #0x49664c
004965ce: ldr          r3, [r0, #0x50]
004965d0: movs         r4, #0
004965d2: movs         r2, #1
004965d4: cmp          r3, #1
004965d6: bne          #0x4965e2
004965d8: movs         r3, #5
004965da: str          r3, [r0, #0x48]
004965dc: movs         r3, #2
004965de: str          r3, [r0, #0x50]
004965e0: b            #0x4965e6
004965e2: cmp          r3, #2
004965e4: bne          #0x49660c
004965e6: ldrb.w       r3, [r0, #0xb0]
004965ea: cbz          r3, #0x496624
004965ec: ldrb         r3, [r0, #0x12]
004965ee: cbnz         r3, #0x496600
004965f0: strb.w       r4, [r0, #0x38]
004965f4: strb.w       r2, [r0, #0x3a]
004965f8: strb         r4, [r0, #0x10]
004965fa: strb.w       r2, [r0, #0xaf]
004965fe: strb         r2, [r0, #0x12]
00496600: ldrb.w       r3, [r0, #0xaf]
00496604: cbnz         r3, #0x49660c
00496606: strb         r4, [r0, #0x12]
00496608: strb.w       r4, [r0, #0xb0]
0049660c: ldr          r3, [r0, #0x50]
0049660e: cmp          r3, #3
00496610: bne          #0x496646
00496612: ldrb.w       r3, [r0, #0xb1]
00496616: cbnz         r3, #0x496646
00496618: ldrb.w       r3, [r1, #0xb54]
0049661c: cbz          r3, #0x496646
0049661e: movs         r3, #4
00496620: str          r3, [r0, #0x50]
00496622: b            #0x49664c
00496624: ldr          r3, [r1, #0x2c]
00496626: cbz          r3, #0x49662c
00496628: cmp          r3, #3
0049662a: bne          #0x49660c
0049662c: ldrb.w       r3, [r0, #0xb6]
00496630: cmp          r3, #0
00496632: bne          #0x49660c
00496634: movs         r2, #1
00496636: movs         r3, #3
00496638: str          r3, [r0, #0x50]
0049663a: strb.w       r2, [r0, #0xb1]
0049663e: strb         r2, [r0, #0x13]
00496640: strb.w       r2, [r0, #0x38]
00496644: b            #0x496612
00496646: ldr          r3, [r0, #0x50]
00496648: cmp          r3, #4
0049664a: bne          #0x496650
0049664c: movs         r3, #6
0049664e: str          r3, [r0, #0x48]
00496650: ldr          r3, [r0, #0x44]
00496652: cmp          r3, #2
00496654: beq          #0x496668
00496656: cmp          r3, #1
00496658: bne          #0x49666c
0049665a: ldrb.w       r3, [r1, #0xb54]
0049665e: cbz          r3, #0x496668
00496660: strb.w       r2, [r0, #0x3a]
00496664: pop.w        {r3, r4, fp, pc}
00496668: strb.w       r4, [r0, #0x3a]
0049666c: pop.w        {r3, r4, fp, pc}
