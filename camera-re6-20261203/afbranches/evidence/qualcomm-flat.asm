00651d5c: push.w   {fp, lr}
00651d60: mov      fp, sp
00651d62: vpush    {d8}
00651d66: sub      sp, #0x10
00651d68: ldr      r3, [r0, #0x1c]
00651d6a: add.w    r3, r3, r1, lsl #2
00651d6e: vldr     s16, [r3, #0xd8]
00651d72: movw     r3, #0x28bc
00651d76: movt     r3, #0x60 ; =006028bc .data:006028bc
00651d7a: ldr      r3, [r3]
00651d7c: tst.w    r3, #0x800
00651d80: beq      #0x651dc4
00651d82: vcvt.f64.f32 d2, s16
00651d86: movs     r1, #3
00651d88: vmov     r3, r2, d2
00651d8c: movs     r0, #2
00651d8e: str      r3, [sp, #8]
00651d90: movw     r3, #0x72cc
00651d94: movt     r3, #0x66 ; =006672cc 'af_single_get_flat_ratio_threshold'
00651d98: str      r2, [sp, #0xc]
00651d9a: movw     r2, #0x6cd0
00651d9e: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00651da2: str      r3, [sp, #4]
00651da4: movw     r3, #0x727c
00651da8: movt     r3, #0x66 ; =0066727c '%s: flat_threshold %f'
00651dac: str      r3, [sp]
00651dae: movw     r3, #0x389
00651db2: bl       #0x543bf4
00651db6: vmov.f32 s0, s16
00651dba: add      sp, #0x10
00651dbc: vpop     {d8}
00651dc0: pop.w    {fp, pc}
00651dc4: vmov.f32 s0, s16
00651dc8: add      sp, #0x10
00651dca: vpop     {d8}
00651dce: pop.w    {fp, pc}
00651dd2: movs     r0, r0
00651dd4: push.w   {r4, fp, lr}
00651dd8: add.w    fp, sp, #4
00651ddc: sub      sp, #0x1c
00651dde: movw     r3, #0x1298
00651de2: add      r3, r0
00651de4: vmov.f32 s1, s0
00651de8: vldr     s4, [r3, #0x27c]
00651dec: vcmpe.f32 s0, s4
00651df0: vmrs     apsr_nzcv, fpscr
00651df4: it       ge
00651df6: movge    r4, #7
00651df8: bge      #0x651e56
00651dfa: vldr     s0, [r3, #0x264]
00651dfe: vcmpe.f32 s1, s0
00651e02: vmrs     apsr_nzcv, fpscr
00651e06: it       ls
00651e08: movls    r4, #1
00651e0a: bls      #0x651e56
00651e0c: vldr     s0, [r3, #0x268]
00651e10: vcmpe.f32 s1, s0
00651e14: vmrs     apsr_nzcv, fpscr
00651e18: it       ls
00651e1a: movls    r4, #2
00651e1c: bls      #0x651e56
00651e1e: vldr     s0, [r3, #0x26c]
00651e22: vcmpe.f32 s1, s0
00651e26: vmrs     apsr_nzcv, fpscr
00651e2a: it       ls
00651e2c: movls    r4, #3
00651e2e: bls      #0x651e56
00651e30: vldr     s0, [r3, #0x270]
00651e34: vcmpe.f32 s1, s0
00651e38: vmrs     apsr_nzcv, fpscr
00651e3c: it       ls
00651e3e: movls    r4, #4
00651e40: bls      #0x651e56
00651e42: vldr     s0, [r3, #0x274]
00651e46: vcmpe.f32 s1, s0
00651e4a: vmrs     apsr_nzcv, fpscr
00651e4e: it       ls
00651e50: movls    r4, #5
00651e52: it       hi
00651e54: movhi    r4, #6
00651e56: movw     r3, #0x28bc
00651e5a: movt     r3, #0x60 ; =006028bc .data:006028bc
00651e5e: ldr      r3, [r3]
00651e60: tst.w    r3, #0x800
00651e64: beq      #0x651ea4
00651e66: vcvt.f64.f32 d0, s1
00651e6a: movs     r1, #3
00651e6c: vmov     r3, r2, d0
00651e70: movs     r0, #2
00651e72: str      r4, [sp, #0x10]
00651e74: str      r3, [sp, #8]
00651e76: movw     r3, #0x7294
00651e7a: movt     r3, #0x66 ; =00667294 'af_single_get_bv_step'
00651e7e: str      r2, [sp, #0xc]
00651e80: movw     r2, #0x6cd0
00651e84: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00651e88: str      r3, [sp, #4]
00651e8a: movw     r3, #0x73d4
00651e8e: movt     r3, #0x66 ; =006673d4 '%s:apex bv %f, BV = %d'
00651e92: str      r3, [sp]
00651e94: movw     r3, #0x3ae
00651e98: bl       #0x543bf4
00651e9c: mov      r0, r4
00651e9e: add      sp, #0x1c
00651ea0: pop.w    {r4, fp, pc}
00651ea4: mov      r0, r4
00651ea6: add      sp, #0x1c
00651ea8: pop.w    {r4, fp, pc}
