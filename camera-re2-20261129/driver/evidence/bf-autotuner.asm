0052f23c: push.w   {r4, r5, r6, r7, r8, fp, lr}
0052f240: add.w    fp, sp, #0x14
0052f244: sub      sp, #0x24
0052f246: mov      r6, r1
0052f248: movs     r5, #0
0052f24a: mov      r7, r0
0052f24c: cbnz     r6, #0x52f252
0052f24e: movs     r5, #0x14
0052f250: b        #0x52f390
0052f252: ldr      r4, [r7]
0052f254: movs     r3, #0
0052f256: strd     r3, r3, [sp, #0x18]
0052f25a: str      r3, [sp, #0x20]
0052f25c: ldr      r4, [r4]
0052f25e: mov      r3, r2
0052f260: ldr      r2, [pc, #0x180] ; =10300005 
0052f262: add      r1, sp, #0x18
0052f264: mov      r0, r7
0052f266: blx      r4
0052f268: cmp      r0, #0
0052f26a: bne.w    #0x52f390
0052f26e: ldr      r3, [r7]
0052f270: add      r1, sp, #0x18
0052f272: mov      r0, r7
0052f274: ldr      r3, [r3, #4]
0052f276: blx      r3
0052f278: ldr      r4, [r6]
0052f27a: ldr      r1, [pc, #0x11c] ; =81500016 
0052f27c: mov      r8, r0
0052f27e: ldr      r4, [r4, #4]
0052f280: mov      r3, r0
0052f282: movs     r2, #1
0052f284: mov      r0, r6
0052f286: blx      r4
0052f288: mov      r5, r0
0052f28a: cmp      r5, #0
0052f28c: bne.w    #0x52f390
0052f290: ldr      r4, [r6]
0052f292: ldr      r1, [pc, #0x14c] ; =81500024 
0052f294: mov      r3, r8
0052f296: ldr      r4, [r4, #4]
0052f298: movs     r2, #1
0052f29a: mov      r0, r6
0052f29c: blx      r4
0052f29e: mov      r5, r0
0052f2a0: cmp      r5, #0
0052f2a2: bne      #0x52f390
0052f2a4: cmp.w    r8, #0
0052f2a8: beq      #0x52f390
0052f2aa: ldr      r3, [r7]
0052f2ac: add      r1, sp, #0x18
0052f2ae: mov      r0, r7
0052f2b0: ldr      r3, [r3, #8]
0052f2b2: blx      r3
0052f2b4: ldr      r1, [pc, #0x124] ; =00590634 'Bayer focus stats updateNeeded = %d'
0052f2b6: mov      r4, r0
0052f2b8: ldr      r0, [pc, #0x11c] ; =005ef5a4 .rdata:005ef5a4
0052f2ba: mov      r2, r4
0052f2bc: bl       #0x426700
0052f2c0: cmp      r4, #0
0052f2c2: beq      #0x52f390
0052f2c4: movs     r3, #0
0052f2c6: ldr      r4, [r7]
0052f2c8: str      r3, [sp, #8]
0052f2ca: add      r3, sp, #8
0052f2cc: ldr      r2, [pc, #0x104] ; =10400009 
0052f2ce: ldr      r4, [r4, #0xc]
0052f2d0: str      r3, [sp, #4]
0052f2d2: ldr      r3, [pc, #0xfc] ; =10500018 
0052f2d4: movs     r5, #0x24
0052f2d6: add      r1, sp, #0x18
0052f2d8: mov      r0, r7
0052f2da: str      r5, [sp]
0052f2dc: blx      r4
0052f2de: cbz      r0, #0x52f2ec
0052f2e0: ldr      r1, [pc, #0xe8] ; =00590790 'Autotuner: EBayerFocusStatistic GetBlockConfig(EConfig_BayerFocusStatistic_Config) FAILED!!!'
0052f2e2: ldr      r0, [pc, #0xe4] ; =005ef584 .rdata:005ef584
0052f2e4: bl       #0x426700
0052f2e8: movs     r5, #1
0052f2ea: b        #0x52f390
0052f2ec: movs     r3, #0
0052f2ee: ldr      r4, [r7]
0052f2f0: str      r3, [sp, #0xc]
0052f2f2: add      r3, sp, #0xc
0052f2f4: ldr      r2, [pc, #0xcc] ; =1040000b 
0052f2f6: ldr      r4, [r4, #0xc]
0052f2f8: str      r3, [sp, #4]
0052f2fa: ldr      r3, [pc, #0xc4] ; =1050001a 
0052f2fc: add      r1, sp, #0x18
0052f2fe: mov      r0, r7
0052f300: str      r5, [sp]
0052f302: blx      r4
0052f304: cbz      r0, #0x52f30c
0052f306: ldr      r1, [pc, #0xb4] ; =005907f0 'Autotuner: EBayerFocusStatistic GetBlockConfig(EConfig_BayerFocusStatistic_ScaleConfig) FAILED!!!'
0052f308: ldr      r0, [pc, #0xac] ; =005ef724 .rdata:005ef724
0052f30a: b        #0x52f2e4
0052f30c: movs     r3, #0
0052f30e: ldr      r4, [r7]
0052f310: str      r3, [sp, #0x10]
0052f312: add      r3, sp, #0x10
0052f314: ldr      r2, [pc, #0x9c] ; =1040000a 
0052f316: ldr      r4, [r4, #0xc]
0052f318: str      r3, [sp, #4]
0052f31a: ldr      r3, [pc, #0x8c] ; =10500003 
0052f31c: movs     r5, #0x16
0052f31e: add      r1, sp, #0x18
0052f320: mov      r0, r7
0052f322: str      r5, [sp]
0052f324: blx      r4
0052f326: cbz      r0, #0x52f32e
0052f328: ldr      r1, [pc, #0x84] ; =005906d0 'Autotuner: EBayerFocusStatistic GetBlockConfig(EConfig_BayerFocusStatistic_Hpf) FAILED!!!'
0052f32a: ldr      r0, [pc, #0x80] ; =005ef814 .rdata:005ef814
0052f32c: b        #0x52f2e4
0052f32e: ldr      r4, [r7]
0052f330: movs     r3, #0
0052f332: add      r2, sp, #0x14
0052f334: ldr      r4, [r4, #0xc]
0052f336: str      r3, [sp, #0x14]
0052f338: ldr      r3, [pc, #0x6c] ; =10500003 
0052f33a: str      r2, [sp, #4]
0052f33c: ldr      r2, [pc, #0x64] ; =1040000c 
0052f33e: add      r1, sp, #0x18
0052f340: mov      r0, r7
0052f342: str      r5, [sp]
0052f344: blx      r4
0052f346: cbz      r0, #0x52f34e
0052f348: ldr      r1, [pc, #0x54] ; =00590730 'Autotuner: EBayerFocusStatistic GetBlockConfig(EConfig_BayerFocusStatistic_ScaleHpf) FAILED!!!'
0052f34a: ldr      r0, [pc, #0x50] ; =005ef398 .rdata:005ef398
0052f34c: b        #0x52f2e4
0052f34e: ldr      r3, [r6]
0052f350: ldr      r1, [pc, #0x44] ; =81500016 
0052f352: movs     r2, #1
0052f354: ldr      r3, [r3, #0xc]
0052f356: mov      r0, r6
0052f358: blx      r3
0052f35a: ldr      r3, [r6]
0052f35c: ldr      r1, [sp, #8]
0052f35e: mov      r0, r6
0052f360: ldr      r3, [r3, #0x64]
0052f362: blx      r3
0052f364: mov      r5, r0
0052f366: cbnz     r5, #0x52f390
0052f368: ldr      r3, [r6]
0052f36a: ldr      r1, [sp, #0xc]
0052f36c: mov      r0, r6
0052f36e: ldr      r3, [r3, #0x6c]
0052f370: blx      r3
0052f372: mov      r5, r0
0052f374: cbnz     r5, #0x52f390
0052f376: ldr      r3, [r6]
0052f378: ldr      r1, [sp, #0x10]
0052f37a: mov      r0, r6
0052f37c: ldr      r3, [r3, #0x68]
0052f37e: blx      r3
0052f380: mov      r5, r0
0052f382: cbnz     r5, #0x52f390
0052f384: ldr      r3, [r6]
0052f386: ldr      r1, [sp, #0x14]
0052f388: mov      r0, r6
0052f38a: ldr      r3, [r3, #0x70]
0052f38c: blx      r3
0052f38e: mov      r5, r0
0052f390: mov      r0, r5
0052f392: add      sp, #0x24
0052f394: pop.w    {r4, r5, r6, r7, r8, fp, pc}
0052f398: movs     r6, r2
0052f39a: strh     r0, [r2, #0xa]
