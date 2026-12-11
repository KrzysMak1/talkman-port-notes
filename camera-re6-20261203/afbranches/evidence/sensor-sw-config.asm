00414e44: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00414e48: add.w    fp, sp, #0x1c
00414e4c: sub      sp, #0x14
00414e4e: ldr      r1, [pc, #0x368] ; =0042f9fc '-> cam_drv_SMIApp_get_sw_config_settings'
00414e50: mov      r5, r0
00414e52: ldr      r0, [pc, #0x360] ; =00437824 .rdata:00437824
00414e54: movs     r4, #0
00414e56: str      r4, [sp]
00414e58: bl       #0x41f458
00414e5c: ldrb     r6, [r5, #3]
00414e5e: ldr      r1, [pc, #0x350] ; =0042fa28 'cam_drv_SMIApp_get_sw_config_settings number of params %d'
00414e60: ldr      r0, [pc, #0x348] ; =00438b38 .rdata:00438b38
00414e62: mov      r2, r6
00414e64: str      r6, [sp, #0xc]
00414e66: adds     r5, r5, #4
00414e68: bl       #0x41f458
00414e6c: cmp      r6, #0
00414e6e: beq      #0x414f02
00414e70: ldr      r1, [pc, #0x2e4] ; =0083a810 .data:0083a810
00414e72: ldr.w    sl, [pc, #0x2bc] ; =0043f032 .data:0043f032
00414e76: ldr.w    lr, [pc, #0x320] ; =00831ed7 .data:00831ed7
00414e7a: ldr      r7, [pc, #0x2f0] ; =00460d88 .data:00460d88
00414e7c: ldr.w    r8, [pc, #0x2b4] ; =00831ede .data:00831ede
00414e80: mov      sb, r4
00414e82: str      r4, [sp, #4]
00414e84: ldrb     r2, [r5, #2]
00414e86: ldrb     r3, [r5, #1]
00414e88: ldrb     r0, [r5]
00414e8a: orr.w    r4, r3, r2, lsl #8
00414e8e: str      r4, [sp, #0x10]
00414e90: str      r0, [sp, #8]
00414e92: cmp      r0, #5
00414e94: beq.w    #0x415094
00414e98: cmp      r0, #6
00414e9a: beq.w    #0x415078
00414e9e: cmp      r0, #8
00414ea0: beq.w    #0x415040
00414ea4: ble      #0x414eec
00414ea6: cmp      r0, #0xe
00414ea8: ble      #0x414f4e
00414eaa: cmp      r0, #0xf
00414eac: beq      #0x414f26
00414eae: cmp      r0, #0x11
00414eb0: bne      #0x414eec
00414eb2: ldrb     r2, [r5, #3]
00414eb4: cbnz     r2, #0x414ede
00414eb6: ldrb     r2, [r5, #7]
00414eb8: ldrb     r3, [r5, #6]
00414eba: ldr      r1, [pc, #0x2ec] ; =0042fc80 'nvm_parsing_exclusion bitmask 0x%x'
00414ebc: ldr      r0, [pc, #0x2e4] ; =00438178 .rdata:00438178
00414ebe: orr.w    r2, r3, r2, lsl #8
00414ec2: ldrb     r3, [r5, #5]
00414ec4: orr.w    r2, r3, r2, lsl #8
00414ec8: ldrb     r3, [r5, #4]
00414eca: orr.w    r4, r3, r2, lsl #8
00414ece: mov      r2, r4
00414ed0: str      r4, [sp]
00414ed2: bl       #0x41f458
00414ed6: ldr.w    lr, [pc, #0x2c0] ; =00831ed7 .data:00831ed7
00414eda: ldr      r1, [pc, #0x27c] ; =0083a810 .data:0083a810
00414edc: b        #0x414eee
00414ede: ldr      r0, [pc, #0x2c0] ; =004374e4 .rdata:004374e4
00414ee0: ldr      r1, [pc, #0x2b8] ; =0042fc4c '  ERROR! wrong dcc sw config PIXEL_SIZE version %d'
00414ee2: bl       #0x41f458
00414ee6: ldr.w    lr, [pc, #0x2b0] ; =00831ed7 .data:00831ed7
00414eea: ldr      r1, [pc, #0x26c] ; =0083a810 .data:0083a810
00414eec: ldr      r4, [sp]
00414eee: ldr      r3, [sp, #0x10]
00414ef0: add      r5, r3
00414ef2: add.w    r3, sb, #1
00414ef6: uxth.w   sb, r3
00414efa: str.w    sb, [sp, #4]
00414efe: cmp      sb, r6
00414f00: blo      #0x414e84
00414f02: ldr      r1, [pc, #0x290] ; =00432f24 '-> cam_drv_SMIApp_set_parsing_exclusion() bitmap: 0x%x'
00414f04: ldr      r0, [pc, #0x288] ; =0043b048 .rdata:0043b048
00414f06: mov      r2, r4
00414f08: bl       #0x41f458
00414f0c: ldr      r3, [pc, #0x27c] ; =00831fe4 .data:00831fe4
00414f0e: ldr      r1, [pc, #0x278] ; =00432f5c '<- cam_drv_SMIApp_set_parsing_exclusion()'
00414f10: ldr      r0, [pc, #0x270] ; =0043b008 .rdata:0043b008
00414f12: str      r4, [r3]
00414f14: bl       #0x41f458
00414f18: ldr      r1, [pc, #0x264] ; =0042fca4 '<- cam_drv_SMIApp_get_sw_config_settings'
00414f1a: ldr      r0, [pc, #0x260] ; =00437b44 .rdata:00437b44
00414f1c: add      sp, #0x14
00414f1e: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00414f22: b.w      #0x41f458
00414f26: ldrb     r2, [r5, #3]
00414f28: cbnz     r2, #0x414f4a
00414f2a: ldrb     r2, [r5, #5]
00414f2c: ldrb     r3, [r5, #4]
00414f2e: ldr      r0, [pc, #0x248] ; =004380b8 .rdata:004380b8
00414f30: orr.w    r1, r3, r2, lsl #8
00414f34: ldrb     r2, [r5, #7]
00414f36: ldrb     r3, [r5, #6]
00414f38: strh     r1, [r7, #0xc]
00414f3a: orr.w    r3, r3, r2, lsl #8
00414f3e: mov      r2, r1
00414f40: ldr      r1, [pc, #0x230] ; =0042fc30 'Pixel Size (x1000): %d x %d'
00414f42: strh     r3, [r7, #0xe]
00414f44: bl       #0x41f458
00414f48: b        #0x414ee6
00414f4a: ldr      r0, [pc, #0x224] ; =00439fa8 .rdata:00439fa8
00414f4c: b        #0x414ee0
00414f4e: ldrb     r2, [r5, #3]
00414f50: cmp      r2, #0
00414f52: bne      #0x41503a
00414f54: ldrb     r2, [r5, #7]
00414f56: ldrb     r3, [r5, #6]
00414f58: rsb      sb, r0, r0, lsl #3
00414f5c: add.w    sl, r1, sb, lsl #2
00414f60: orr.w    r2, r3, r2, lsl #8
00414f64: ldrb     r3, [r5, #5]
00414f66: orr.w    r2, r3, r2, lsl #8
00414f6a: ldrb     r3, [r5, #4]
00414f6c: orr.w    r3, r3, r2, lsl #8
00414f70: str      r3, [sl, #-0xfc]
00414f74: ldrb.w   r8, [r5, #8]
00414f78: movs     r3, #0
00414f7a: cmp.w    r8, #0
00414f7e: beq      #0x414fde
00414f80: add.w    r4, r1, sb, lsl #2
00414f84: ldr      lr, [r4, #-0xf8]
00414f88: movs     r7, #0
00414f8a: movs     r0, #1
00414f8c: add.w    r3, r3, r3, lsl #2
00414f90: adds     r1, r3, r5
00414f92: ldrb     r2, [r1, #0xd]
00414f94: ldrb     r3, [r1, #0xc]
00414f96: ldrb     r6, [r1, #9]
00414f98: orr.w    r2, r3, r2, lsl #8
00414f9c: ldrb     r3, [r1, #0xb]
00414f9e: orr.w    r2, r3, r2, lsl #8
00414fa2: ldrb     r3, [r1, #0xa]
00414fa4: orr.w    r2, r3, r2, lsl #8
00414fa8: lsl.w    r3, r0, r6
00414fac: orr.w    lr, lr, r3
00414fb0: str      lr, [r4, #-0xf8]
00414fb4: cbnz     r6, #0x414fbc
00414fb6: str      r2, [r4, #-0xf4]
00414fba: b        #0x414fce
00414fbc: cmp      r6, #1
00414fbe: bne      #0x414fc6
00414fc0: str      r2, [r4, #-0xf0]
00414fc4: b        #0x414fce
00414fc6: cmp      r6, #2
00414fc8: bne      #0x414fce
00414fca: str      r2, [r4, #-0xec]
00414fce: adds     r3, r7, #1
00414fd0: uxth     r3, r3
00414fd2: mov      r7, r3
00414fd4: cmp      r3, r8
00414fd6: blo      #0x414f8c
00414fd8: ldrd     r0, r6, [sp, #8]
00414fdc: ldr      r7, [pc, #0x18c] ; =00460d88 .data:00460d88
00414fde: ldr      r1, [pc, #0x188] ; =0042fb74 'Conditional config set %d:'
00414fe0: sub.w    r2, r0, #8
00414fe4: ldr      r0, [pc, #0x17c] ; =004389f8 .rdata:004389f8
00414fe6: bl       #0x41f458
00414fea: ldr      r2, [sl, #-0xfc]
00414fee: ldr      r1, [pc, #0x170] ; =0042fb90 '   mode mask 0x%x:'
00414ff0: ldr      r0, [pc, #0x168] ; =00437f58 .rdata:00437f58
00414ff2: bl       #0x41f458
00414ff6: ldr      r3, [pc, #0x160] ; =0083a810 .data:0083a810
00414ff8: ldr      r1, [pc, #0x158] ; =0042fba4 '   critetia mask 0x%x:'
00414ffa: ldr      r0, [pc, #0x154] ; =00437a34 .rdata:00437a34
00414ffc: add.w    r4, r3, sb, lsl #2
00415000: ldr      r2, [r4, #-0xf8]
00415004: bl       #0x41f458
00415008: ldr      r2, [r4, #-0xf4]
0041500c: ldr      r1, [pc, #0x13c] ; =0042fbbc '   exposure %d:'
0041500e: ldr      r0, [pc, #0x138] ; =004372f4 .rdata:004372f4
00415010: bl       #0x41f458
00415014: ldr      r2, [r4, #-0xf0]
00415018: ldr      r1, [pc, #0x128] ; =0042fbcc '   gain x100 %d:'
0041501a: ldr      r0, [pc, #0x124] ; =00437194 .rdata:00437194
0041501c: bl       #0x41f458
00415020: ldr      r2, [r4, #-0xec]
00415024: ldr      r1, [pc, #0x114] ; =0042fbe0 '   temperature %d:'
00415026: ldr      r0, [pc, #0x110] ; =00437174 .rdata:00437174
00415028: bl       #0x41f458
0041502c: ldr.w    r8, [pc, #0x104] ; =00831ede .data:00831ede
00415030: ldr.w    sb, [sp, #4]
00415034: ldr.w    sl, [pc, #0xf8] ; =0043f032 .data:0043f032
00415038: b        #0x414ee6
0041503a: ldr      r1, [pc, #0xf0] ; =0042fbf4 '  ERROR! wrong dcc sw config conditional config version %d'
0041503c: ldr      r0, [pc, #0xe8] ; =00438988 .rdata:00438988
0041503e: b        #0x414ee2
00415040: ldrb     r2, [r5, #3]
00415042: cbnz     r2, #0x415072
00415044: ldrb     r3, [r5, #5]
00415046: ldrsb.w  r2, [r5, #4]
0041504a: ldr      r1, [pc, #0xd8] ; =0042faf4 'Temperature offset: %d'
0041504c: strb.w   r3, [sl]
00415050: ldrb     r3, [r5, #6]
00415052: ldr      r0, [pc, #0xcc] ; =00437cc0 .rdata:00437cc0
00415054: strb.w   r2, [lr]
00415058: strb     r3, [r7, #0xa]
0041505a: bl       #0x41f458
0041505e: ldrb.w   r2, [sl]
00415062: ldr      r1, [pc, #0xb8] ; =0042fb0c 'Temperature multiplier: %d'
00415064: ldr      r0, [pc, #0xb0] ; =00439028 .rdata:00439028
00415066: bl       #0x41f458
0041506a: ldrb     r2, [r7, #0xa]
0041506c: ldr      r1, [pc, #0xa4] ; =0042fb28 'Temperature divider: %d'
0041506e: ldr      r0, [pc, #0xa0] ; =00438088 .rdata:00438088
00415070: b        #0x414ee2
00415072: ldr      r1, [pc, #0x98] ; =0042fb40 '  ERROR! wrong dcc sw config temperature version %d'
00415074: ldr      r0, [pc, #0x90] ; =004396f8 .rdata:004396f8
00415076: b        #0x414ee2
00415078: ldrb     r2, [r5, #3]
0041507a: cbnz     r2, #0x41508e
0041507c: ldrb     r2, [r5, #4]
0041507e: ldrb     r3, [r5, #5]
00415080: movs     r1, #0x64
00415082: ldr      r0, [pc, #0x80] ; =004375f4 .rdata:004375f4
00415084: mla      r2, r2, r1, r3
00415088: ldr      r1, [pc, #0x74] ; =0042faac 'Focal Length x 100: %d'
0041508a: strh     r2, [r7]
0041508c: b        #0x414ee2
0041508e: ldr      r1, [pc, #0x6c] ; =0042fac4 '  ERROR! wrong dcc sw config focal version %d'
00415090: ldr      r0, [pc, #0x64] ; =00437024 .rdata:00437024
00415092: b        #0x414ee2
00415094: ldrb     r2, [r5, #3]
00415096: cbnz     r2, #0x4150e2
00415098: ldrb     r3, [r5, #4]
0041509a: strb.w   r3, [r8]
0041509e: cmp      r3, #3
004150a0: bls      #0x4150a8
004150a2: movs     r3, #3
004150a4: strb.w   r3, [r8]
004150a8: movs     r1, #0
004150aa: cmp      r3, #0
004150ac: beq.w    #0x414eea
004150b0: movs     r4, #0
004150b2: mov.w    sl, #0x64
004150b6: add.w    r3, r5, r1, lsl #1
004150ba: ldrb     r2, [r3, #5]
004150bc: ldrb     r3, [r3, #6]
004150be: ldr      r0, [pc, #0x34] ; =00439538 .rdata:00439538
004150c0: mla      r2, r2, sl, r3
004150c4: mov      r3, r7
004150c6: adds     r3, r3, #4
004150c8: strh.w   r2, [r3, r1, lsl #1]
004150cc: ldr      r1, [pc, #0x20] ; =0042fa64 'F number x 100: %d'
004150ce: bl       #0x41f458
004150d2: adds     r3, r4, #1
004150d4: uxth     r1, r3
004150d6: ldrb.w   r3, [r8]
004150da: mov      r4, r1
004150dc: cmp      r1, r3
004150de: blo      #0x4150b6
004150e0: b        #0x415034
004150e2: ldr      r1, [pc, #8] ; =0042fa78 '  ERROR! wrong dcc sw config f number version %d'
004150e4: ldr      r0, [pc, #0] ; =00437a04 .rdata:00437a04
004150e6: b        #0x414ee2
004150e8: ldrb     r4, [r0, #8]
004150ea: lsls     r3, r0, #1
