004061b0: movs     r0, #0x82
004061b2: ldr      r3, [pc, #0xc4] ; =0002ceec 
004061b4: str      r2, [r6, r3]
004061b6: ldrh.w   r3, [r6, #0x4e]
004061ba: ldr      r2, [r6, #0x50]
004061bc: str      r3, [sp]
004061be: ldrh.w   r3, [r6, #0x4c]
004061c2: bl       #0x41f458
004061c6: ldr      r1, [sp, #0x10]
004061c8: ldr      r3, [r6, #0x50]
004061ca: ldr      r2, [pc, #0xa8] ; =00831ea8 .data:00831ea8
004061cc: str.w    r3, [sb]
004061d0: ldrh.w   r3, [r6, #0x4c]
004061d4: strh.w   r3, [sb, #4]
004061d8: ldrh.w   r3, [r6, #0x4e]
004061dc: strh.w   r3, [sb, #6]
004061e0: ldrh     r3, [r5, #4]
004061e2: strh     r3, [r7, #0x18]
004061e4: ldrh     r3, [r5, #6]
004061e6: strh     r3, [r7]
004061e8: ldr      r3, [r5]
004061ea: str      r3, [r2]
004061ec: ldr      r3, [r5, #0x10]
004061ee: cmp      r3, #2
004061f0: beq      #0x4061f6
004061f2: movs     r3, #0
004061f4: strb     r3, [r4]
004061f6: ldr      r3, [pc, #0x78] ; =0002e740 
004061f8: ldrb     r3, [r6, r3]
004061fa: cmp      r3, #1
004061fc: bne      #0x406248
004061fe: cbnz     r1, #0x40621a
00406200: ldrb     r3, [r5, #0xb]
00406202: cbz      r3, #0x40620a
00406204: mov.w    r8, #0
00406208: b        #0x406216
0040620a: ldr      r1, [pc, #0x60] ; =00425674 'NIPS requested OIS state OFF'
0040620c: ldr      r0, [pc, #0x58] ; =00436268 .rdata:00436268
0040620e: bl       #0x41f458
00406212: mov.w    r8, #3
00406216: str.w    r8, [sp, #0x14]
0040621a: ldr      r4, [pc, #0x48] ; =00460d4c .data:00460d4c
0040621c: ldr      r2, [r4]
0040621e: cmp      r8, r2
00406220: beq      #0x406248
00406222: ldr      r1, [pc, #0x3c] ; =00425694 'SMIApp_UpdateAECResults: OIS Mode changing from %d to %d'
00406224: ldr      r0, [pc, #0x34] ; =00436228 .rdata:00436228
00406226: mov      r3, r8
00406228: bl       #0x41f458
0040622c: add      r0, sp, #0x14
0040622e: movs     r2, #0
00406230: movs     r1, #0
00406232: bl       #0x40b3c4
00406236: mov      r2, r0
00406238: cbz      r2, #0x406240
0040623a: ldr      r1, [pc, #0x1c] ; =004256d0 'SMIApp_UpdateAECResults: configuring OIS failed with error code = %d'
0040623c: ldr      r0, [pc, #0x14] ; =00436790 .rdata:00436790
0040623e: b        #0x405e98
00406240: ldr      r3, [sp, #0x14]
00406242: cmp      r8, r3
00406244: bne      #0x406248
00406246: str      r3, [r4]
00406248: movs     r0, #1
0040624a: add      sp, #0x88
0040624c: bl       #0x40152c
00406250: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00406254: str      r0, [r2, #0x78]
00406256: lsls     r3, r0, #1
00406258: ldrsb    r0, [r2, r3]
0040625a: lsls     r2, r0, #1
0040625c: str      r0, [r5, #0x20]
0040625e: lsls     r3, r0, #1
00406260: ldrsb    r4, [r2, r2]
00406262: lsls     r2, r0, #1
00406264: lsrs     r4, r1, #0x15
00406266: lsls     r6, r0, #1
00406268: str      r0, [r5, #0x24]
0040626a: lsls     r3, r0, #1
0040626c: ldrsb    r4, [r6, r1]
0040626e: lsls     r2, r0, #1
00406270: b        #0x4060f4
00406272: movs     r2, r0
00406274: subs     r0, r5, #2
00406276: lsls     r3, r0, #2
00406278: ldm      r6, {r2, r3, r5, r6, r7}
0040627a: movs     r2, r0
0040627c: str      r4, [r6, #0x44]
0040627e: lsls     r3, r0, #1
