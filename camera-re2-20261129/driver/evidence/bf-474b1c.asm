00474b1c: push.w   {r4, r5, r6, r7, fp, lr}
00474b20: add.w    fp, sp, #0x10
00474b24: vldr     s1, [r1, #4]
00474b28: mov      r4, r3
00474b2a: mov      r6, r2
00474b2c: vcmpe.f32 s1, #0
00474b30: vmrs     apsr_nzcv, fpscr
00474b34: blo.w    #0x474cee
00474b38: vldr     s0, [pc, #0x1c0]
00474b3c: vcmpe.f32 s1, s0
00474b40: vmrs     apsr_nzcv, fpscr
00474b44: bgt.w    #0x474cee
00474b48: vldr     s1, [r1, #8]
00474b4c: vcmpe.f32 s1, #0
00474b50: vmrs     apsr_nzcv, fpscr
00474b54: blo.w    #0x474cee
00474b58: vcmpe.f32 s1, s0
00474b5c: vmrs     apsr_nzcv, fpscr
00474b60: bgt.w    #0x474cee
00474b64: vldr     s1, [r1, #0xc]
00474b68: vcmpe.f32 s1, #0
00474b6c: vmrs     apsr_nzcv, fpscr
00474b70: blo.w    #0x474cee
00474b74: vcmpe.f32 s1, s0
00474b78: vmrs     apsr_nzcv, fpscr
00474b7c: bgt.w    #0x474cee
00474b80: vldr     s1, [r1, #0x10]
00474b84: vcmpe.f32 s1, #0
00474b88: vmrs     apsr_nzcv, fpscr
00474b8c: blo.w    #0x474cee
00474b90: vcmpe.f32 s1, s0
00474b94: vmrs     apsr_nzcv, fpscr
00474b98: bgt.w    #0x474cee
00474b9c: ldr      r3, [r1, #0x14]
00474b9e: cmp      r3, #1
00474ba0: blo.w    #0x474cee
00474ba4: ldr      r3, [r1, #0x18]
00474ba6: cmp      r3, #1
00474ba8: blo.w    #0x474cee
00474bac: cmp      r6, #0x12
00474bae: blo.w    #0x474cee
00474bb2: cmp      r4, #6
00474bb4: blo.w    #0x474cee
00474bb8: movs     r3, #0
00474bba: vldr     s5, [pc, #0x13c]
00474bbe: strd     r3, r3, [r0]
00474bc2: strd     r3, r3, [r0, #8]
00474bc6: vldr     s6, [r1, #0xc]
00474bca: vldr     s0, [r1, #4]
00474bce: vmov     s2, r2
00474bd2: vldr     s7, [r1, #0x10]
00474bd6: vldr     s4, [r1, #8]
00474bda: vmls.f32 s0, s6, s5
00474bde: vcvt.f32.u32 s8, s2
00474be2: vmov     s3, r4
00474be6: vmul.f32 s1, s7, s5
00474bea: vmul.f32 s2, s0, s8
00474bee: vcvt.f32.u32 s5, s3
00474bf2: vsub.f32 s0, s4, s1
00474bf6: vcvt.u32.f32 s1, s2
00474bfa: vmul.f32 s2, s8, s6
00474bfe: vmul.f32 s0, s0, s5
00474c02: vmul.f32 s3, s5, s7
00474c06: vmov     lr, s1
00474c0a: vcvt.u32.f32 s1, s2
00474c0e: vcvt.u32.f32 s2, s3
00474c12: vcvt.u32.f32 s0, s0
00474c16: vmov     r5, s2
00474c1a: cmp      lr, r6
00474c1c: vmov     r2, s0
00474c20: vmov     r7, s1
00474c24: bhi      #0x474cee
00474c26: cmp      r2, r4
00474c28: bhi      #0x474cee
00474c2a: cmp      r7, r6
00474c2c: bhi      #0x474cee
00474c2e: cmp      r5, r4
00474c30: bhi      #0x474cee
00474c32: cmp.w    lr, #8
00474c36: bhs      #0x474c3c
00474c38: mov.w    lr, #8
00474c3c: cmp      r2, #2
00474c3e: sub.w    r3, r6, #0xa
00474c42: it       lo
00474c44: movlo    r2, #2
00474c46: cmp      lr, r3
00474c48: bhi      #0x474cee
00474c4a: subs     r3, r4, #4
00474c4c: cmp      r2, r3
00474c4e: bhi      #0x474cee
00474c50: subs     r3, r7, r6
00474c52: add      r3, lr
00474c54: add.w    r6, r3, #8
00474c58: subs     r3, r5, r4
00474c5a: add      r3, r2
00474c5c: adds     r3, r3, #2
00474c5e: cmp      r6, #0
00474c60: it       gt
00474c62: subgt    r7, r7, r6
00474c64: cmp      r3, #0
00474c66: it       gt
00474c68: subgt    r5, r5, r3
00474c6a: bic      r6, r7, #1
00474c6e: bic      r4, r5, #1
00474c72: cmp      r6, #2
00474c74: blo      #0x474cee
00474c76: cmp      r4, #2
00474c78: blo      #0x474cee
00474c7a: bic      r3, lr, #1
00474c7e: bic      r2, r2, #1
00474c82: vmov     s0, r3
00474c86: vmov     s1, r2
00474c8a: vmov     s2, r6
00474c8e: vmov     s3, r4
00474c92: vcvt.f32.u32 s4, s0
00474c96: vcvt.f32.u32 s0, s1
00474c9a: ldrh.w   r4, [sp, #0x18]
00474c9e: vcvt.f32.u32 s1, s2
00474ca2: vcvt.f32.u32 s2, s3
00474ca6: vdiv.f32 s3, s4, s8
00474caa: vdiv.f32 s2, s2, s5
00474cae: vdiv.f32 s0, s0, s5
00474cb2: vdiv.f32 s1, s1, s8
00474cb6: vstr     s3, [r0, #0x10]
00474cba: vstr     s2, [r0, #0x1c]
00474cbe: vstr     s0, [r0, #0x14]
00474cc2: vstr     s1, [r0, #0x18]
00474cc6: ldr      r3, [r1, #0x14]
00474cc8: strh     r3, [r0, #0x20]
00474cca: ldr      r3, [r1, #0x18]
00474ccc: ldrh     r2, [r0, #0x20]
00474cce: strh     r3, [r0, #0x22]
00474cd0: cmp      r2, r4
00474cd2: bls      #0x474cd6
00474cd4: strh     r4, [r0, #0x20]
00474cd6: ldrh     r3, [r0, #0x22]
00474cd8: ldrh.w   r2, [sp, #0x1c]
00474cdc: cmp      r3, r2
00474cde: bls      #0x474ce2
00474ce0: strh     r2, [r0, #0x22]
00474ce2: ldrh     r2, [r0, #0x22]
00474ce4: ldrh     r3, [r0, #0x20]
00474ce6: mul      r0, r2, r3
00474cea: pop.w    {r4, r5, r6, r7, fp, pc}
00474cee: ldr      r0, [pc, #4] ; =fffffefa 
00474cf0: pop.w    {r4, r5, r6, r7, fp, pc}
00474cf4: mrc2     p15, #7, apsr_nzcv, c10, c15, #7
00474cf8: movs     r0, r0
00474cfa: subs     r7, #0
