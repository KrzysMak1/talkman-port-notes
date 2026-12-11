0040a3c0: ldr      r2, [r1, #4]
0040a3c2: ldr      r3, [pc, #8] ; =0002e504 
0040a3c4: str      r2, [r0, r3]
0040a3c6: movs     r0, #1
0040a3c8: pop.w    {fp, pc}
0040a3cc: b        #0x409dd8
0040a3ce: movs     r2, r0
0040a3d0: b        #0x409dd4
0040a3d2: movs     r2, r0
0040a3d4: push.w   {r2, r3, r4, r5, r6, r7, fp, lr}
0040a3d8: add.w    fp, sp, #0x18
0040a3dc: ldr      r7, [pc, #0xd4] ; =00460d4c .data:00460d4c
0040a3de: mov      r4, r1
0040a3e0: ldr      r1, [pc, #0xcc] ; =00428180 'SMIApp_ConfigOisMasterControl()'
0040a3e2: ldr      r5, [r7]
0040a3e4: mov      r6, r0
0040a3e6: ldr      r0, [pc, #0xc4] ; =00435f84 .rdata:00435f84
0040a3e8: str      r5, [sp]
0040a3ea: bl       #0x41f458
0040a3ee: ldr      r3, [pc, #0xb8] ; =008390c8 .data:008390c8
0040a3f0: ldr      r3, [r3, #0x1c]
0040a3f2: cbz      r3, #0x40a470
0040a3f4: ldr      r3, [r3]
0040a3f6: cmp      r3, #1
0040a3f8: bne      #0x40a470
0040a3fa: ldr      r3, [pc, #0xa8] ; =0002b7f8 
0040a3fc: ldr      r1, [r6, r3]
0040a3fe: ldr      r3, [pc, #0xa0] ; =0002b77c 
0040a400: ldr      r3, [r6, r3]
0040a402: cmp      r1, r3
0040a404: bhs      #0x40a462
0040a406: add      r2, sp, #4
0040a408: movs     r3, #0
0040a40a: mov      r0, r6
0040a40c: bl       #0x40ae9c
0040a410: cbnz     r0, #0x40a416
0040a412: movs     r0, #0
0040a414: b        #0x40a46c
0040a416: cbnz     r4, #0x40a41c
0040a418: movs     r5, #3
0040a41a: b        #0x40a430
0040a41c: ldr      r3, [sp, #4]
0040a41e: cmp      r3, #9
0040a420: beq      #0x40a42e
0040a422: cmp      r3, #8
0040a424: beq      #0x40a42e
0040a426: cmp      r3, #7
0040a428: beq      #0x40a42e
0040a42a: cmp      r3, #5
0040a42c: bne      #0x40a432
0040a42e: movs     r5, #2
0040a430: str      r5, [sp]
0040a432: ldr      r2, [r7]
0040a434: cmp      r5, r2
0040a436: beq      #0x40a462
0040a438: ldr      r1, [pc, #0x60] ; =004281a0 'SMIApp_ConfigOisMasterControl: OIS Mode changing from %d to %d'
0040a43a: ldr      r0, [pc, #0x5c] ; =00435ae0 .rdata:00435ae0
0040a43c: mov      r3, r5
0040a43e: bl       #0x41f458
0040a442: mov      r0, sp
0040a444: movs     r2, #0
0040a446: movs     r1, #0
0040a448: bl       #0x40b3c4
0040a44c: mov      r2, r0
0040a44e: cbz      r2, #0x40a45a
0040a450: ldr      r1, [pc, #0x40] ; =004281e0 'SMIApp_ConfigOisMasterControl: configuring OIS failed with error code = %d'
0040a452: ldr      r0, [pc, #0x3c] ; =00436278 .rdata:00436278
0040a454: bl       #0x41f458
0040a458: b        #0x40a412
0040a45a: ldr      r3, [sp]
0040a45c: cmp      r5, r3
0040a45e: bne      #0x40a462
0040a460: str      r3, [r7]
0040a462: ldr      r3, [pc, #0x28] ; =0002e740 
0040a464: strb     r4, [r6, r3]
0040a466: ldr      r3, [pc, #0x20] ; =008390e8 .data:008390e8
0040a468: strb     r4, [r3, #8]
0040a46a: movs     r0, #1
0040a46c: pop.w    {r2, r3, r4, r5, r6, r7, fp, pc}
0040a470: cmp      r4, #1
0040a472: bne      #0x40a46a
0040a474: ldr      r1, [pc, #0xc] ; =00428230 'SMIApp_ConfigOisMasterControl(): OIS ON requested for camera with no OIS support.'
0040a476: ldr      r0, [pc, #8] ; =00435be0 .rdata:00435be0
0040a478: bl       #0x41f458
0040a47c: b        #0x40a412
0040a47e: trap     
0040a480: ldrh     r0, [r4, r7]
0040a482: lsls     r3, r0, #1
0040a484: strh     r0, [r6, #0x10]
0040a486: lsls     r2, r0, #1
0040a488: str      r0, [sp, #0x3a0]
0040a48a: lsls     r3, r0, #2
0040a48c: b        #0x40a310
0040a48e: movs     r2, r0
0040a490: str      r0, [r7, #0x24]
0040a492: lsls     r3, r0, #1
0040a494: strh     r0, [r4, #0xe]
0040a496: lsls     r2, r0, #1
0040a498: ldrh     r0, [r4, r3]
0040a49a: lsls     r3, r0, #1
0040a49c: strh     r0, [r4, #0xc]
0040a49e: lsls     r2, r0, #1
