004af8e0: push.w       {fp, lr}
004af8e4: mov          fp, sp
004af8e6: vldr         s4, [pc, #0x204]
004af8ea: vldr         s3, [r2, #0x14]
004af8ee: vldr         s5, [pc, #0x1f8]
004af8f2: vmov.f32     s11, s1
004af8f6: vmov.f32     s10, s0
004af8fa: vsub.f32     s4, s3, s4
004af8fe: vmov.f32     s3, s2
004af902: vdiv.f32     s6, s4, s5
004af906: vldr         s4, [pc, #0x1dc]
004af90a: vldr         s5, [pc, #0x1d4]
004af90e: vcmpe.f32    s6, #0
004af912: vmrs         apsr_nzcv, fpscr
004af916: blt          #0x4af928
004af918: vcmpe.f32    s6, s5
004af91c: vmrs         apsr_nzcv, fpscr
004af920: bls          #0x4af92c
004af922: vmov.f32     s6, s5
004af926: b            #0x4af92c
004af928: vmov.f32     s6, s4
004af92c: vldr         s0, [pc, #0x1ac]
004af930: vldr         s9, [pc, #0x1a4]
004af934: vsub.f32     s2, s5, s6
004af938: vsub.f32     s1, s11, s0
004af93c: vldr         s0, [pc, #0x194]
004af940: vmul.f32     s7, s6, s9
004af944: vdiv.f32     s1, s1, s0
004af948: vmla.f32     s7, s2, s3
004af94c: vcmpe.f32    s1, #0
004af950: vmrs         apsr_nzcv, fpscr
004af954: blt          #0x4af966
004af956: vcmpe.f32    s1, s5
004af95a: vmrs         apsr_nzcv, fpscr
004af95e: bls          #0x4af96a
004af960: vmov.f32     s1, s5
004af964: b            #0x4af96a
004af966: vmov.f32     s1, s4
004af96a: vldr         s0, [r2, #4]
004af96e: vldr         s3, [r2, #8]
004af972: vsub.f32     s2, s5, s1
004af976: vldr         s8, [r2, #0x18]
004af97a: vmul.f32     s0, s0, s1
004af97e: vsub.f32     s1, s10, s8
004af982: vmla.f32     s0, s2, s3
004af986: vsub.f32     s0, s0, s8
004af98a: vmul.f32     s0, s0, s1
004af98e: vdiv.f32     s6, s0, s10
004af992: vcmpe.f32    s6, #0
004af996: vmrs         apsr_nzcv, fpscr
004af99a: bhi          #0x4af9a0
004af99c: vmov.f32     s6, s4
004af9a0: vldr         s3, [r2]
004af9a4: vsub.f32     s1, s9, s7
004af9a8: vldr         s2, [pc, #0x124]
004af9ac: vmul.f32     s0, s3, s7
004af9b0: vmla.f32     s0, s1, s8
004af9b4: vmul.f32     s0, s0, s2
004af9b8: vcmpe.f32    s0, s3
004af9bc: vmrs         apsr_nzcv, fpscr
004af9c0: bls          #0x4af9c6
004af9c2: vmov.f32     s0, s3
004af9c6: vmul.f32     s1, s0, s6
004af9ca: vsub.f32     s0, s3, s6
004af9ce: vmla.f32     s1, s0, s3
004af9d2: vdiv.f32     s2, s1, s3
004af9d6: vcmpe.f32    s2, s5
004af9da: vmrs         apsr_nzcv, fpscr
004af9de: blt          #0x4af9e6
004af9e0: vmov.f32     s0, s2
004af9e4: b            #0x4af9ea
004af9e6: vmov.f32     s0, s5
004af9ea: vcmpe.f32    s0, s3
004af9ee: vmrs         apsr_nzcv, fpscr
004af9f2: bhi          #0x4afa04
004af9f4: vcmpe.f32    s2, s5
004af9f8: vmrs         apsr_nzcv, fpscr
004af9fc: bge          #0x4afa08
004af9fe: vmov.f32     s2, s5
004afa02: b            #0x4afa08
004afa04: vmov.f32     s2, s3
004afa08: cbz          r0, #0x4afa6a
004afa0a: ldr.w        r3, [r1, #0x9c]
004afa0e: vldr         s1, [r2, #0xc]
004afa12: vmov         s0, r3
004afa16: vcvt.f32.s32 s0, s0
004afa1a: vsub.f32     s6, s1, s0
004afa1e: vcmpe.f32    s6, #0
004afa22: vmrs         apsr_nzcv, fpscr
004afa26: bhi          #0x4afa2c
004afa28: vmov.f32     s6, s4
004afa2c: vldr         s0, [pc, #0x9c]
004afa30: vldr         s1, [pc, #0x94]
004afa34: vsub.f32     s0, s6, s0
004afa38: vdiv.f32     s0, s0, s1
004afa3c: vcmpe.f32    s0, #0
004afa40: vmrs         apsr_nzcv, fpscr
004afa44: blt          #0x4afa56
004afa46: vcmpe.f32    s0, s5
004afa4a: vmrs         apsr_nzcv, fpscr
004afa4e: bls          #0x4afa5a
004afa50: vmov.f32     s0, s5
004afa54: b            #0x4afa5a
004afa56: vmov.f32     s0, s4
004afa5a: vmul.f32     s1, s3, s0
004afa5e: vsub.f32     s0, s5, s0
004afa62: vmla.f32     s1, s0, s2
004afa66: vmov.f32     s2, s1
004afa6a: vldr         s0, [pc, #0x58]
004afa6e: vldr         s1, [pc, #0x50]
004afa72: vsub.f32     s0, s11, s0
004afa76: vdiv.f32     s0, s0, s1
004afa7a: vcmpe.f32    s0, #0
004afa7e: vmrs         apsr_nzcv, fpscr
004afa82: blt          #0x4afa94
004afa84: vcmpe.f32    s0, s5
004afa88: vmrs         apsr_nzcv, fpscr
004afa8c: bls          #0x4afa98
004afa8e: vmov.f32     s0, s5
004afa92: b            #0x4afa98
004afa94: vmov.f32     s0, s4
004afa98: vmul.f32     s1, s0, s2
004afa9c: vsub.f32     s4, s5, s0
004afaa0: vmla.f32     s1, s4, s3
004afaa4: vcmpe.f32    s5, s1
004afaa8: vmrs         apsr_nzcv, fpscr
004afaac: blt          #0x4afab6
004afaae: vmov.f32     s0, s5
004afab2: pop.w        {fp, pc}
004afab6: vmov.f32     s0, s1
004afaba: pop.w        {fp, pc}
