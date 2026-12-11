004977b8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004977bc: add.w        fp, sp, #0x1c
004977c0: vpush        {d8}
004977c4: sub          sp, #0xcc
004977c6: strd         r2, r3, [sp, #0x3c]
004977ca: movw         r3, #0x1be6
004977ce: adds         r6, r3, #6
004977d0: ldrh         r4, [r0, r6]
004977d2: ldrh.w       sb, [r0, r3]
004977d6: movw         sl, #0x1be8
004977da: ldrh.w       r7, [r0, sl]
004977de: movw         r8, #0x1bea
004977e2: ldrh.w       r5, [r0, r8]
004977e6: str          r0, [sp, #0x28]
004977e8: addw         r0, r0, #0x414
004977ec: str          r1, [sp, #0x44]
004977ee: bl           #0x496b24
004977f2: ldr          r0, [sp, #0x28]
004977f4: movw         lr, #0x1be6
004977f8: strh.w       sb, [r0, lr]
004977fc: mov          sb, r0
004977fe: strh.w       r7, [r0, sl]
00497802: strh.w       r5, [r0, r8]
00497806: strh         r4, [r0, r6]
00497808: add          r0, sp, #0x58
0049780a: bl           #0x496768
0049780e: ldr          r4, [sp, #0x44]
00497810: mov          r0, sb
00497812: mov          r1, r4
00497814: bl           #0x4995c8
00497818: ldr          r1, [sp, #0xf8]
0049781a: ldr.w        r2, [sb, #0x408]
0049781e: ldrb         r3, [r1]
00497820: cmp          r3, #0
00497822: ldr.w        r3, [r4, #0x140]
00497826: it           ne
00497828: movne        r6, #0
0049782a: it           eq
0049782c: moveq        r6, #1
0049782e: adds         r5, r2, r3
00497830: ldr          r3, [r1, #4]
00497832: movs         r2, #0
00497834: movs         r0, #0
00497836: movs         r1, #0
00497838: cbz          r3, #0x49783e
0049783a: cmp          r3, #5
0049783c: bne          #0x497842
0049783e: movs         r1, #2
00497840: movs         r0, #0x14
00497842: ldrb.w       r3, [r4, #0x13c]
00497846: movs         r7, #0
00497848: cbz          r3, #0x497850
0049784a: str.w        r7, [sb, #0x410]
0049784e: b            #0x497858
00497850: ldr.w        r3, [sb, #0x410]
00497854: cmp          r3, #8
00497856: bhs          #0x49785a
00497858: movs         r2, #1
0049785a: cmp          r5, r1
0049785c: it           lo
0049785e: movlo        r2, #0
00497860: cmp          r5, r0
00497862: bhs          #0x49786c
00497864: cmp          r2, #0
00497866: it           eq
00497868: moveq        r2, #1
0049786a: beq          #0x49786e
0049786c: movs         r2, #0
0049786e: ldr.w        r3, [sb, #0x40c]
00497872: cmp          r3, #5
00497874: blo          #0x497892
00497876: cbz          r2, #0x497892
00497878: movs         r3, #1
0049787a: strb.w       r3, [sb, #0x78]
0049787e: ldr.w        r3, [sb, #0x408]
00497882: adds         r3, r3, #1
00497884: str.w        r3, [sb, #0x408]
00497888: add          sp, #0xcc
0049788a: vpop         {d8}
0049788e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00497892: ldr          r5, [sp, #0x3c]
00497894: strb.w       r7, [sb, #0x78]
00497898: str.w        r7, [sb, #0x408]
0049789c: ldr          r2, [r5]
0049789e: cmp          r2, #6
004978a0: bhi          #0x4978c6
004978a2: tbb          [pc, r2]
004978a6: lsls         r0, r2, #0x10
004978a8: lsrs         r6, r0, #0x20
004978aa: lsrs         r2, r1, #0x10
004978ac: lsrs         r6, r1, #0x18
004978ae: movs         r3, #1
004978b0: b            #0x4978c8
004978b2: movs         r3, #2
004978b4: b            #0x4978c8
004978b6: movs         r3, #3
004978b8: b            #0x4978c8
004978ba: movs         r3, #4
004978bc: b            #0x4978c8
004978be: movs         r3, #5
004978c0: b            #0x4978c8
004978c2: movs         r3, #6
004978c4: b            #0x4978c8
004978c6: movs         r3, #0
004978c8: str.w        r3, [sb, #0x7c]
004978cc: ldr          r7, [r5, #4]
004978ce: mov          r0, sb
004978d0: bl           #0x499718
004978d4: ldrd         r2, r1, [r5, #8]
004978d8: mov          r0, sb
004978da: bl           #0x499478
004978de: ldr          r3, [sp, #0x40]
004978e0: vldr         s16, [pc, #0x1c0]
004978e4: ldr          r3, [r3]
004978e6: cmp          r3, #0
004978e8: bgt          #0x4978fa
004978ea: ldrsb.w      r3, [sb, #0x368]
004978ee: cmp          r3, #1
004978f0: blt          #0x49790a
004978f2: ldr.w        r3, [sb, #0x364]
004978f6: cbz          r3, #0x49790a
004978f8: ldrh         r3, [r3]
004978fa: vmov         s0, r3
004978fe: vldr         s1, [pc, #0x1a0]
00497902: vcvt.f32.s32 s0, s0
00497906: vmul.f32     s16, s0, s1
0049790a: cmp          r6, #0
0049790c: bne.w        #0x497a16
00497910: ldrb.w       r3, [r4, #0x12c]
00497914: cmp          r3, #1
00497916: bne          #0x497a16
00497918: ldr.w        r3, [r4, #0x138]
0049791c: cmp          r3, #0
0049791e: beq          #0x497a16
00497920: ldrh.w       r3, [r4, #0x130]
00497924: cmp          r3, #0
00497926: beq          #0x497a16
00497928: ldrh.w       r2, [r4, #0x132]
0049792c: cmp          r2, #0
0049792e: beq          #0x497a16
00497930: ldrh.w       r0, [r4, #0x134]
00497934: cmp          r0, #0
00497936: beq          #0x497a16
00497938: movs         r1, #0
0049793a: strd         r1, r1, [sp, #0x30]
0049793e: str          r1, [sp, #0x38]
00497940: subs         r1, r2, r3
00497942: cbnz         r0, #0x497946
00497944: .byte        0xf9, 0xde
00497946: bl           #0x4015ec
0049794a: adds         r5, r0, #1
0049794c: mov          r1, r5
0049794e: add          r0, sp, #0x30
00497950: bl           #0x4aa764
00497954: cmp          r0, #0
00497956: bne          #0x497a04
00497958: vldr         s1, [pc, #0x140]
0049795c: cmp          r5, #0
0049795e: ble          #0x49797e
00497960: ldr.w        r3, [r4, #0x138]
00497964: mov          r2, r5
00497966: vldr         s0, [r3]
0049796a: vcmpe.f32    s0, s1
0049796e: vmrs         apsr_nzcv, fpscr
00497972: ble          #0x497978
00497974: vmov.f32     s1, s0
00497978: adds         r3, r3, #4
0049797a: subs         r2, r2, #1
0049797c: bne          #0x497966
0049797e: vldr         s0, [pc, #0x118]
00497982: movs         r2, #0
00497984: cmp          r5, #0
00497986: vdiv.f32     s3, s0, s1
0049798a: ble          #0x4979b8
0049798c: ldr          r1, [sp, #0x38]
0049798e: vldr         s2, [pc, #0x104]
00497992: ldr.w        r3, [r4, #0x138]
00497996: vmov.f32     s1, s2
0049799a: add.w        r3, r3, r2, lsl #2
0049799e: adds         r2, r2, #1
004979a0: vldr         s0, [r3]
004979a4: cmp          r2, r5
004979a6: vmla.f32     s1, s0, s3
004979aa: vcvt.u32.f32 s0, s1
004979ae: vmov         r3, s0
004979b2: strh         r3, [r1], #2
004979b6: blt          #0x497992
004979b8: ldrh.w       r3, [r4, #0x130]
004979bc: ldr          r1, [sp, #0x100]
004979be: ldr          r0, [sp, #0xfc]
004979c0: strh.w       r3, [sp, #0x30]
004979c4: ldrh.w       r3, [r4, #0x132]
004979c8: add          r2, sp, #0x30
004979ca: strh.w       r3, [sp, #0x32]
004979ce: ldrh.w       r3, [r4, #0x134]
004979d2: strh.w       r3, [sp, #0x34]
004979d6: add          r3, sp, #0x40
004979d8: str          r3, [sp, #0x1c]
004979da: add          r3, sp, #0x3c
004979dc: str          r3, [sp, #0x18]
004979de: add          r3, sp, #0x44
004979e0: str          r3, [sp, #0x14]
004979e2: add          r3, sp, #0x28
004979e4: str          r3, [sp, #0x10]
004979e6: add          r3, sp, #0x48
004979e8: str          r3, [sp, #0xc]
004979ea: add          r3, sp, #0x50
004979ec: str          r3, [sp, #8]
004979ee: add          r3, sp, #0x54
004979f0: str          r3, [sp, #4]
004979f2: add          r3, sp, #0x4c
004979f4: str          r3, [sp]
004979f6: add.w        r3, sb, #0x2e0
004979fa: bl           #0x498d3c
004979fe: movs         r3, #1
00497a00: strb.w       r3, [sb, #0x18e]
00497a04: ldr          r0, [sp, #0x38]
00497a06: cbz          r0, #0x497a16
00497a08: movw         r3, #0x2148
00497a0c: movt         r3, #0x5a
00497a10: ldr          r1, [pc, #0x7c]
00497a12: ldr          r3, [r3]
00497a14: blx          r3
00497a16: ldr          r3, [sp, #0x104]
00497a18: ldr.w        r0, [sb, #0x7c]
00497a1c: mov          r2, r6
00497a1e: str          r3, [sp, #0x20]
00497a20: addw         r3, sb, #0x414
00497a24: str          r3, [sp, #0x1c]
00497a26: add.w        r3, sb, #0x3dc
00497a2a: str          r3, [sp, #0x18]
00497a2c: add.w        r3, sb, #0x2e0
00497a30: str          r3, [sp, #0x14]
00497a32: add.w        r3, sb, #0x2c0
00497a36: str          r3, [sp, #0x10]
00497a38: add.w        r3, sb, #0x1c8
00497a3c: str          r3, [sp, #0xc]
00497a3e: add.w        r3, sb, #0x120
00497a42: str          r3, [sp, #8]
00497a44: add          r3, sp, #0x58
00497a46: str          r3, [sp, #4]
00497a48: add.w        r3, sb, #0xd0
00497a4c: str          r3, [sp]
00497a4e: add.w        r3, sb, #0x80
00497a52: vmov.f32     s0, s16
00497a56: mov          r1, r7
00497a58: bl           #0x4b9570
00497a5c: cbnz         r0, #0x497a7a
00497a5e: ldr.w        r3, [sb, #0x410]
00497a62: mov          r0, sb
00497a64: adds         r3, r3, #1
00497a66: str.w        r3, [sb, #0x410]
00497a6a: ldr.w        r3, [sb, #0x40c]
00497a6e: adds         r3, r3, #1
00497a70: add          r1, sp, #0x58
00497a72: str.w        r3, [sb, #0x40c]
00497a76: bl           #0x499524
00497a7a: cmp          r6, #1
00497a7c: bne          #0x497a86
00497a7e: ldr.w        r3, [sb, #0xb8]
00497a82: str.w        r3, [sb, #0xc8]
00497a86: add          sp, #0xcc
00497a88: vpop         {d8}
00497a8c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
