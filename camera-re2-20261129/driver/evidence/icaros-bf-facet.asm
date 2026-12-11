101fac6c: push.w   {r4, r5, fp, lr}
101fac70: add.w    fp, sp, #8
101fac74: mov      r4, r1
101fac76: ldr      r3, [r4, #4]
101fac78: ldr      r2, [pc, #0x94] ; =10500001 
101fac7a: ldr      r1, [pc, #0x90] ; =10400009 
101fac7c: orr      r3, r3, #1
101fac80: str      r3, [r4, #4]
101fac82: movs     r3, #0x1c
101fac84: mov      r0, r4
101fac86: bl       #0x101ecd84
101fac8a: mov      r5, r0
101fac8c: cbnz     r5, #0x101fac96
101fac8e: mvn      r0, #0x106
101fac92: pop.w    {r4, r5, fp, pc}
101fac96: ldr      r2, [pc, #0x70] ; =10500002 
101fac98: ldr      r1, [pc, #0x68] ; =1040000a 
101fac9a: movs     r3, #0xa
101fac9c: mov      r0, r4
101fac9e: bl       #0x101ecd84
101faca2: cmp      r0, #0
101faca4: beq      #0x101fac8e
101faca6: vldr     s0, [pc, #0x58]
101facaa: movs     r3, #0xa
101facac: strh     r3, [r5]
101facae: strh     r3, [r5, #2]
101facb0: strh     r3, [r5, #4]
101facb2: strh     r3, [r5, #6]
101facb4: movs     r3, #0x12
101facb6: vstr     s0, [r5, #8]
101facba: vstr     s0, [r5, #0xc]
101facbe: vldr     s0, [pc, #0x3c]
101facc2: strh     r3, [r5, #0x18]
101facc4: movs     r3, #0xe
101facc6: strh     r3, [r5, #0x1a]
101facc8: movs     r3, #0xc
101facca: vstr     s0, [r5, #0x10]
101facce: vstr     s0, [r5, #0x14]
101facd2: strb     r3, [r0, #2]
101facd4: movs     r3, #8
101facd6: movs     r2, #0
101facd8: strb     r3, [r0, #7]
101facda: strb     r2, [r0, #1]
101facdc: strb     r2, [r0, #3]
101facde: mvn      r3, #6
101face2: mvn      r1, #0
101face6: mvn      r2, #4
101facea: strb     r3, [r0, #9]
101facec: strb     r1, [r0]
101facee: strb     r1, [r0, #4]
101facf0: strb     r1, [r0, #5]
101facf2: strb     r2, [r0, #6]
101facf4: strb     r2, [r0, #8]
101facf6: movs     r0, #0
101facf8: pop.w    {r4, r5, fp, pc}
101facfc: adds     r3, #0x33
101facfe: subs     r7, #0x73
101fad00: ldm      r4!, {r0, r2, r3, r6, r7}
101fad02: subs     r5, #0x4c
101fad04: movs     r2, r1
101fad06: asrs     r0, r0, #1
101fad08: movs     r2, r0
101fad0a: asrs     r0, r2, #1
101fad0c: movs     r1, r1
101fad0e: asrs     r0, r0, #1
101fad10: movs     r1, r0
101fad12: asrs     r0, r2, #1
101fad14: push.w   {r4, r5, r6, r7, fp, lr}
101fad18: add.w    fp, sp, #0x10
101fad1c: vldr     s1, [r1, #4]
101fad20: mov      r4, r3
101fad22: mov      r6, r2
101fad24: vcmpe.f32 s1, #0
101fad28: vmrs     apsr_nzcv, fpscr
101fad2c: blo.w    #0x101faee6
101fad30: vldr     s0, [pc, #0x1c0]
101fad34: vcmpe.f32 s1, s0
101fad38: vmrs     apsr_nzcv, fpscr
101fad3c: bgt.w    #0x101faee6
101fad40: vldr     s1, [r1, #8]
101fad44: vcmpe.f32 s1, #0
101fad48: vmrs     apsr_nzcv, fpscr
101fad4c: blo.w    #0x101faee6
101fad50: vcmpe.f32 s1, s0
101fad54: vmrs     apsr_nzcv, fpscr
101fad58: bgt.w    #0x101faee6
101fad5c: vldr     s1, [r1, #0xc]
101fad60: vcmpe.f32 s1, #0
101fad64: vmrs     apsr_nzcv, fpscr
101fad68: blo.w    #0x101faee6
101fad6c: vcmpe.f32 s1, s0
101fad70: vmrs     apsr_nzcv, fpscr
101fad74: bgt.w    #0x101faee6
101fad78: vldr     s1, [r1, #0x10]
101fad7c: vcmpe.f32 s1, #0
101fad80: vmrs     apsr_nzcv, fpscr
101fad84: blo.w    #0x101faee6
101fad88: vcmpe.f32 s1, s0
101fad8c: vmrs     apsr_nzcv, fpscr
101fad90: bgt.w    #0x101faee6
101fad94: ldr      r3, [r1, #0x14]
101fad96: cmp      r3, #1
101fad98: blo.w    #0x101faee6
101fad9c: ldr      r3, [r1, #0x18]
101fad9e: cmp      r3, #1
101fada0: blo.w    #0x101faee6
101fada4: cmp      r6, #0x12
101fada6: blo.w    #0x101faee6
101fadaa: cmp      r4, #6
101fadac: blo.w    #0x101faee6
101fadb0: movs     r3, #5
101fadb2: vldr     s5, [pc, #0x13c]
101fadb6: strh     r3, [r0]
101fadb8: strh     r3, [r0, #2]
101fadba: strh     r3, [r0, #4]
101fadbc: strh     r3, [r0, #6]
101fadbe: vldr     s6, [r1, #0xc]
101fadc2: vldr     s0, [r1, #4]
101fadc6: vmov     s2, r2
101fadca: vldr     s7, [r1, #0x10]
101fadce: vldr     s4, [r1, #8]
101fadd2: vmls.f32 s0, s6, s5
101fadd6: vcvt.f32.u32 s8, s2
101fadda: vmov     s3, r4
101fadde: vmul.f32 s1, s7, s5
101fade2: vmul.f32 s2, s0, s8
101fade6: vcvt.f32.u32 s5, s3
101fadea: vsub.f32 s0, s4, s1
101fadee: vcvt.u32.f32 s1, s2
101fadf2: vmul.f32 s2, s8, s6
101fadf6: vmul.f32 s0, s0, s5
101fadfa: vmul.f32 s3, s5, s7
101fadfe: vmov     lr, s1
101fae02: vcvt.u32.f32 s1, s2
101fae06: vcvt.u32.f32 s2, s3
101fae0a: vcvt.u32.f32 s0, s0
101fae0e: vmov     r5, s2
101fae12: cmp      lr, r6
101fae14: vmov     r2, s0
101fae18: vmov     r7, s1
101fae1c: bhi      #0x101faee6
101fae1e: cmp      r2, r4
101fae20: bhi      #0x101faee6
101fae22: cmp      r7, r6
101fae24: bhi      #0x101faee6
101fae26: cmp      r5, r4
101fae28: bhi      #0x101faee6
101fae2a: cmp.w    lr, #8
101fae2e: bhs      #0x101fae34
101fae30: mov.w    lr, #8
101fae34: cmp      r2, #2
101fae36: sub.w    r3, r6, #0xa
101fae3a: it       lo
101fae3c: movlo    r2, #2
101fae3e: cmp      lr, r3
101fae40: bhi      #0x101faee6
101fae42: subs     r3, r4, #4
101fae44: cmp      r2, r3
101fae46: bhi      #0x101faee6
101fae48: subs     r3, r7, r6
101fae4a: add      r3, lr
101fae4c: add.w    r6, r3, #8
101fae50: subs     r3, r5, r4
101fae52: add      r3, r2
101fae54: adds     r3, r3, #2
101fae56: cmp      r6, #0
101fae58: it       gt
101fae5a: subgt    r7, r7, r6
101fae5c: cmp      r3, #0
101fae5e: it       gt
101fae60: subgt    r5, r5, r3
101fae62: bic      r6, r7, #1
101fae66: bic      r4, r5, #1
101fae6a: cmp      r6, #2
101fae6c: blo      #0x101faee6
101fae6e: cmp      r4, #2
101fae70: blo      #0x101faee6
101fae72: bic      r3, lr, #1
101fae76: bic      r2, r2, #1
101fae7a: vmov     s0, r3
101fae7e: vmov     s1, r2
101fae82: vmov     s2, r6
101fae86: vmov     s3, r4
101fae8a: vcvt.f32.u32 s4, s0
101fae8e: vcvt.f32.u32 s0, s1
101fae92: ldrh.w   r4, [sp, #0x18]
101fae96: vcvt.f32.u32 s1, s2
101fae9a: vcvt.f32.u32 s2, s3
101fae9e: vdiv.f32 s3, s4, s8
101faea2: vdiv.f32 s2, s2, s5
101faea6: vdiv.f32 s0, s0, s5
