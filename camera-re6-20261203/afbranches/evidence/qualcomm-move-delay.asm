00652bf0: push.w   {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
00652bf4: add.w    fp, sp, #0x28
00652bf8: movw     r3, #0x1570
00652bfc: ldr.w    sl, [r0, r3]
00652c00: adds     r3, r3, #4
00652c02: ldr      r4, [r0, r3]
00652c04: movw     r5, #0x28bc
00652c08: movt     r5, #0x60 ; =006028bc .data:006028bc
00652c0c: movw     r3, #0x1298
00652c10: add      r3, r0
00652c12: mov      r7, r2
00652c14: movw     r8, #0x78fc
00652c18: movt     r8, #0x66 ; =006678fc 'af_single_util_move_lens'
00652c1c: ldr      r0, [r5]
00652c1e: str      r3, [sp, #8]
00652c20: mov      sb, r1
00652c22: mov.w    r6, #0x800
00652c26: cmp      r7, #0
00652c28: bge      #0x652c54
00652c2a: tst      r0, r6
00652c2c: beq      #0x652c54
00652c2e: movw     r3, #0x7918
00652c32: movt     r3, #0x66 ; =00667918 '%s: Error! Move Step should not be negative!'
00652c36: movw     r2, #0x6cd0
00652c3a: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652c3e: movs     r1, #3
00652c40: str      r3, [sp]
00652c42: movw     r3, #0x614
00652c46: movs     r0, #2
00652c48: str.w    r8, [sp, #4]
00652c4c: bl       #0x543bf4
00652c50: ldr      r0, [r5]
00652c52: ldr      r3, [sp, #8]
00652c54: ldrh     r1, [r3, #0x16]
00652c56: ldrh     r3, [r3]
00652c58: vldr     s1, [pc, #0xb8]
00652c5c: vldr     s2, [pc, #0xb0]
00652c60: subs     r1, r1, r3
00652c62: eor.w    r3, r1, r1, asr #31
00652c66: sub.w    r3, r3, r1, asr #31
00652c6a: uxth     r2, r3
00652c6c: movs     r5, #1
00652c6e: vmov     s0, r2
00652c72: vcvt.f32.s32 s0, s0
00652c76: vdiv.f32 s0, s0, s1
00652c7a: vmul.f32 s0, s0, s2
00652c7e: vcvt.s32.f32 s0, s0
00652c82: vmov     r3, s0
00652c86: cmp      r7, r3
00652c88: ble      #0x652cca
00652c8a: tst      r0, r6
00652c8c: beq      #0x652cb0
00652c8e: movw     r3, #0x79c0
00652c92: movt     r3, #0x66 ; =006679c0 '%s: Jumping pass 2/3 of the range, set 2 frame Delay'
00652c96: movw     r2, #0x6cd0
00652c9a: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652c9e: movs     r1, #3
00652ca0: str      r3, [sp]
00652ca2: movw     r3, #0x61e
00652ca6: movs     r0, #2
00652ca8: str.w    r8, [sp, #4]
00652cac: bl       #0x543bf4
00652cb0: ldr      r3, [r4, #8]
00652cb2: movs     r2, #2
00652cb4: mov      r1, sb
00652cb6: str      r2, [r3]
00652cb8: ldr      r3, [r4, #8]
00652cba: mov      r2, r7
00652cbc: str      r5, [r3]
00652cbe: ldr      r0, [r4]
00652cc0: ldr.w    r3, [sl]
00652cc4: blx      r3
00652cc6: pop.w    {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
00652cca: cmp.w    r7, r2, lsr #1
00652cce: ble      #0x652cfa
00652cd0: tst      r0, r6
00652cd2: beq      #0x652cf6
00652cd4: movw     r3, #0x79f8
00652cd8: movt     r3, #0x66 ; =006679f8 '%s: Jumping pass 1/2 of the range, set 1 frame Delay'
00652cdc: movw     r2, #0x6cd0
00652ce0: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652ce4: movs     r1, #3
00652ce6: str      r3, [sp]
00652ce8: movw     r3, #0x621
00652cec: movs     r0, #2
00652cee: str.w    r8, [sp, #4]
00652cf2: bl       #0x543bf4
00652cf6: ldr      r3, [r4, #8]
00652cf8: str      r5, [r3]
00652cfa: ldr      r3, [r4, #8]
00652cfc: mov      r2, r7
00652cfe: mov      r1, sb
00652d00: str      r5, [r3]
00652d02: ldr      r0, [r4]
00652d04: ldr.w    r3, [sl]
00652d08: blx      r3
00652d0a: pop.w    {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
