0040e12e: ldr      r2, [r4]
0040e130: cmp      r2, #0x10
0040e132: bhi.w    #0x40e9d4
0040e136: tbh      [pc, r2, lsl #1]
0040e13a: movs     r1, r2
0040e13c: movs     r0, r5
0040e13e: movs     r3, r7
0040e140: lsls     r2, r1, #0x11
0040e142: lsls     r0, r3, #2
0040e144: lsls     r2, r3, #3
0040e146: lsls     r1, r0, #5
0040e148: lsls     r0, r6, #5
0040e14a: lsls     r7, r3, #6
0040e14c: lsls     r2, r7, #7
0040e14e: lsls     r6, r1, #1
0040e150: lsls     r5, r1, #0x11
0040e152: lsls     r7, r1, #0xf
0040e154: lsls     r5, r2, #9
0040e156: lsls     r0, r5, #9
0040e158: lsls     r5, r6, #9
0040e15a: lsls     r5, r0, #0xa
0040e15c: ldr.w    r1, [pc, #0x9c0] ; =0042ae3c '  OIS VF ON'
0040e160: ldr.w    r0, [pc, #0x9b8] ; =00437ef8 .rdata:00437ef8
0040e164: bl       #0x41f458
0040e168: ldr.w    r3, [sb, #0x88]
0040e16c: cmp      r3, #0
0040e16e: beq.w    #0x40e9de
0040e172: ldr.w    r1, [pc, #0x9a4] ; =0042ae48 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_ON_VF block register settings!'
0040e176: ldr.w    r0, [pc, #0x99c] ; =004398c8 .rdata:004398c8
0040e17a: bl       #0x41f458
0040e17e: movs     r0, #0x11
0040e180: bl       #0x4138dc
0040e184: orrs     r7, r0
0040e186: b.w      #0x40e9de
0040e18a: ldr.w    r1, [pc, #0x984] ; =0042ae94 '  OIS Still ON'
0040e18e: ldr.w    r0, [pc, #0x97c] ; =004386c8 .rdata:004386c8
0040e192: bl       #0x41f458
0040e196: ldr.w    r3, [sb, #0x98]
0040e19a: cmp      r3, #0
0040e19c: beq.w    #0x40e9de
0040e1a0: ldr.w    r1, [pc, #0x964] ; =0042aea8 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_ON_STILL block register settings!'
0040e1a4: ldr.w    r0, [pc, #0x95c] ; =00437714 .rdata:00437714
0040e1a8: bl       #0x41f458
0040e1ac: movs     r0, #0x13
0040e1ae: b        #0x40e180
0040e1b0: ldr.w    r1, [pc, #0x94c] ; =0042aef8 '  OIS Video ON'
0040e1b4: ldr.w    r0, [pc, #0x944] ; =004376c4 .rdata:004376c4
0040e1b8: bl       #0x41f458
0040e1bc: ldr.w    r3, [sb, #0x90]
0040e1c0: cmp      r3, #0
0040e1c2: beq.w    #0x40e9de
0040e1c6: ldr.w    r1, [pc, #0x930] ; =0042af08 'DCC: Applying CAM_DRV_DCC_REGISTER_BLOCK_OIS_ON_VIDEO block register settings!'
0040e1ca: ldr.w    r0, [pc, #0x928] ; =00438278 .rdata:00438278
0040e1ce: bl       #0x41f458
0040e1d2: movs     r0, #0x12
0040e1d4: b        #0x40e180
0040e1d6: ldr.w    r1, [pc, #0x918] ; =0042af58 '  OIS Blurred'
0040e1da: ldr.w    r0, [pc, #0x910] ; =00438858 .rdata:00438858
0040e1de: bl       #0x41f458
0040e1e2: movs     r0, #1
0040e1e4: bl       #0x41c074
0040e1e8: movs     r3, #1
0040e1ea: strb.w   r3, [sp, #8]
0040e1ee: add      r3, sp, #8
0040e1f0: str      r3, [sp, #4]
0040e1f2: movs     r4, #0
0040e1f4: movs     r3, #1
0040e1f6: movs     r2, #2
0040e1f8: mov.w    r1, #0x520
0040e1fc: movs     r0, #0x7c
0040e1fe: str      r4, [sp]
0040e200: bl       #0x40b5f4
0040e204: bl       #0x416320
0040e208: movs     r3, #1
0040e20a: strb.w   r3, [sp, #8]
0040e20e: add      r3, sp, #8
0040e210: str      r3, [sp, #4]
0040e212: movs     r3, #1
0040e214: movs     r2, #2
0040e216: movw     r1, #0x523
0040e21a: movs     r0, #0x7c
0040e21c: str      r4, [sp]
0040e21e: bl       #0x40b5f4
0040e222: bl       #0x416320
0040e226: movs     r3, #0x94
0040e228: strb.w   r3, [sp, #8]
0040e22c: add      r3, sp, #8
0040e22e: str      r3, [sp, #4]
0040e230: movs     r3, #1
0040e232: movs     r2, #2
0040e234: movw     r1, #0x525
0040e238: movs     r0, #0x7c
0040e23a: str      r4, [sp]
0040e23c: bl       #0x40b5f4
0040e240: bl       #0x416320
0040e244: movs     r3, #2
0040e246: strb.w   r3, [sp, #8]
0040e24a: add      r3, sp, #8
0040e24c: str      r3, [sp, #4]
0040e24e: movs     r3, #1
0040e250: movs     r2, #2
0040e252: movs     r0, #0x7c
0040e254: mov.w    r1, #0x520
0040e258: str      r4, [sp]
0040e25a: bl       #0x40b5f4
0040e25e: mov      r7, r0
0040e260: movw     r0, #0x1388
0040e264: bl       #0x40b88c
0040e268: b        #0x40e9de
0040e26a: cmp.w    sl, #0
0040e26e: beq      #0x40e298
0040e270: ldrsb.w  r2, [sl]
0040e274: ldr.w    r1, [pc, #0x870] ; =0042af68 '  OIS Manual X: 0x%x input'
0040e278: ldr.w    r0, [pc, #0x868] ; =00437394 .rdata:00437394
0040e27c: bl       #0x41f458
0040e280: movs     r4, #0
0040e282: movs     r3, #1
0040e284: movs     r2, #2
0040e286: movs     r0, #0x7c
0040e288: movw     r1, #0x526
0040e28c: str      r4, [sp]
0040e28e: str.w    sl, [sp, #4]
0040e292: bl       #0x40b5f4
0040e296: b        #0x40e29a
0040e298: movs     r4, #0
0040e29a: cmp.w    r8, #0
0040e29e: beq      #0x40e2c4
0040e2a0: ldrsb.w  r2, [r8]
0040e2a4: ldr.w    r1, [pc, #0x838] ; =0042af84 '  OIS Manual Y: 0x%x input'
0040e2a8: ldr.w    r0, [pc, #0x830] ; =004381f8 .rdata:004381f8
0040e2ac: bl       #0x41f458
0040e2b0: movs     r3, #1
0040e2b2: movs     r2, #2
0040e2b4: movs     r0, #0x7c
