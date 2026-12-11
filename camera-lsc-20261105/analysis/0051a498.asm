0051a498: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0051a49c: add.w        fp, sp, #0x1c
0051a4a0: sub          sp, #0x24
0051a4a2: add.w        r4, r1, #0x8000
0051a4a6: ldr          r5, [r4]
0051a4a8: ldr          r4, [pc, #0x204] ; literal 0x30408
0051a4aa: mov          r6, r3
0051a4ac: mov          sl, r2
0051a4ae: cmp          r5, r4
0051a4b0: strd         r0, r2, [sp, #0xc]
0051a4b4: mov          lr, r1
0051a4b6: mov          sb, r0
0051a4b8: beq          #0x51a4ea
0051a4ba: ldr          r4, [pc, #0x1f0] ; literal 0x3030b
0051a4bc: cmp          r5, r4
0051a4be: beq          #0x51a4ea
0051a4c0: ldr          r4, [pc, #0x1e4] ; literal 0x3040f
0051a4c2: cmp          r5, r4
0051a4c4: beq          #0x51a4ea
0051a4c6: mov.w        r4, #0x10000000
0051a4ca: adds         r4, #0x18
0051a4cc: cmp          r5, r4
0051a4ce: beq          #0x51a4ea
0051a4d0: ldr          r4, [pc, #0x1d0] ; literal 0x1001001a
0051a4d2: cmp          r5, r4
0051a4d4: beq          #0x51a4ea
0051a4d6: adds         r3, r4, #1
0051a4d8: cmp          r5, r3
0051a4da: beq          #0x51a4ea
0051a4dc: ldr          r3, [pc, #0x1c0] ; literal 0x4002000a
0051a4de: cmp          r5, r3
0051a4e0: beq          #0x51a4ea
0051a4e2: cmp.w        r5, #0x60000000
0051a4e6: bne.w        #0x51a66a
0051a4ea: cmp          r6, #1
0051a4ec: bne.w        #0x51a66a
0051a4f0: ldr.w        r8, [sp, #0x48]
0051a4f4: ldr          r3, [pc, #0x1a4] ; literal 0xe79372e3
0051a4f6: addw         r1, r8, #0x235
0051a4fa: umull        r3, r2, r1, r3
0051a4fe: ldr          r3, [sp, #0x4c]
0051a500: lsrs         r7, r2, #9
0051a502: str          r7, [r3]
0051a504: ldr.w        r5, [lr, #0x20]
0051a508: ldr          r3, [pc, #0x18c] ; literal 0x210d0
0051a50a: add          r3, r5
0051a50c: add.w        r0, r3, #0x34
0051a510: ldm          r0!, {r1, r2, r3}
0051a512: add          r4, sp, #0x18
0051a514: stm          r4!, {r1, r2, r3}
0051a516: movw         r3, #0x4738
0051a51a: adds         r0, r5, r3
0051a51c: bl           #0x501aac
0051a520: mov          r6, r0
0051a522: mov          r0, r7
0051a524: mov          r1, r8
0051a526: str          r6, [sp, #8]
0051a528: cbnz         r0, #0x51a52c
0051a52a: .byte        0xf9, 0xde
0051a52c: bl           #0x401484
0051a530: ldr.w        r2, [sb, #4]
0051a534: ldr          r3, [sp, #0x48]
0051a536: mov          r5, r1
0051a538: ldr          r1, [pc, #0x158] ; literal 0x58ad80 BF Dual ISP m_FOVWidth=%d statsWidth=%d totalNoOfHoriRegions=%d, rgnWidth=%d
0051a53a: bic          r8, r0, #1
0051a53e: ldr          r0, [pc, #0x150] ; literal 0x5ee978
0051a540: str.w        r8, [sp, #4]
0051a544: str          r7, [sp]
0051a546: bl           #0x426700
0051a54a: ldr          r4, [sp, #0x1c]
0051a54c: ldr          r1, [pc, #0x13c] ; literal 0x58add0 BF Dual ISP stripeRightOffset=%d overlap=%d
0051a54e: ldr          r0, [pc, #0x138] ; literal 0x5eea48
0051a550: mov          r3, r4
0051a552: mov          r2, r6
0051a554: bl           #0x426700
0051a558: cmp          r7, #1
0051a55a: beq.w        #0x51a66a
0051a55e: ldr.w        r3, [sb, #4]
0051a562: vmov         s0, r3
0051a566: vcvt.f32.u32 s1, s0
0051a56a: vldr         s0, [sl, #0x10]
0051a56e: vmul.f32     s0, s1, s0
0051a572: vcvt.u32.f32 s0, s0
0051a576: vmov         r3, s0
0051a57a: add.w        r2, r3, r5, lsr #1
0051a57e: ldr.w        r3, [sb, #0x10]
0051a582: add          r3, r2
0051a584: adds         r3, #0x15
0051a586: movw         r2, #0xfffe
0051a58a: and.w        r5, r3, r2
0051a58e: ldr          r3, [sp, #8]
0051a590: mla          r6, r8, r7, r5
0051a594: add.w        sl, r4, r3
0051a598: cmp          r6, sl
0051a59a: it           hi
0051a59c: movhi        r6, sl
0051a59e: cmp          r6, r5
0051a5a0: bls          #0x51a5b2
0051a5a2: subs         r1, r6, r5
0051a5a4: mov          r0, r8
0051a5a6: cbnz         r0, #0x51a5aa
0051a5a8: .byte        0xf9, 0xde
0051a5aa: bl           #0x401484
0051a5ae: mov          r4, r0
0051a5b0: b            #0x51a5b4
0051a5b2: movs         r4, #0
0051a5b4: ldr          r1, [pc, #0xcc] ; literal 0x58aed8 BF Dual ISP statsEndPoint=%d noOfLeftHRegions=%d noOfRightHRegions=%d
0051a5b6: ldr          r0, [pc, #0xc8] ; literal 0x5ee9b8
0051a5b8: sub.w        sb, r7, r4
0051a5bc: mov          r3, r4
0051a5be: mov          r2, r6
0051a5c0: str.w        sb, [sp]
0051a5c4: bl           #0x426700
0051a5c8: ldr          r1, [sp, #8]
0051a5ca: mla          r3, r4, r8, r5
0051a5ce: sub.w        r2, sl, #0x14
0051a5d2: cmp          r3, r1
0051a5d4: blo          #0x51a5da
0051a5d6: cmp          r3, r2
0051a5d8: bls          #0x51a666
0051a5da: cmp.w        sb, #0
0051a5de: beq          #0x51a666
0051a5e0: ldr          r1, [sp, #0x48]
0051a5e2: adds         r7, r7, #1
0051a5e4: mov          r0, r7
0051a5e6: cbnz         r0, #0x51a5ea
0051a5e8: .byte        0xf9, 0xde
0051a5ea: bl           #0x401484
0051a5ee: ldr          r4, [sp, #0xc]
0051a5f0: bic          r8, r0, #1
0051a5f4: ldr          r3, [r4, #4]
0051a5f6: vmov         s0, r3
0051a5fa: ldr          r3, [sp, #0x10]
0051a5fc: vcvt.f32.u32 s1, s0
0051a600: vldr         s0, [r3, #0x10]
0051a604: vmul.f32     s0, s1, s0
0051a608: vcvt.u32.f32 s0, s0
0051a60c: vmov         r3, s0
0051a610: add.w        r2, r3, r1, lsr #1
0051a614: ldr          r3, [r4, #0x10]
0051a616: add          r3, r2
0051a618: adds         r3, #0x15
0051a61a: movw         r2, #0xfffe
0051a61e: and.w        r5, r3, r2
0051a622: mla          r6, r8, r7, r5
0051a626: cmp          r6, sl
0051a628: it           hi
0051a62a: movhi        r6, sl
0051a62c: cmp          r6, r5
0051a62e: bls          #0x51a640
0051a630: subs         r1, r6, r5
0051a632: mov          r0, r8
0051a634: cbnz         r0, #0x51a638
0051a636: .byte        0xf9, 0xde
0051a638: bl           #0x401484
0051a63c: mov          r4, r0
0051a63e: b            #0x51a642
0051a640: movs         r4, #0
0051a642: ldr          r1, [pc, #0x38] ; literal 0x58af20 BF Dual ISP totalNoOfHoriRegions=%d statsEndPoint=%d noOfLeftHRegions=%d noOfRightHRegions=%d
0051a644: ldr          r0, [pc, #0x30] ; literal 0x5eea08
0051a646: sub.w        sb, r7, r4
0051a64a: mov          r3, r6
0051a64c: mov          r2, r7
0051a64e: str.w        sb, [sp, #4]
0051a652: str          r4, [sp]
0051a654: bl           #0x426700
0051a658: ldr          r1, [pc, #0x18] ; literal 0x58ae60 BF Dual ISP rgnHOffset=%d rgnWidth=%d
0051a65a: ldr          r0, [pc, #0x14] ; literal 0x5eea18
0051a65c: mov          r3, r8
0051a65e: mov          r2, r5
0051a660: bl           #0x426700
0051a664: b            #0x51a5c8
0051a666: ldr          r3, [sp, #0x4c]
0051a668: str          r7, [r3]
0051a66a: add          sp, #0x24
0051a66c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
