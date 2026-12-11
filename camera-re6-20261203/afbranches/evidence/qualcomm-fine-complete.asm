00652ed0: cmp      r5, r3
00652ed2: bne      #0x652f34
00652ed4: tst      r2, r6
00652ed6: beq      #0x652efe
00652ed8: movw     r3, #0x7a98
00652edc: movt     r3, #0x66 ; =00667a98 '%s: Move complete'
00652ee0: movw     r2, #0x6cd0
00652ee4: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652ee8: movs     r1, #3
00652eea: str      r3, [sp]
00652eec: movw     r3, #0x674
00652ef0: movs     r0, #2
00652ef2: str.w    sb, [sp, #4]
00652ef6: bl       #0x543bf4
00652efa: ldr.w    r2, [sl]
00652efe: ldrb     r3, [r4, #0x19]
00652f00: movs     r7, #1
00652f02: cmp      r3, #6
00652f04: bne      #0x652f34
00652f06: tst      r2, r6
00652f08: beq      #0x652f30
00652f0a: ldrb     r3, [r4, #0x1a]
00652f0c: movw     r2, #0x6cd0
00652f10: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652f14: movs     r1, #3
00652f16: str      r3, [sp, #8]
00652f18: movw     r3, #0x7a30
00652f1c: movt     r3, #0x66 ; =00667a30 '%s: Recover state! state : %d'
00652f20: movs     r0, #2
00652f22: str.w    sb, [sp, #4]
00652f26: str      r3, [sp]
00652f28: movw     r3, #0x677
00652f2c: bl       #0x543bf4
00652f30: ldrb     r3, [r4, #0x1a]
00652f32: strb     r3, [r4, #0x19]
00652f34: mov      r0, r7
00652f36: add      sp, #0x2c
00652f38: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00652f3c: push.w   {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
00652f40: add.w    fp, sp, #0x28
00652f44: mov      r5, r0
00652f46: movw     r3, #0x1574
00652f4a: ldr      r6, [r5, r3]
00652f4c: movw     r3, #0x1570
00652f50: ldr      r4, [r5, r3]
00652f52: ldr      r0, [r6]
00652f54: ldr      r3, [r4, #0x18]
00652f56: blx      r3
00652f58: ldr      r3, [r4, #0x1c]
00652f5a: mov      r7, r0
00652f5c: ldr      r0, [r6]
00652f5e: blx      r3
00652f60: movw     r8, #0x7af8
00652f64: movt     r8, #0x66 ; =00667af8 'af_single_handle_state_fine_scan'
00652f68: movw     r4, #0x28bc
00652f6c: movt     r4, #0x60 ; =006028bc .data:006028bc
00652f70: mov.w    sb, #1
00652f74: cbnz     r7, #0x652f78
00652f76: cbz      r0, #0x652fac
00652f78: ldr      r3, [r4]
00652f7a: tst.w    r3, #0x800
00652f7e: beq      #0x652fa6
00652f80: movw     r3, #0x7b1c
00652f84: movt     r3, #0x66 ; =00667b1c '%s: Scene change during srch SADR=%d, GYRO=%d'
00652f88: movw     r2, #0x6cd0
00652f8c: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652f90: str      r0, [sp, #0xc]
00652f92: str      r3, [sp]
00652f94: movs     r1, #3
00652f96: mov.w    r3, #0x6b8
00652f9a: movs     r0, #2
00652f9c: str      r7, [sp, #8]
00652f9e: str.w    r8, [sp, #4]
00652fa2: bl       #0x543bf4
00652fa6: ldr      r3, [r6, #0x38]
00652fa8: strb.w   sb, [r3]
00652fac: ldr      r3, [r6, #4]
00652fae: mov      r0, r5
00652fb0: ldr      r7, [r3]
00652fb2: ldrb     r3, [r5, #0x16]
00652fb4: cbnz     r3, #0x652fbe
00652fb6: bl       #0x65336c
00652fba: pop.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
00652fbe: bl       #0x65282c
00652fc2: cmp      r0, #1
00652fc4: bne      #0x653006
00652fc6: ldr      r3, [r4]
00652fc8: tst.w    r3, #0x800
00652fcc: beq      #0x652ff0
00652fce: movw     r3, #0x7aac
00652fd2: movt     r3, #0x66 ; =00667aac '%s: Fine Search Complete, go to peak'
00652fd6: movw     r2, #0x6cd0
00652fda: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00652fde: movs     r1, #3
00652fe0: str      r3, [sp]
00652fe2: mov.w    r3, #0x6c8
00652fe6: movs     r0, #2
00652fe8: str.w    r8, [sp, #4]
00652fec: bl       #0x543bf4
00652ff0: ldr      r1, [r5, #0x28]
00652ff2: mov      r0, r5
00652ff4: bl       #0x655c64
00652ff8: str      r0, [r5, #0x70]
00652ffa: mov      r0, r5
00652ffc: movs     r1, #1
00652ffe: bl       #0x652908
00653002: pop.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
00653006: ldrb     r3, [r5, #0x14]
00653008: movs     r2, #1
0065300a: mov      r1, r5
0065300c: mov      r0, r7
0065300e: bl       #0x651bbc
00653012: ldr      r2, [r5, #0x68]
00653014: ldrb     r1, [r5, #0x14]
00653016: mov      r0, r5
00653018: bl       #0x652bf0
0065301c: ldr      r3, [r6, #8]
0065301e: str.w    sb, [r3]
00653022: ldrb     r3, [r5, #0x16]
00653024: adds     r3, r3, #1
00653026: strb     r3, [r5, #0x16]
00653028: pop.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
0065302c: push.w   {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
00653030: add.w    fp, sp, #0x20
00653034: mov      r5, r0
00653036: movw     r3, #0x1574
0065303a: ldr      r6, [r5, r3]
0065303c: movw     r3, #0x1570
00653040: ldr      r4, [r5, r3]
00653042: ldr      r0, [r6]
00653044: ldr      r3, [r4, #0x18]
00653046: blx      r3
00653048: ldr      r3, [r4, #0x1c]
0065304a: mov      r7, r0
0065304c: ldr      r0, [r6]
0065304e: blx      r3
00653050: cbnz     r7, #0x653054
00653052: cbz      r0, #0x653096
00653054: movw     r3, #0x28bc
00653058: movt     r3, #0x60 ; =006028bc .data:006028bc
0065305c: ldr      r3, [r3]
0065305e: tst.w    r3, #0x800
00653062: beq      #0x653090
00653064: movw     r3, #0x7ad4
00653068: movt     r3, #0x66 ; =00667ad4 'af_single_handle_state_goto_peak'
0065306c: movw     r2, #0x6cd0
00653070: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653074: str      r0, [sp, #0xc]
00653076: str      r3, [sp, #4]
00653078: movw     r3, #0x7b1c
0065307c: movt     r3, #0x66 ; =00667b1c '%s: Scene change during srch SADR=%d, GYRO=%d'
00653080: movs     r1, #3
00653082: movs     r0, #2
00653084: str      r3, [sp]
00653086: mov.w    r3, #0x6f0
0065308a: str      r7, [sp, #8]
0065308c: bl       #0x543bf4
00653090: ldr      r3, [r6, #0x38]
00653092: movs     r2, #1
00653094: strb     r2, [r3]
00653096: ldr      r1, [r5, #4]
00653098: mov      r0, r5
0065309a: bl       #0x652908
0065309e: pop.w    {r0, r1, r2, r3, r4, r5, r6, r7, fp, pc}
006530a2: movs     r0, r0
006530a4: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
006530a8: add.w    fp, sp, #0x1c
006530ac: vpush    {d8}
