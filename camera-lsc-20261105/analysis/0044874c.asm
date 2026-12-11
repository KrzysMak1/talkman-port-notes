0044874c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00448750: add.w        fp, sp, #0x1c
00448754: vpush        {d8, d9, d10}
00448758: sub          sp, #0xc
0044875a: mov          r5, r0
0044875c: ldr          r3, [r5, #0x14]
0044875e: cbnz         r3, #0x44876c
00448760: ldr          r0, [pc, #0x324] ; literal 0xfffffefe
00448762: add          sp, #0xc
00448764: vpop         {d8, d9, d10}
00448768: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0044876c: ldr.w        r3, [r5, #0x348]
00448770: movw         r1, #0x8078
00448774: movt         r1, #0x57
00448778: add          r2, sp, #4
0044877a: mov          r0, r3
0044877c: ldr          r3, [r3]
0044877e: ldr          r3, [r3, #0x14]
00448780: blx          r3
00448782: cmp          r0, #0
00448784: bne          #0x448762
00448786: ldr          r3, [r5, #0x14]
00448788: ldr          r4, [sp, #4]
0044878a: ldr          r3, [r3, #4]
0044878c: ldr          r3, [r3, #0x18]
0044878e: mov          r0, r3
00448790: ldr          r3, [r3]
00448792: ldr          r3, [r3, #4]
00448794: blx          r3
00448796: ldrd         r6, r3, [r0, #4]
0044879a: ldr.w        sl, [r0]
0044879e: ldr.w        r8, [r0, #0xc]
004487a2: vldr         s16, [r0, #0x14]
004487a6: vldr         s17, [r0, #0x18]
004487aa: vldr         s18, [r0, #0x1c]
004487ae: vldr         s19, [r0, #0x20]
004487b2: vldr         s20, [r0, #0x28]
004487b6: movs         r7, #0
004487b8: str          r3, [sp]
004487ba: cmp          r6, #0
004487bc: mov.w        sb, #0
004487c0: beq.w        #0x4488cc
004487c4: mov          r5, sl
004487c6: ldr.w        r3, [sl, #0x14]
004487ca: cmp          r3, #1
004487cc: bne          #0x44885a
004487ce: cmp.w        sb, #0
004487d2: bne          #0x44885a
004487d4: ldr          r3, [r4]
004487d6: vldr         s0, [r5, #8]
004487da: movw         r1, #0x8f60
004487de: movt         r1, #0x57
004487e2: ldr          r2, [r3, #0x24]
004487e4: mov          r0, r4
004487e6: blx          r2
004487e8: ldr          r3, [r4]
004487ea: vldr         s0, [r5, #4]
004487ee: movw         r1, #0x8f74
004487f2: movt         r1, #0x57
004487f6: ldr          r2, [r3, #0x24]
004487f8: mov          r0, r4
004487fa: blx          r2
004487fc: ldr          r3, [r4]
004487fe: vldr         s0, [r5, #0xc]
00448802: movw         r1, #0x8f88
00448806: movt         r1, #0x57
0044880a: ldr          r2, [r3, #0x24]
0044880c: mov          r0, r4
0044880e: blx          r2
00448810: ldr          r3, [r4]
00448812: vldr         s0, [r5, #0x10]
00448816: movw         r1, #0x8fa0
0044881a: movt         r1, #0x57
0044881e: ldr          r2, [r3, #0x24]
00448820: mov          r0, r4
00448822: blx          r2
00448824: ldr          r3, [r4]
00448826: vldr         s0, [r5, #0x18]
0044882a: movw         r1, #0x8fb8
0044882e: movt         r1, #0x57
00448832: ldr          r2, [r3, #0x24]
00448834: mov          r0, r4
00448836: blx          r2
00448838: vldr         s1, [r5, #0x10]
0044883c: vldr         s0, [r5, #0xc]
00448840: ldr          r3, [r4]
00448842: movw         r1, #0x8fd4
00448846: movt         r1, #0x57
0044884a: mov          r0, r4
0044884c: ldr          r2, [r3, #0x24]
0044884e: vmul.f32     s0, s1, s0
00448852: blx          r2
00448854: mov.w        sb, #1
00448858: b            #0x4488c4
0044885a: cbnz         r3, #0x4488c4
0044885c: cbnz         r7, #0x4488c4
0044885e: ldr          r3, [r4]
00448860: vldr         s0, [r5, #8]
00448864: movw         r1, #0x8fec
00448868: movt         r1, #0x57
0044886c: ldr          r2, [r3, #0x24]
0044886e: mov          r0, r4
00448870: blx          r2
00448872: ldr          r3, [r4]
00448874: vldr         s0, [r5, #4]
00448878: movw         r1, #0x8ffc
0044887c: movt         r1, #0x57
00448880: ldr          r2, [r3, #0x24]
00448882: mov          r0, r4
00448884: blx          r2
00448886: ldr          r3, [r4]
00448888: vldr         s0, [r5, #0xc]
0044888c: movw         r1, #0x900c
00448890: movt         r1, #0x57
00448894: ldr          r2, [r3, #0x24]
00448896: mov          r0, r4
00448898: blx          r2
0044889a: ldr          r3, [r4]
0044889c: vldr         s0, [r5, #0x10]
004488a0: movw         r1, #0x9020
004488a4: movt         r1, #0x57
004488a8: ldr          r3, [r3, #0x24]
004488aa: mov          r0, r4
004488ac: blx          r3
004488ae: ldr          r3, [r4]
004488b0: vldr         s0, [r5, #0x18]
004488b4: movw         r1, #0x9034
004488b8: movt         r1, #0x57
004488bc: ldr          r3, [r3, #0x24]
004488be: mov          r0, r4
004488c0: blx          r3
004488c2: movs         r7, #1
004488c4: adds         r5, #0x1c
004488c6: subs         r6, r6, #1
004488c8: bne.w        #0x4487c6
004488cc: ldr          r3, [r4]
004488ce: movw         r1, #0x904c
004488d2: movt         r1, #0x57
004488d6: mov          r2, r7
004488d8: ldr          r3, [r3, #0xc]
004488da: mov          r0, r4
004488dc: blx          r3
004488de: ldr          r3, [r4]
004488e0: movw         r1, #0x905c
004488e4: movt         r1, #0x57
004488e8: mov          r2, sb
004488ea: ldr          r3, [r3, #0xc]
004488ec: mov          r0, r4
004488ee: blx          r3
004488f0: movs         r7, #0
004488f2: movs         r6, #0
004488f4: cmp.w        r8, #0
004488f8: beq          #0x4489e2
004488fa: ldr          r3, [sp]
004488fc: mov          r5, r3
004488fe: ldr          r3, [r3, #0x14]
00448900: cmp          r3, #1
00448902: bne          #0x44896e
00448904: cbnz         r7, #0x44896e
00448906: ldr          r3, [r4]
00448908: vldr         s0, [r5, #8]
0044890c: movw         r1, #0x9070
00448910: movt         r1, #0x57
00448914: ldr          r2, [r3, #0x24]
00448916: mov          r0, r4
00448918: blx          r2
0044891a: ldr          r3, [r4]
0044891c: vldr         s0, [r5, #4]
00448920: movw         r1, #0x9084
00448924: movt         r1, #0x57
00448928: ldr          r2, [r3, #0x24]
0044892a: mov          r0, r4
0044892c: blx          r2
0044892e: ldr          r3, [r4]
00448930: vldr         s0, [r5, #0xc]
00448934: movw         r1, #0x9098
00448938: movt         r1, #0x57
0044893c: ldr          r2, [r3, #0x24]
0044893e: mov          r0, r4
00448940: blx          r2
00448942: ldr          r3, [r4]
00448944: vldr         s0, [r5, #0x10]
00448948: movw         r1, #0x90b0
0044894c: movt         r1, #0x57
00448950: ldr          r2, [r3, #0x24]
00448952: mov          r0, r4
00448954: blx          r2
00448956: ldr          r3, [r4]
00448958: vldr         s0, [r5, #0x18]
0044895c: movw         r1, #0x90c8
00448960: movt         r1, #0x57
00448964: ldr          r2, [r3, #0x24]
00448966: mov          r0, r4
00448968: blx          r2
0044896a: movs         r7, #1
0044896c: b            #0x4489d8
0044896e: cbnz         r3, #0x4489d8
00448970: cbnz         r6, #0x4489d8
00448972: ldr          r3, [r4]
00448974: vldr         s0, [r5, #8]
00448978: movw         r1, #0x90e4
0044897c: movt         r1, #0x57
00448980: ldr          r2, [r3, #0x24]
00448982: mov          r0, r4
00448984: blx          r2
00448986: ldr          r3, [r4]
00448988: vldr         s0, [r5, #4]
0044898c: movw         r1, #0x90f4
00448990: movt         r1, #0x57
00448994: ldr          r2, [r3, #0x24]
00448996: mov          r0, r4
00448998: blx          r2
0044899a: ldr          r3, [r4]
0044899c: vldr         s0, [r5, #0xc]
004489a0: movw         r1, #0x9104
004489a4: movt         r1, #0x57
004489a8: ldr          r2, [r3, #0x24]
004489aa: mov          r0, r4
004489ac: blx          r2
004489ae: ldr          r3, [r4]
004489b0: vldr         s0, [r5, #0x10]
004489b4: movw         r1, #0x9118
004489b8: movt         r1, #0x57
004489bc: ldr          r3, [r3, #0x24]
004489be: mov          r0, r4
004489c0: blx          r3
004489c2: ldr          r3, [r4]
004489c4: vldr         s0, [r5, #0x18]
004489c8: movw         r1, #0x912c
004489cc: movt         r1, #0x57
004489d0: ldr          r3, [r3, #0x24]
004489d2: mov          r0, r4
004489d4: blx          r3
004489d6: movs         r6, #1
004489d8: ldr          r3, [sp]
004489da: adds         r5, #0x1c
004489dc: subs.w       r8, r8, #1
004489e0: bne          #0x4488fe
004489e2: ldr          r3, [r4]
004489e4: movw         r1, #0x9144
004489e8: movt         r1, #0x57
004489ec: mov          r2, r6
004489ee: ldr          r3, [r3, #0xc]
004489f0: mov          r0, r4
004489f2: blx          r3
004489f4: ldr          r3, [r4]
004489f6: movw         r1, #0x9154
004489fa: movt         r1, #0x57
004489fe: mov          r2, r7
00448a00: ldr          r3, [r3, #0xc]
00448a02: mov          r0, r4
00448a04: blx          r3
00448a06: ldr          r3, [r4]
00448a08: movw         r1, #0x9168
00448a0c: movt         r1, #0x57
00448a10: vmov.f32     s0, s17
00448a14: ldr          r3, [r3, #0x24]
00448a16: mov          r0, r4
00448a18: blx          r3
00448a1a: ldr          r3, [r4]
00448a1c: movw         r1, #0x9178
00448a20: movt         r1, #0x57
00448a24: vmov.f32     s0, s16
00448a28: ldr          r3, [r3, #0x24]
00448a2a: mov          r0, r4
00448a2c: blx          r3
00448a2e: ldr          r3, [r4]
00448a30: movw         r1, #0x9188
00448a34: movt         r1, #0x57
00448a38: vmov.f32     s0, s18
00448a3c: ldr          r3, [r3, #0x24]
00448a3e: mov          r0, r4
00448a40: blx          r3
00448a42: ldr          r3, [r4]
00448a44: movw         r1, #0x9198
00448a48: movt         r1, #0x57
00448a4c: vmov.f32     s0, s19
00448a50: ldr          r3, [r3, #0x24]
00448a52: mov          r0, r4
00448a54: blx          r3
00448a56: ldr          r3, [r4]
00448a58: movw         r1, #0x91ac
00448a5c: movt         r1, #0x57
00448a60: vmov.f32     s0, s20
00448a64: ldr          r3, [r3, #0x24]
00448a66: mov          r0, r4
00448a68: blx          r3
00448a6a: ldr          r3, [r4]
00448a6c: movw         r1, #0x91c0
00448a70: movt         r1, #0x57
00448a74: movs         r2, #1
00448a76: ldr          r3, [r3, #0xc]
00448a78: mov          r0, r4
00448a7a: blx          r3
00448a7c: movs         r0, #0
00448a7e: add          sp, #0xc
00448a80: vpop         {d8, d9, d10}
00448a84: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
