004b5838: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004b583c: add.w        fp, sp, #0x1c
004b5840: vpush        {d8}
004b5844: sub          sp, #0x34
004b5846: mov          r4, r0
004b5848: strd         r2, r4, [sp, #0x18]
004b584c: mov          sl, r2
004b584e: str          r1, [sp, #0x20]
004b5850: bl           #0x4b4bf4
004b5854: str          r0, [r4]
004b5856: cbnz         r0, #0x4b5866
004b5858: mvn          r0, #0x102
004b585c: add          sp, #0x34
004b585e: vpop         {d8}
004b5862: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004b5866: ldrb.w       r3, [sl, #0x1a]
004b586a: cmp          r3, #1
004b586c: bne          #0x4b5872
004b586e: movs         r1, #1
004b5870: b            #0x4b5874
004b5872: movs         r1, #0
004b5874: bl           #0x4e523c
004b5878: str          r0, [r4, #4]
004b587a: cmp          r0, #0
004b587c: beq          #0x4b5858
004b587e: ldrh.w       r3, [sl, #0x48]
004b5882: ldrh.w       r2, [sl, #0x46]
004b5886: ldrh.w       r1, [sl, #0x44]
004b588a: ldrh.w       r0, [sl, #0x42]
004b588e: ldrh.w       r4, [sl, #0x40]
004b5892: ldrh.w       r5, [sl, #0x3e]
004b5896: ldrh.w       r6, [sl, #0x3c]
004b589a: ldrh.w       r7, [sl, #0x3a]
004b589e: ldrh.w       lr, [sl, #0x38]
004b58a2: ldrh.w       r8, [sl, #0x36]
004b58a6: ldrh.w       sb, [sl, #0x34]
004b58aa: ldrh.w       sl, [sl, #0x32]
004b58ae: vmov         s0, r3
004b58b2: ldr          r3, [sp, #0x18]
004b58b4: vmov         s1, r2
004b58b8: vmov         s2, r1
004b58bc: vmov         s3, r0
004b58c0: vmov         s4, r4
004b58c4: vmov         s5, r5
004b58c8: vmov         s12, sl
004b58cc: ldrh         r4, [r3, #0x2e]
004b58ce: vmov         s15, r6
004b58d2: ldrh         r5, [r3, #0x2a]
004b58d4: vmov         s16, r7
004b58d8: str          r4, [sp, #0x14]
004b58da: vmov         s17, lr
004b58de: ldrh         r6, [r3, #0x30]
004b58e0: vmov         s14, r8
004b58e4: ldrh         r7, [r3, #0x2c]
004b58e6: vmov         s13, sb
004b58ea: ldrb.w       lr, [r3, #0x20]
004b58ee: ldrh.w       r8, [r3, #0x18]
004b58f2: vcvt.f32.s32 s11, s0
004b58f6: ldr.w        sb, [sp, #0x1c]
004b58fa: vcvt.f32.s32 s10, s1
004b58fe: vcvt.f32.s32 s9, s2
004b5902: ldrd         r2, r3, [sb, #0x28]
004b5906: ldr.w        r1, [sb, #0x24]
004b590a: ldr.w        r0, [sb]
004b590e: vcvt.f32.s32 s8, s3
004b5912: vcvt.f32.s32 s7, s4
004b5916: vcvt.f32.s32 s6, s5
004b591a: str          r5, [sp, #0x10]
004b591c: vcvt.f32.s32 s5, s15
004b5920: str          r6, [sp, #0xc]
004b5922: vcvt.f32.s32 s4, s16
004b5926: str          r7, [sp, #8]
004b5928: vcvt.f32.s32 s3, s17
004b592c: str.w        lr, [sp, #4]
004b5930: vcvt.f32.s32 s2, s14
004b5934: str.w        r8, [sp]
004b5938: vcvt.f32.s32 s1, s13
004b593c: vcvt.f32.s32 s0, s12
004b5940: bl           #0x4e3bf0
004b5944: str.w        r0, [sb, #8]
004b5948: cmp          r0, #0
004b594a: beq          #0x4b5858
004b594c: movw         r3, #0x2030
004b5950: movt         r3, #0x5a
004b5954: ldr          r2, [pc, #0x134] ; literal 0x7370694e
004b5956: ldrsh.w      r4, [sb, #0x26]
004b595a: ldr          r3, [r3]
004b595c: ldr.w        r5, [sb, #0x2c]
004b5960: movs         r1, #0x14
004b5962: mov.w        r0, #0x200
004b5966: blx          r3
004b5968: movs         r6, #0
004b596a: cbz          r0, #0x4b5982
004b596c: movw         r3, #0xb110
004b5970: movt         r3, #0x5e
004b5974: strd         r3, r5, [r0]
004b5978: movs         r3, #1
004b597a: strb         r3, [r0, #8]
004b597c: strd         r4, r6, [r0, #0xc]
004b5980: b            #0x4b5984
004b5982: movs         r0, #0
004b5984: str.w        r0, [sb, #0xc]
004b5988: cmp          r0, #0
004b598a: beq.w        #0x4b5858
004b598e: ldr          r5, [sp, #0x20]
004b5990: ldr.w        r0, [sb, #0x2c]
004b5994: mov          r1, r5
004b5996: bl           #0x4e6288
004b599a: str.w        r0, [sb, #0x10]
004b599e: cmp          r0, #0
004b59a0: beq.w        #0x4b5858
004b59a4: add.w        r0, sb, #0x24
004b59a8: ldm          r0!, {r1, r2, r3}
004b59aa: add          r4, sp, #0x28
004b59ac: stm          r4!, {r1, r2, r3}
004b59ae: movw         r3, #0x2030
004b59b2: movt         r3, #0x5a
004b59b6: ldr          r2, [pc, #0xd4] ; literal 0x7370694e
004b59b8: movs         r1, #0x18
004b59ba: ldr          r3, [r3]
004b59bc: mov.w        r0, #0x200
004b59c0: blx          r3
004b59c2: cbz          r0, #0x4b59de
004b59c4: movw         r3, #0xb110
004b59c8: movt         r3, #0x5e
004b59cc: add          r4, sp, #0x28
004b59ce: strd         r3, r5, [r0]
004b59d2: ldm          r4!, {r1, r2, r3}
004b59d4: str          r6, [r0, #8]
004b59d6: add.w        r5, r0, #0xc
004b59da: stm          r5!, {r1, r2, r3}
004b59dc: b            #0x4b59e0
004b59de: movs         r0, #0
004b59e0: str.w        r0, [sb, #0x14]
004b59e4: cmp          r0, #0
004b59e6: beq.w        #0x4b5858
004b59ea: ldr          r5, [sp, #0x18]
004b59ec: movw         r4, #0x2030
004b59f0: movt         r4, #0x5a
004b59f4: ldr          r2, [pc, #0x94] ; literal 0x7370694e
004b59f6: ldrh         r3, [r5, #0x28]
004b59f8: ldr          r4, [r4]
004b59fa: ldrh         r6, [r5, #0x14]
004b59fc: str          r3, [sp, #0x20]
004b59fe: ldrh         r3, [r5, #0x26]
004b5a00: ldrh         r7, [r5, #0x12]
004b5a02: ldrh.w       r8, [r5, #0xe]
004b5a06: str          r3, [sp, #0x1c]
004b5a08: ldrh         r3, [r5, #0x24]
004b5a0a: ldrh.w       sl, [r5, #0xc]
004b5a0e: movs         r1, #0x58
004b5a10: str          r3, [sp, #0x18]
004b5a12: ldrh         r3, [r5, #0x22]
004b5a14: mov.w        r0, #0x200
004b5a18: str          r3, [sp, #0x24]
004b5a1a: blx          r4
004b5a1c: cbz          r0, #0x4b5a3a
004b5a1e: ldrd         r3, r4, [sp, #0x1c]
004b5a22: ldr          r2, [sp, #0x18]
004b5a24: ldr          r1, [sp, #0x24]
004b5a26: str          r4, [sp]
004b5a28: str          r6, [sp, #0x10]
004b5a2a: str          r7, [sp, #0xc]
004b5a2c: str.w        r8, [sp, #8]
004b5a30: str.w        sl, [sp, #4]
004b5a34: bl           #0x4e5ff0
004b5a38: b            #0x4b5a3c
004b5a3a: movs         r0, #0
004b5a3c: str.w        r0, [sb, #0x18]
004b5a40: cmp          r0, #0
004b5a42: beq.w        #0x4b5858
004b5a46: bl           #0x4e5168
004b5a4a: str.w        r0, [sb, #0x1c]
004b5a4e: cmp          r0, #0
004b5a50: beq.w        #0x4b5858
004b5a54: ldrh         r3, [r5, #0x16]
004b5a56: ldrh         r2, [r5, #0x10]
004b5a58: ldrh         r1, [r5, #0xe]
004b5a5a: str          r3, [sp, #4]
004b5a5c: ldrh         r3, [r5, #0x14]
004b5a5e: ldrh         r0, [r5, #0xc]
004b5a60: str          r3, [sp]
004b5a62: ldrh         r3, [r5, #0x12]
004b5a64: bl           #0x4e4e20
004b5a68: str.w        r0, [sb, #0x20]
004b5a6c: cmp          r0, #0
004b5a6e: beq.w        #0x4b5858
004b5a72: ldrsh.w      r1, [sb, #0x26]
004b5a76: ldr.w        r0, [sb, #0x10]
004b5a7a: movs         r2, #1
004b5a7c: bl           #0x4e6450
004b5a80: movs         r0, #0
004b5a82: add          sp, #0x34
004b5a84: vpop         {d8}
004b5a88: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
