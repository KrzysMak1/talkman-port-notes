004d5910: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004d5914: add.w        fp, sp, #0x28
004d5918: mov          r2, r1
004d591a: str          r2, [sp, #8]
004d591c: cmp          r2, #0
004d591e: vmov.f32     s12, s0
004d5922: mov          sb, r0
004d5924: beq.w        #0x4d5ba4
004d5928: ldrb         r3, [r2, #0x14]
004d592a: cmp          r3, #0
004d592c: beq.w        #0x4d5b9e
004d5930: ldrd         r0, r7, [r2, #0x2c]
004d5934: ldr          r5, [r2, #0x10]
004d5936: ldr.w        r2, [sb, #0xfc]
004d593a: ldr.w        r3, [sb, #0x11c]
004d593e: ldrd         lr, r8, [r1, #0x34]
004d5942: ldr.w        sl, [r1, #0xc]
004d5946: cmp          r2, r3
004d5948: strd         r5, r0, [sp]
004d594c: bne          #0x4d5962
004d594e: ldr.w        r4, [sb, #0x100]
004d5952: ldr.w        r3, [sb, #0x120]
004d5956: cmp          r4, r3
004d5958: bne          #0x4d5962
004d595a: cmp          r2, #0
004d595c: blt          #0x4d5962
004d595e: cmp          r4, #0
004d5960: bge          #0x4d5a44
004d5962: ldr.w        r3, [sb, #0x118]
004d5966: movs         r0, #0
004d5968: lsrs         r1, r3, #1
004d596a: ldr.w        r3, [sb, #0x114]
004d596e: lsrs         r2, r3, #1
004d5970: mul          r3, r1, r1
004d5974: cmp          r5, #0
004d5976: mla          r3, r2, r2, r3
004d597a: vmov         s0, r3
004d597e: vcvt.f32.u32 s0, s0
004d5982: vsqrt.f32    s8, s0
004d5986: ble          #0x4d5a32
004d5988: ldr          r3, [sp]
004d598a: sub.w        r5, sl, #1
004d598e: subs         r3, r3, #1
004d5990: vmov         s0, r5
004d5994: vmov         s1, r3
004d5998: ldr          r3, [sp]
004d599a: vcvt.f32.s32 s7, s0
004d599e: vcvt.f32.s32 s9, s1
004d59a2: movs         r4, #0
004d59a4: movs         r1, #0
004d59a6: cmp.w        sl, #0
004d59aa: ble          #0x4d5a26
004d59ac: vmov         s0, r0
004d59b0: mov          r6, r4
004d59b2: vcvt.f32.s32 s0, s0
004d59b6: vdiv.f32     s6, s0, s9
004d59ba: ldrd         r2, r3, [sb, #0x11c]
004d59be: cmp          r5, #0
004d59c0: vmov         s0, r2
004d59c4: vmov         s1, r3
004d59c8: vcvt.f32.u32 s5, s0
004d59cc: vcvt.f32.u32 s4, s1
004d59d0: ble          #0x4d59e6
004d59d2: vmov         s0, r1
004d59d6: vmul.f32     s4, s6, s4
004d59da: vcvt.f32.s32 s0, s0
004d59de: vdiv.f32     s0, s0, s7
004d59e2: vmul.f32     s5, s0, s5
004d59e6: lsrs         r3, r3, #1
004d59e8: lsrs         r2, r2, #1
004d59ea: vmov         s0, r3
004d59ee: vmov         s1, r2
004d59f2: vcvt.f32.u32 s2, s0
004d59f6: vcvt.f32.u32 s3, s1
004d59fa: vsub.f32     s4, s4, s2
004d59fe: ldr.w        r3, [sb, #0xf8]
004d5a02: adds         r2, r6, r3
004d5a04: vsub.f32     s0, s5, s3
004d5a08: vmul.f32     s1, s4, s4
004d5a0c: adds         r1, r1, #1
004d5a0e: adds         r6, r6, #4
004d5a10: vmla.f32     s1, s0, s0
004d5a14: cmp          r1, sl
004d5a16: vsqrt.f32    s0, s1
004d5a1a: vdiv.f32     s1, s0, s8
004d5a1e: vstr         s1, [r2]
004d5a22: blt          #0x4d59ba
004d5a24: ldr          r3, [sp]
004d5a26: adds         r0, r0, #1
004d5a28: cmp          r0, r3
004d5a2a: add.w        r4, r4, sl, lsl #2
004d5a2e: blt          #0x4d59a4
004d5a30: ldr          r5, [sp]
004d5a32: ldr.w        r3, [sb, #0x11c]
004d5a36: ldr          r0, [sp, #4]
004d5a38: str.w        r3, [sb, #0xfc]
004d5a3c: ldr.w        r3, [sb, #0x120]
004d5a40: str.w        r3, [sb, #0x100]
004d5a44: vldr         s5, [pc, #0x164]
004d5a48: cmp          r5, #0
004d5a4a: vmov.f32     s9, s5
004d5a4e: ble.w        #0x4d5b98
004d5a52: movs         r6, #0
004d5a54: subs         r7, r7, r0
004d5a56: vsub.f32     s11, s5, s12
004d5a5a: sub.w        lr, lr, r0
004d5a5e: sub.w        r8, r8, r0
004d5a62: cmp.w        sl, #0
004d5a66: ble.w        #0x4d5b8c
004d5a6a: mov          r1, r6
004d5a6c: adds         r2, r6, r0
004d5a6e: mov          r5, sl
004d5a70: ldr.w        r3, [sb, #0xf8]
004d5a74: adds         r4, r7, r2
004d5a76: vldr         s4, [r2]
004d5a7a: add          r3, r1
004d5a7c: vldr         s10, [r4]
004d5a80: vldr         s1, [r3]
004d5a84: add.w        r0, lr, r2
004d5a88: add.w        r3, r8, r2
004d5a8c: vdiv.f32     s6, s5, s10
004d5a90: vmul.f32     s0, s1, s1
004d5a94: vdiv.f32     s8, s5, s4
004d5a98: vmul.f32     s0, s0, s1
004d5a9c: vldr         s2, [r0]
004d5aa0: vldr         s3, [r3]
004d5aa4: vmov.f32     s9, s12
004d5aa8: vcmpe.f32    s6, s8
004d5aac: vsub.f32     s1, s5, s0
004d5ab0: vdiv.f32     s7, s5, s2
004d5ab4: vmla.f32     s9, s1, s11
004d5ab8: vdiv.f32     s4, s5, s3
004d5abc: vmrs         apsr_nzcv, fpscr
004d5ac0: blt          #0x4d5ac8
004d5ac2: vmov.f32     s1, s6
004d5ac6: b            #0x4d5acc
004d5ac8: vmov.f32     s1, s8
004d5acc: vcmpe.f32    s7, s4
004d5ad0: vmrs         apsr_nzcv, fpscr
004d5ad4: blt          #0x4d5adc
004d5ad6: vmov.f32     s0, s7
004d5ada: b            #0x4d5ae0
004d5adc: vmov.f32     s0, s4
004d5ae0: vcmpe.f32    s1, s0
004d5ae4: vmrs         apsr_nzcv, fpscr
004d5ae8: blt          #0x4d5afa
004d5aea: vcmpe.f32    s6, s8
004d5aee: vmrs         apsr_nzcv, fpscr
004d5af2: bge          #0x4d5b0c
004d5af4: vmov.f32     s6, s8
004d5af8: b            #0x4d5b0c
004d5afa: vcmpe.f32    s7, s4
004d5afe: vmrs         apsr_nzcv, fpscr
004d5b02: bge          #0x4d5b08
004d5b04: vmov.f32     s7, s4
004d5b08: vmov.f32     s6, s7
004d5b0c: vcmpe.f32    s9, s6
004d5b10: vmrs         apsr_nzcv, fpscr
004d5b14: bge          #0x4d5b1a
004d5b16: vmov.f32     s9, s6
004d5b1a: vmul.f32     s0, s10, s9
004d5b1e: vcmpe.f32    s5, s0
004d5b22: vmrs         apsr_nzcv, fpscr
004d5b26: blt          #0x4d5b2c
004d5b28: vmov.f32     s0, s5
004d5b2c: vstr         s0, [r4]
004d5b30: vldr         s0, [r2]
004d5b34: vmul.f32     s0, s0, s9
004d5b38: vcmpe.f32    s5, s0
004d5b3c: vmrs         apsr_nzcv, fpscr
004d5b40: blt          #0x4d5b46
004d5b42: vmov.f32     s0, s5
004d5b46: vstr         s0, [r2]
004d5b4a: vldr         s0, [r0]
004d5b4e: vmul.f32     s0, s0, s9
004d5b52: vcmpe.f32    s5, s0
004d5b56: vmrs         apsr_nzcv, fpscr
004d5b5a: blt          #0x4d5b60
004d5b5c: vmov.f32     s0, s5
004d5b60: vstr         s0, [r0]
004d5b64: vldr         s0, [r3]
004d5b68: vmul.f32     s0, s9, s0
004d5b6c: vcmpe.f32    s5, s0
004d5b70: vmrs         apsr_nzcv, fpscr
004d5b74: blt          #0x4d5b7a
004d5b76: vmov.f32     s0, s5
004d5b7a: adds         r1, r1, #4
004d5b7c: adds         r2, r2, #4
004d5b7e: subs         r5, r5, #1
004d5b80: vstr         s0, [r3]
004d5b84: bne.w        #0x4d5a70
004d5b88: ldrd         r5, r0, [sp]
004d5b8c: subs         r5, r5, #1
004d5b8e: str          r5, [sp]
004d5b90: add.w        r6, r6, sl, lsl #2
004d5b94: bne.w        #0x4d5a62
004d5b98: ldr          r3, [sp, #8]
004d5b9a: vstr         s9, [r3, #0x18]
004d5b9e: movs         r0, #0
004d5ba0: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
004d5ba4: movs         r0, #0
004d5ba6: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
