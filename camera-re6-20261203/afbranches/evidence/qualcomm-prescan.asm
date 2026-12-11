00653d0c: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00653d10: add.w    fp, sp, #0x1c
00653d14: vpush    {d8}
00653d18: sub      sp, #0x3c
00653d1a: mov      r4, r0
00653d1c: movw     r3, #0x1574
00653d20: ldr      r3, [r4, r3]
00653d22: ldr      r7, [r4, #0x30]
00653d24: ldr.w    sl, [r1]
00653d28: ldr.w    r8, [r3, #0x30]
00653d2c: add.w    r3, r0, r7, lsl #2
00653d30: ldr      r3, [r3, #0x74]
00653d32: ldr.w    sb, [r1, #0x4b4]
00653d36: ldr.w    r5, [r1, #0x108]
00653d3a: strd     sl, r3, [sp, #0x30]
00653d3e: ldrb     r3, [r4, #0x1b]
00653d40: mov      r6, r1
00653d42: str      r7, [sp, #0x28]
00653d44: cbnz     r3, #0x653d4e
00653d46: add.w    r3, r1, sl, lsl #2
00653d4a: ldr      r0, [r3, #0x38]
00653d4c: b        #0x653d56
00653d4e: mov      r1, r6
00653d50: mov      r0, r4
00653d52: bl       #0x55a964
00653d56: vmov     s0, r5
00653d5a: add.w    r3, r4, sl, lsl #2
00653d5e: movs     r5, #0
00653d60: ldr.w    r3, [r3, #0x13c]
00653d64: vcvt.f32.u32 s1, s0
00653d68: vmov     s0, r0
00653d6c: str      r3, [sp, #0x20]
00653d6e: adds     r3, r7, r6
00653d70: mov      r0, r4
00653d72: vcvt.f32.u32 s0, s0
00653d76: ldrb     r2, [r3, #4]
00653d78: ldrb.w   sl, [r3, #5]
00653d7c: add.w    r3, r8, #0x448
00653d80: str      r2, [sp, #0x2c]
00653d82: vdiv.f32 s16, s1, s0
00653d86: vldr     s0, [r3]
00653d8a: bl       #0x651dd4
00653d8e: movw     r8, #0x28bc
00653d92: movt     r8, #0x60 ; =006028bc .data:006028bc
00653d96: mov      r3, r0
00653d98: movw     r7, #0x8230
00653d9c: movt     r7, #0x66 ; =00668230 'af_single_get_pre_scan_result_with_3frames'
00653da0: ldr.w    r1, [r8]
00653da4: mov.w    r6, #0x800
00653da8: str      r3, [sp, #0x24]
00653daa: tst      r1, r6
00653dac: beq      #0x653df0
00653dae: add.w    r3, sb, r0, lsl #2
00653db2: movs     r1, #3
00653db4: vldr     s0, [r3, #0x18]
00653db8: movs     r0, #2
00653dba: str.w    sl, [sp, #0xc]
00653dbe: str      r7, [sp, #4]
00653dc0: vcvt.f64.f32 d0, s0
00653dc4: vmov     r3, r2, d0
00653dc8: str      r3, [sp, #0x10]
00653dca: ldr      r3, [sp, #0x2c]
00653dcc: str      r2, [sp, #0x14]
00653dce: movw     r2, #0x6cd0
00653dd2: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653dd6: str      r3, [sp, #8]
00653dd8: movw     r3, #0x81a4
00653ddc: movt     r3, #0x66 ; =006681a4 '%s:_1st %d, _2nd %d, thres->dec_dec_3frame.thres[CurBv] %f!!!'
00653de0: str      r3, [sp]
00653de2: movw     r3, #0x8f8
00653de6: bl       #0x543bf4
00653dea: ldr.w    r1, [r8]
00653dee: ldr      r3, [sp, #0x24]
00653df0: tst      r1, r6
00653df2: beq      #0x653e22
00653df4: str      r3, [sp, #0x10]
00653df6: ldr      r3, [sp, #0x30]
00653df8: movw     r2, #0x6cd0
00653dfc: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653e00: movs     r1, #3
00653e02: str      r3, [sp, #0xc]
00653e04: ldr      r3, [sp, #0x28]
00653e06: movs     r0, #2
00653e08: str      r7, [sp, #4]
00653e0a: str      r3, [sp, #8]
00653e0c: movw     r3, #0x81e4
00653e10: movt     r3, #0x66 ; =006681e4 '%s:af_index %d, maxindex %d, CurBv %d'
00653e14: str      r3, [sp]
00653e16: movw     r3, #0x8fa
00653e1a: bl       #0x543bf4
00653e1e: ldr.w    r1, [r8]
00653e22: ldr      r3, [sp, #0x2c]
00653e24: movw     r0, #0x82d0
00653e28: movt     r0, #0x66 ; =006682d0 '%s first 3 frame already increase and hit lens end'
00653e2c: vldr     s17, [pc, #0x2bc]
00653e30: cmp      r3, #3
00653e32: beq      #0x653e3a
00653e34: cmp.w    sl, #3
00653e38: bne      #0x653f0c
00653e3a: cmp      r3, #1
00653e3c: bne      #0x653eb8
00653e3e: tst      r1, r6
00653e40: beq      #0x653e6e
00653e42: movw     r3, #0x82bc
00653e46: movt     r3, #0x66 ; =006682bc '%s: increase Flat '
00653e4a: movw     r2, #0x6cd0
00653e4e: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653e52: movs     r1, #3
00653e54: str      r3, [sp]
00653e56: mov.w    r3, #0x900
00653e5a: movs     r0, #2
00653e5c: str      r7, [sp, #4]
00653e5e: bl       #0x543bf4
00653e62: ldr.w    r1, [r8]
00653e66: movw     r0, #0x82d0
00653e6a: movt     r0, #0x66 ; =006682d0 '%s first 3 frame already increase and hit lens end'
00653e6e: vcmp.f32 s16, s17
00653e72: vmrs     apsr_nzcv, fpscr
00653e76: bne      #0x653f0c
00653e78: ldr      r3, [sp, #0x28]
00653e7a: add.w    r3, r4, r3, lsl #2
00653e7e: ldrd     r2, r3, [r3, #0x74]
00653e82: cmp      r2, r3
00653e84: bne      #0x653f0c
00653e86: ldr      r3, [r4, #0x48]
00653e88: ldr      r2, [sp, #0x34]
00653e8a: cmp      r2, r3
00653e8c: bge      #0x653e94
00653e8e: ldr      r3, [r4, #0x4c]
00653e90: cmp      r2, r3
00653e92: bgt      #0x653f0c
00653e94: tst      r1, r6
00653e96: beq      #0x653eb4
00653e98: movw     r2, #0x6cd0
00653e9c: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653ea0: str      r0, [sp]
00653ea2: movs     r1, #3
00653ea4: movw     r3, #0x904
00653ea8: movs     r0, #2
00653eaa: str      r7, [sp, #4]
00653eac: bl       #0x543bf4
00653eb0: ldr.w    r1, [r8]
00653eb4: movs     r5, #3
00653eb6: b        #0x653f0c
00653eb8: tst      r1, r6
00653eba: beq      #0x653efc
00653ebc: vldr     s0, [sb, #0xc]
00653ec0: movs     r1, #3
00653ec2: movs     r0, #2
00653ec4: str      r7, [sp, #4]
00653ec6: vcvt.f64.f32 d0, s0
00653eca: vmov     r3, r2, d0
00653ece: vcvt.f64.f32 d0, s16
00653ed2: str      r3, [sp, #0x10]
00653ed4: str      r2, [sp, #0x14]
00653ed6: vmov     r3, r2, d0
00653eda: str      r3, [sp, #8]
00653edc: movw     r3, #0x825c
00653ee0: movt     r3, #0x66 ; =0066825c '%s:Flat sample, check drop: fRatio %f, drop_thres %f'
00653ee4: str      r2, [sp, #0xc]
00653ee6: movw     r2, #0x6cd0
00653eea: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653eee: str      r3, [sp]
00653ef0: movw     r3, #0x909
00653ef4: bl       #0x543bf4
00653ef8: ldr.w    r1, [r8]
00653efc: vldr     s0, [sb, #0xc]
00653f00: vcmpe.f32 s16, s0
00653f04: vmrs     apsr_nzcv, fpscr
00653f08: it       lo
00653f0a: movlo    r5, #2
00653f0c: ldr      r3, [sp, #0x2c]
00653f0e: cmp      r3, #2
00653f10: bne      #0x653f6e
00653f12: cmp.w    sl, #2
00653f16: bne      #0x653f6e
00653f18: ldrd     r4, sl, [sp, #0x20]
00653f1c: add.w    r3, sb, sl, lsl #2
00653f20: vldr     s0, [r3, #0x18]
00653f24: vcmpe.f32 s16, s0
00653f28: vmrs     apsr_nzcv, fpscr
00653f2c: it       lo
00653f2e: movlo    r5, #2
00653f30: tst      r1, r6
00653f32: beq.w    #0x65409c
00653f36: vcvt.f64.f32 d0, s16
00653f3a: movs     r1, #3
00653f3c: vmov     r3, r2, d0
00653f40: movs     r0, #2
00653f42: str      r4, [sp, #0x18]
00653f44: str.w    sl, [sp, #8]
00653f48: str      r3, [sp, #0x10]
00653f4a: movw     r3, #0x8294
00653f4e: movt     r3, #0x66 ; =00668294 '%s:BV %d, fRatio %f, curHistogram %d!!!'
00653f52: str      r2, [sp, #0x14]
00653f54: movw     r2, #0x6cd0
00653f58: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653f5c: str      r3, [sp]
00653f5e: movw     r3, #0x912
00653f62: str      r7, [sp, #4]
00653f64: bl       #0x543bf4
00653f68: ldr.w    r1, [r8]
00653f6c: b        #0x65409c
00653f6e: cmp      r3, #1
00653f70: bne      #0x654056
00653f72: cmp.w    sl, #2
00653f76: bne      #0x653ffa
00653f78: ldr      r3, [sp, #0x28]
00653f7a: ldr      r2, [sp, #0x30]
00653f7c: subs     r3, r3, #1
00653f7e: cmp      r3, r2
00653f80: bne      #0x653fd8
00653f82: ldr.w    sl, [sp, #0x24]
00653f86: add.w    sb, sb, sl, lsl #2
00653f8a: vldr     s0, [sb, #0x98]
00653f8e: vcmpe.f32 s16, s0
00653f92: vmrs     apsr_nzcv, fpscr
00653f96: bhs      #0x653fc4
00653f98: tst      r1, r6
00653f9a: beq      #0x653fc0
00653f9c: movw     r3, #0x8364
00653fa0: movt     r3, #0x66 ; =00668364 '%s: Found possible peak.'
00653fa4: movw     r2, #0x6cd0
00653fa8: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00653fac: movs     r1, #3
00653fae: str      r3, [sp]
00653fb0: movw     r3, #0x918
00653fb4: movs     r0, #2
00653fb6: str      r7, [sp, #4]
00653fb8: bl       #0x543bf4
00653fbc: ldr.w    r1, [r8]
00653fc0: movs     r3, #1
00653fc2: strb     r3, [r4, #0x11]
00653fc4: vldr     s0, [sb, #0x38]
00653fc8: ldr      r4, [sp, #0x20]
00653fca: vcmpe.f32 s16, s0
00653fce: vmrs     apsr_nzcv, fpscr
00653fd2: bhs      #0x65409c
00653fd4: movs     r5, #3
00653fd6: b        #0x65409c
00653fd8: vldr     s0, [sb, #0xc]
00653fdc: vcmpe.f32 s16, s0
00653fe0: vmrs     apsr_nzcv, fpscr
00653fe4: bhs      #0x654098
00653fe6: tst      r1, r6
00653fe8: beq      #0x654096
00653fea: movw     r3, #0x8380
00653fee: movt     r3, #0x66 ; =00668380 '%s There no peak but dropping alot, will turn around'
00653ff2: str      r3, [sp]
00653ff4: mov.w    r3, #0x920
00653ff8: b        #0x654080
00653ffa: cmp.w    sl, #1
00653ffe: bne      #0x654056
00654000: vcmp.f32 s16, s17
00654004: vmrs     apsr_nzcv, fpscr
00654008: bne      #0x654052
0065400a: ldr      r3, [sp, #0x28]
0065400c: add.w    r3, r4, r3, lsl #2
00654010: ldrd     r2, r3, [r3, #0x74]
00654014: cmp      r2, r3
00654016: bne      #0x654052
00654018: ldr      r3, [r4, #0x48]
0065401a: ldr      r2, [sp, #0x34]
0065401c: cmp      r2, r3
0065401e: bge      #0x654026
00654020: ldr      r3, [r4, #0x4c]
00654022: cmp      r2, r3
00654024: bgt      #0x654052
00654026: tst      r1, r6
00654028: beq      #0x65404e
0065402a: movw     r3, #0x82d0
0065402e: movt     r3, #0x66 ; =006682d0 '%s first 3 frame already increase and hit lens end'
00654032: movw     r2, #0x6cd0
00654036: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
0065403a: movs     r1, #3
0065403c: str      r3, [sp]
0065403e: movw     r3, #0x929
00654042: movs     r0, #2
00654044: str      r7, [sp, #4]
00654046: bl       #0x543bf4
0065404a: ldr.w    r1, [r8]
0065404e: movs     r5, #3
00654050: b        #0x654098
00654052: movs     r5, #1
00654054: b        #0x654098
00654056: cmp      r3, #2
00654058: bne      #0x654098
0065405a: cmp.w    sl, #1
0065405e: bne      #0x654098
00654060: vldr     s0, [sb, #0xc]
00654064: vcmpe.f32 s16, s0
00654068: vmrs     apsr_nzcv, fpscr
0065406c: bhs      #0x654098
0065406e: tst      r1, r6
00654070: beq      #0x654096
00654072: movw     r3, #0x8304
00654076: movt     r3, #0x66 ; =00668304 '%s There is noise but dropping alot, will turn around'
0065407a: str      r3, [sp]
0065407c: movw     r3, #0x932
00654080: movw     r2, #0x6cd0
00654084: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
00654088: movs     r1, #3
0065408a: movs     r0, #2
0065408c: str      r7, [sp, #4]
0065408e: bl       #0x543bf4
00654092: ldr.w    r1, [r8]
00654096: movs     r5, #2
00654098: ldrd     r4, sl, [sp, #0x20]
0065409c: tst      r1, r6
0065409e: beq      #0x6540de
006540a0: vcvt.f64.f32 d0, s16
006540a4: movw     r2, #0x6cd0
006540a8: movt     r2, #0x66 ; =00666cd0 '..\\..\\src\\af_single.c'
006540ac: str      r4, [sp, #0x14]
006540ae: vmov     r3, r1, d0
006540b2: str.w    sl, [sp, #0x10]
006540b6: str      r7, [sp, #4]
006540b8: str      r3, [sp, #8]
006540ba: movw     r3, #0x833c
006540be: movt     r3, #0x66 ; =0066833c '%s: fRatio %f, BV %d curHistogram %d!!!'
006540c2: str      r1, [sp, #0xc]
006540c4: movs     r1, #3
006540c6: str      r3, [sp]
006540c8: movw     r3, #0x937
006540cc: movs     r0, #2
006540ce: bl       #0x543bf4
006540d2: mov      r0, r5
006540d4: add      sp, #0x3c
006540d6: vpop     {d8}
006540da: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006540de: mov      r0, r5
006540e0: add      sp, #0x3c
006540e2: vpop     {d8}
006540e6: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
006540ea: trap     
006540ec: movs     r0, r0
006540ee: subs     r7, #0x80
