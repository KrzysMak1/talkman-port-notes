004995c8: push.w       {fp, lr}
004995cc: mov          fp, sp
004995ce: ldr          r3, [r1]
004995d0: str.w        r3, [r0, #0x94]
004995d4: ldr          r3, [r1, #4]
004995d6: str.w        r3, [r0, #0x98]
004995da: ldr          r3, [r1, #8]
004995dc: str.w        r3, [r0, #0x9c]
004995e0: ldrb.w       r3, [r1, #0x54]
004995e4: cbz          r3, #0x4995f2
004995e6: ldr          r3, [r1, #0x50]
004995e8: str.w        r3, [r0, #0xb0]
004995ec: ldrb.w       r3, [r1, #0x54]
004995f0: b            #0x4995fc
004995f2: ldr          r3, [r1, #0x60]
004995f4: str.w        r3, [r0, #0xb0]
004995f8: ldrb.w       r3, [r1, #0x64]
004995fc: strb.w       r3, [r0, #0xb4]
00499600: ldr          r3, [r1, #0x20]
00499602: str.w        r3, [r0, #0x80]
00499606: ldr          r3, [r1, #0x24]
00499608: str.w        r3, [r0, #0x84]
0049960c: ldr          r3, [r1, #0x28]
0049960e: str.w        r3, [r0, #0x88]
00499612: ldr          r3, [r1, #0x48]
00499614: str.w        r3, [r0, #0x8c]
00499618: ldrh.w       r3, [r1, #0x6e]
0049961c: strh.w       r3, [r0, #0x90]
00499620: ldrh.w       r3, [r1, #0x70]
00499624: strh.w       r3, [r0, #0x92]
00499628: ldr.w        r3, [r1, #0x8c]
0049962c: strh.w       r3, [r0, #0xc0]
00499630: ldr.w        r3, [r1, #0x90]
00499634: strh.w       r3, [r0, #0xc2]
00499638: ldr.w        r3, [r1, #0x88]
0049963c: str.w        r3, [r0, #0xbc]
00499640: ldr.w        r3, [r1, #0x8c]
00499644: vmov         s0, r3
00499648: ldr.w        r3, [r1, #0x88]
0049964c: vcvt.f64.u32 d1, s0
00499650: vldr         d0, [pc, #0xbc] ; 0x0 f32=0.0
00499654: vmul.f64     d1, d1, d0
00499658: vmov         s0, r3
0049965c: vcvt.f64.u32 d0, s0
00499660: vmul.f64     d0, d1, d0
00499664: vcvt.s32.f64 s0, d0
00499668: vmov         r3, s0
0049966c: str.w        r3, [r0, #0xb8]
00499670: ldrb.w       r3, [r1, #0x12c]
00499674: strb.w       r3, [r0, #0xcc]
00499678: ldr.w        r3, [r1, #0x98]
0049967c: str.w        r3, [r0, #0xe4]
00499680: ldr.w        r3, [r1, #0x9c]
00499684: str.w        r3, [r0, #0xe8]
00499688: ldr.w        r3, [r1, #0xa0]
0049968c: str.w        r3, [r0, #0xec]
00499690: ldr.w        r3, [r1, #0xb8]
00499694: str.w        r3, [r0, #0xd0]
00499698: ldr.w        r3, [r1, #0xbc]
0049969c: str.w        r3, [r0, #0xd4]
004996a0: ldr.w        r3, [r1, #0xc0]
004996a4: str.w        r3, [r0, #0xd8]
004996a8: ldr.w        r3, [r1, #0xe0]
004996ac: str.w        r3, [r0, #0xdc]
004996b0: ldrh.w       r3, [r1, #0x106]
004996b4: strh.w       r3, [r0, #0xe0]
004996b8: ldrh.w       r3, [r1, #0x108]
004996bc: strh.w       r3, [r0, #0xe2]
004996c0: ldr.w        r3, [r1, #0x124]
004996c4: strh.w       r3, [r0, #0x110]
004996c8: ldr.w        r3, [r1, #0x128]
004996cc: strh.w       r3, [r0, #0x112]
004996d0: ldr.w        r3, [r1, #0x120]
004996d4: str.w        r3, [r0, #0x10c]
004996d8: ldr.w        r3, [r1, #0x124]
004996dc: vmov         s0, r3
004996e0: ldr.w        r3, [r1, #0x120]
004996e4: vcvt.f32.u32 s1, s0
004996e8: vldr         s0, [pc, #0x20] ; 0x3b800000 f32=0.00390625
004996ec: vmul.f32     s1, s1, s0
004996f0: vmov         s0, r3
004996f4: vcvt.f32.u32 s0, s0
004996f8: vmul.f32     s0, s1, s0
004996fc: vcvt.s32.f32 s0, s0
00499700: vmov         r3, s0
00499704: str.w        r3, [r0, #0x108]
00499708: pop.w        {fp, pc}
