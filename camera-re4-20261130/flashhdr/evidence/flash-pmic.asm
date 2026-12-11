00405434: ldr      r7, [pc, #0x274] ; =0043756c .rdata:0043756c
00405436: str      r3, [sp, #0x64]
00405438: ldr.w    r3, [r8, #0x30]
0040543c: str      r0, [sp, #0x20]
0040543e: str      r3, [sp, #0x68]
00405440: ldr.w    r3, [r8, #0x28]
00405444: str      r3, [sp, #0x6c]
00405446: ldr.w    r3, [sb]
0040544a: cmp      r1, r3
0040544c: bne      #0x40545e
0040544e: cmp      r1, #2
00405450: bne      #0x405516
00405452: ldrb.w   r2, [r8, #0xe]
00405456: ldrb.w   r3, [sb, #0xe]
0040545a: cmp      r2, r3
0040545c: bls      #0x405516
0040545e: cbz      r1, #0x4054d0
00405460: cmp      r1, #1
00405462: beq      #0x4054c4
00405464: cmp      r1, #2
00405466: beq      #0x4054ac
00405468: cmp      r1, #3
0040546a: bne      #0x405510
0040546c: ldr      r1, [pc, #0x254] ; =0043286c 'Main flash'
0040546e: ldr      r0, [pc, #0x250] ; =004376c0 .rdata:004376c0
00405470: bl       #0x403930
00405474: movs     r2, #4
00405476: ldrb.w   r3, [r8, #0xc]
0040547a: str      r2, [sp, #0x58]
0040547c: cmp      r3, #1
0040547e: it       eq
00405480: moveq    r1, #3
00405482: it       ne
00405484: movne    r1, #2
00405486: movs     r3, #1
00405488: add      r6, sp, #0x60
0040548a: strd     r3, r1, [sp, #0x50]
0040548e: ldm      r6!, {r0, r3, r4, r5}
00405490: mov      r7, sp
00405492: stm      r7!, {r0, r3, r4, r5}
00405494: ldm      r6!, {r0, r3, r4}
00405496: stm      r7!, {r0, r3, r4}
00405498: movs     r0, #1
0040549a: ldr      r3, [sp, #0x20]
0040549c: ldr.w    r4, [sl, #0x10]
004054a0: blx      r4
004054a2: ldrb.w   r3, [r8, #0xd]
004054a6: strb.w   r3, [sb, #0xd]
004054aa: b        #0x405506
004054ac: ldr      r1, [pc, #0x20c] ; =00432860 'Preflash'
004054ae: ldr      r0, [pc, #0x208] ; =00437880 .rdata:00437880
004054b0: bl       #0x403930
004054b4: ldrb.w   r3, [r8, #0xe]
004054b8: cmp      r3, #1
004054ba: beq      #0x4054c0
004054bc: movs     r2, #3
004054be: b        #0x405476
004054c0: movs     r2, #2
004054c2: b        #0x405476
004054c4: ldr      r1, [pc, #0x1ec] ; =0043284c 'Flash prewarning'
004054c6: add.w    r0, r7, #0x14
004054ca: bl       #0x403930
004054ce: b        #0x40550e
004054d0: ldr      r1, [pc, #0x1dc] ; =00432878 'Turn flash off'
004054d2: add.w    r0, r7, #0x34
004054d6: bl       #0x403930
004054da: ldr.w    r3, [sb]
004054de: movs     r0, #1
004054e0: movs     r2, #4
004054e2: movs     r1, #2
004054e4: cmp      r3, #1
004054e6: strd     r0, r1, [sp, #0x50]
004054ea: str      r2, [sp, #0x58]
004054ec: bls      #0x40550e
004054ee: mov      lr, sp
004054f0: add      r7, sp, #0x60
004054f2: ldm      r7!, {r3, r4, r5, r6}
004054f4: stm.w    lr!, {r3, r4, r5, r6}
004054f8: ldm      r7!, {r3, r4, r5}
004054fa: stm.w    lr, {r3, r4, r5}
004054fe: ldr      r3, [sp, #0x20]
00405500: ldr.w    r4, [sl, #0x10]
00405504: blx      r4
00405506: ldr      r7, [pc, #0x1a4] ; =0043756c .rdata:0043756c
00405508: ldr      r6, [pc, #0x19c] ; =0044474c .data:0044474c
0040550a: ldr      r4, [sp, #0x24]
0040c6a0: movs     r3, #0
0040c6a2: str      r3, [sp]
0040c6a4: ldrb     r3, [r2, #9]
0040c6a6: cbz      r3, #0x40c6ca
0040c6a8: movs     r3, #0
0040c6aa: mov      r1, sp
0040c6ac: movs     r0, #0
0040c6ae: strb     r3, [r2, #9]
0040c6b0: bl       #0x40bec8
0040c6b4: cbnz     r0, #0x40c6c0
0040c6b6: ldr      r1, [pc, #0x24] ; =004350cc 'Camflashdrv: Unable to read pmic status after capture!'
0040c6b8: ldr      r0, [pc, #0x1c] ; =00438cc8 .rdata:00438cc8
0040c6ba: bl       #0x403930
0040c6be: b        #0x40c6ca
0040c6c0: mov      r2, sp
0040c6c2: movs     r1, #0x1a
0040c6c4: movs     r0, #0
0040c6c6: bl       #0x406c9c
0040c6ca: adds     r0, r4, #4
0040c6cc: bl       #0x4070b8
0040c6d0: cmp      r0, #0
0040c6d2: bne      #0x40c698
0040c6d4: movs     r0, #0
0040c6d6: b        #0x40c69a
0040c6d8: ldrh     r0, [r1, #0x26]
0040c6da: lsls     r3, r0, #1
0040c6dc: str      r4, [r1, r3]
0040c6de: lsls     r3, r0, #1
0040c6e0: blx      r5
0040c6e2: lsls     r4, r0, #1
0040c6e4: push.w   {r4, r5, r6, r7, fp, lr}
0040c6e8: add.w    fp, sp, #0x10
0040c6ec: bl       #0x4018dc
0040c6f0: sub      sp, #0x14
0040c6f2: ldr      r5, [pc, #0x94] ; =00435afc 'FE000500'
0040c6f4: add      r6, sp, #8
0040c6f6: mov      r7, r2
0040c6f8: ldm.w    r5, {r3, r4}
0040c6fc: stm.w    r6, {r3, r4}
0040c700: ldrb     r3, [r5, #8]
0040c702: str      r0, [sp]
0040c704: strb     r3, [r6, #8]
0040c706: cbz      r0, #0x40c760
0040c708: cbz      r1, #0x40c760
0040c70a: cbz      r7, #0x40c760
0040c70c: ldr      r4, [pc, #0x74] ; =00444b4c .data:00444b4c
0040c70e: movs     r3, #0
0040c710: str      r3, [r4]
0040c712: str      r3, [r4, #4]
0040c714: strb     r3, [r4, #8]
0040c716: bl       #0x40b9cc
0040c71a: cbnz     r0, #0x40c730
0040c71c: ldr      r1, [pc, #0x60] ; =00434230 'Camflashdrv: populate_id_string FAILED'
0040c71e: ldr      r0, [pc, #0x5c] ; =00438c88 .rdata:00438c88
0040c720: bl       #0x403930
0040c724: mov      r1, sp
0040c726: add      r0, sp, #8
0040c728: mov      r2, r7
0040c72a: bl       #0x40734c
0040c72e: b        #0x40c762
0040c730: mov      r1, sp
0040c732: mov      r2, r7
0040c734: mov      r0, r4
0040c736: bl       #0x40734c
0040c73a: cbnz     r0, #0x40c76c
0040c73c: ldr      r5, [pc, #0x38] ; =00438970 .rdata:00438970
0040c73e: ldr      r1, [pc, #0x34] ; =00435b08 'Pmic_GetDfc: failed %s, trying %s'
0040c740: add      r3, sp, #8
0040c742: add.w    r0, r5, #0xa0
0040c746: mov      r2, r4
0040c748: bl       #0x403930
0040c74c: mov      r1, sp
0040c74e: add      r0, sp, #8
0040c750: mov      r2, r7
0040c752: bl       #0x40734c
0040c756: cbnz     r0, #0x40c76c
0040c758: ldr      r1, [pc, #0x14] ; =00434280 'Camflashdrv: failed to get DFC'
0040c75a: mov      r0, r5
0040c75c: bl       #0x403930
0040c760: movs     r0, #0
0040c762: add      sp, #0x14
0040c764: bl       #0x4018f4
0040c768: pop.w    {r4, r5, r6, r7, fp, pc}
0040c76c: movs     r0, #1
0040c76e: b        #0x40c762
0040c770: cmp      r0, r0
0040c772: lsls     r3, r0, #1
0040c774: ldrh     r0, [r1, r4]
0040c776: lsls     r3, r0, #1
0040c778: ldrh     r0, [r6, #0xa]
0040c77a: lsls     r3, r0, #1
0040c77c: ldrh     r0, [r1, #0x24]
0040c77e: lsls     r3, r0, #1
0040c780: tst      r0, r6
0040c782: lsls     r3, r0, #1
0040c784: ldr      r3, [pc, #0x130] ; =00438a60 .rdata:00438a60
0040c786: lsls     r4, r0, #1
0040c788: ldrh     r4, [r7, r3]
0040c78a: lsls     r3, r0, #1
0040c78c: push.w   {r4, r5, r6, fp, lr}
0040c790: add.w    fp, sp, #0xc
0040c794: sub      sp, #0x2c
0040c796: mov      r6, r0
0040c798: movs     r4, #0
0040c79a: mov      r5, r2
0040c79c: cbnz     r6, #0x40c7a2
0040c79e: movs     r0, #0
0040c7a0: b        #0x40c7fe
0040c7a2: cbz      r5, #0x40c7a8
0040c7a4: cmp      r3, #0x12
0040c7a6: bne      #0x40c79e
0040c7a8: ldr      r0, [pc, #0x58] ; =00444b38 .data:00444b38
0040c7aa: movs     r2, #0x12
0040c7ac: movs     r1, #0
0040c7ae: bl       #0x401f44
0040c7b2: ldr      r2, [r6]
0040c7b4: cbz      r2, #0x40c7ec
0040c7b6: cmp      r2, #1
0040c7b8: beq      #0x40c7c6
0040c7ba: ldr      r1, [pc, #0x54] ; =004342c4 'Camflashdrv: unknown test mode'
0040c7bc: ldr      r0, [pc, #0x4c] ; =00438af8 .rdata:00438af8
0040c7be: bl       #0x403930
0040c7c2: movs     r4, #0
0040ba10: adds     r0, #0
0040ba12: cmp      r3, #5
0040ba14: beq      #0x40ba2e
0040ba16: cmp      r3, #6
0040ba18: beq      #0x40ba26
0040ba1a: cmp      r3, #7
0040ba1c: bne      #0x40ba2e
0040ba1e: movs     r3, #0x30
0040ba20: strb     r3, [r4, #4]
0040ba22: movs     r3, #0x37
0040ba24: b        #0x40ba34
0040ba26: movs     r3, #0x30
0040ba28: strb     r3, [r4, #4]
0040ba2a: movs     r3, #0x36
0040ba2c: b        #0x40ba34
0040ba2e: movs     r3, #0x30
0040ba30: strb     r3, [r4, #4]
0040ba32: movs     r3, #0x35
0040ba34: strb     r3, [r4, #5]
0040ba36: movs     r3, #0x30
0040ba38: ldr      r1, [pc, #0x18] ; =004350b8 'PMIC dfc string: %s'
0040ba3a: ldr      r0, [pc, #0x14] ; =00438b58 .rdata:00438b58
0040ba3c: strb     r3, [r4, #6]
0040ba3e: strb     r3, [r4, #7]
0040ba40: movs     r3, #0
0040ba42: mov      r2, r4
0040ba44: strb     r3, [r4, #8]
0040ba46: bl       #0x403930
0040ba4a: movs     r0, #1
0040ba4c: pop.w    {r3, r4, fp, pc}
0040ba50: ldrh     r0, [r3, #0x1a]
0040ba52: lsls     r3, r0, #1
0040ba54: str      r0, [r7, r2]
0040ba56: lsls     r3, r0, #1
0040ba58: ldr      r3, [pc, #0x130] ; =ab029106 
0040ba5a: lsls     r4, r0, #1
0040ba5c: push.w   {r4, fp, lr}
0040ba60: add.w    fp, sp, #4
0040ba64: bl       #0x4018dc
0040ba68: sub      sp, #0x50
0040ba6a: movs     r3, #0
0040ba6c: movs     r1, #0
0040ba6e: movs     r0, #3
0040ba70: str      r3, [sp, #8]
0040ba72: bl       #0x40bb70
0040ba76: cmp      r0, #0
0040ba78: beq      #0x40bb00
0040ba7a: movs     r0, #0
0040ba7c: bl       #0x40bb24
0040ba80: cbz      r0, #0x40bb00
0040ba82: movs     r3, #1
0040ba84: str      r3, [sp, #0x10]
0040ba86: movs     r3, #2
0040ba88: str      r3, [sp, #0x14]
0040ba8a: movs     r3, #1
0040ba8c: strd     r3, r3, [sp, #0x18]
0040ba90: movs     r3, #0
0040ba92: strd     r3, r3, [sp, #0x20]
0040ba96: movs     r3, #1
0040ba98: str      r3, [sp, #0x2c]
0040ba9a: ldr      r0, [pc, #0x84] ; =801a0fa0 
0040ba9c: movs     r3, #0
0040ba9e: str      r3, [sp, #0x28]
0040baa0: movs     r4, #4
0040baa2: add      r3, sp, #8
0040baa4: add      r1, sp, #0x10
0040baa6: movs     r2, #0x20
0040baa8: str      r4, [sp]
0040b8a8: push.w   {r3, r4, fp, lr}
0040b8ac: add.w    fp, sp, #8
0040b8b0: mov      r4, r0
0040b8b2: movs     r3, #0
0040b8b4: movs     r0, #1
0040b8b6: mov      r2, sp
0040b8b8: movs     r1, #0xb
0040b8ba: strb.w   r3, [sp]
0040b8be: bl       #0x406c9c
0040b8c2: ldr      r3, [r4, #4]
0040b8c4: cmp      r3, #2
0040b8c6: beq      #0x40b908
0040b8c8: cmp      r3, #3
0040b8ca: beq      #0x40b8d6
0040b8cc: ldr      r1, [pc, #0x70] ; =004340d8 'Camflashdrv: Unexpected mode, not able to verify pulse lengths!'
0040b8ce: ldr      r0, [pc, #0x6c] ; =00438bb8 .rdata:00438bb8
0040b8d0: bl       #0x403930
0040b8d4: b        #0x40b8de
0040b8d6: ldr      r2, [r4, #0x10]
0040b8d8: cmp.w    r2, #-1
0040b8dc: bne      #0x40b8e2
0040b8de: movs     r0, #0
0040b8e0: b        #0x40b92e
0040b8e2: ldr      r3, [r4]
0040b8e4: cmp      r3, #0
0040b8e6: beq      #0x40b8de
0040b8e8: ldrb.w   r3, [sp]
0040b8ec: cmp      r3, #7
0040b8ee: bne      #0x40b8f6
0040b8f0: movw     r3, #0x2710
0040b8f4: b        #0x40b92a
0040b8f6: mov.w    r3, #0x3e8
0040b8fa: cmp      r2, r3
0040b8fc: blt      #0x40b92a
0040b8fe: movw     r3, #0x9c40
0040b902: cmp      r2, r3
0040b904: ble      #0x40b92c
0040b906: b        #0x40b92a
0040b908: ldrb.w   r3, [sp]
0040b90c: cmp      r3, #7
0040b90e: bne      #0x40b914
0040b910: ldr      r3, [pc, #0x24] ; =00011170 
0040b912: b        #0x40b92a
0040b914: ldr      r2, [r4, #0x10]
0040b916: ldr      r3, [pc, #0x1c] ; =00013880 
0040b918: cmp.w    r2, #-1
0040b91c: beq      #0x40b92a
0040b91e: cmp      r2, r3
0040b920: bgt      #0x40b92a
0040b922: mov.w    r3, #0x3e8
0040b926: cmp      r2, r3
0040b928: bge      #0x40b92c
0040b92a: str      r3, [r4, #0x10]
0040b92c: movs     r0, #1
0040b92e: pop.w    {r3, r4, fp, pc}
0040b932: trap     
0040b934: subs     r0, #0x80
0040b936: movs     r1, r0
0040b938: asrs     r0, r6, #5
0040b93a: movs     r1, r0
0040b93c: ldrh     r0, [r7, #0x1c]
0040b93e: lsls     r3, r0, #1
0040b940: lsrs     r0, r3
0040b942: lsls     r3, r0, #1
0040b944: push.w   {r3, r4, fp, lr}
0040b948: add.w    fp, sp, #8
0040b94c: ldr      r3, [pc, #0x78] ; =004447a8 .data:004447a8
0040b94e: mov      r4, r0
0040b950: ldr      r3, [r3]
0040b952: cmp      r3, #1
0040b954: beq      #0x40b9aa
0040b956: cmp      r3, #3
0040b958: beq      #0x40b966
0040b95a: ldr      r1, [pc, #0x68] ; =00435000 'Camflashdrv: Invalid context used in flash_assist_current_cfg'
0040b95c: ldr      r0, [pc, #0x60] ; =00438b28 .rdata:00438b28
0040b95e: bl       #0x403930
0040b962: movs     r0, #0
0040b964: b        #0x40b9ac
0040b966: movs     r3, #0
0040b968: mov      r2, sp
0040b96a: movs     r1, #0xb
0040b96c: movs     r0, #1
0040b96e: strb.w   r3, [sp]
0040b972: bl       #0x406c9c
0040b976: ldrb.w   r3, [sp]
0040b97a: cmp      r3, #7
0040b97c: beq      #0x40b984
0040b97e: ldr      r1, [pc, #0x3c] ; =00435040 'Camflashdrv: Invalid LED ID in tff_assist_current_cfg'
0040b980: ldr      r0, [pc, #0x34] ; =00438d18 .rdata:00438d18
0040b982: b        #0x40b95e
0040b984: cmp      r4, #0xd
0040b986: beq      #0x40b9a6
0040b988: cmp      r4, #0x14
0040b98a: beq      #0x40b9a2
0040b98c: cmp      r4, #0x1e
0040b98e: beq      #0x40b99e
0040b990: cmp      r4, #0x64
0040b992: beq      #0x40b99a
0040b994: ldr      r1, [pc, #0x1c] ; =00435078 'Camflashdrv: Invalid LED power in tff_ir1_assist_current_cfg'
0040b996: ldr      r0, [pc, #0x18] ; =004389b0 .rdata:004389b0
0040b998: b        #0x40b95e
0040b99a: movs     r0, #0x16
0040b99c: b        #0x40b9ac
0040b99e: movs     r0, #0x17
0040b9a0: b        #0x40b9ac
0040b9a2: movs     r0, #0xf
0040b9a4: b        #0x40b9ac
0040b9a6: movs     r0, #0xa
0040b9a8: b        #0x40b9ac
0040b9aa: movs     r0, #3
0040b9ac: pop.w    {r3, r4, fp, pc}
0040b9b0: ldrh     r0, [r6, #0xc]
0040b9b2: lsls     r3, r0, #1
0040b9b4: str      r0, [r7, r1]
0040b9b6: lsls     r3, r0, #1
0040b9b8: ldrh     r0, [r3, #0x28]
0040b9ba: lsls     r3, r0, #1
0040b9bc: str      r0, [r0, r1]
0040b9be: lsls     r3, r0, #1
0040b9c0: ldrh     r0, [r5, #0x18]
0040b9c2: lsls     r3, r0, #1
0040b9c4: str      r0, [r0, r0]
0040b9c6: lsls     r3, r0, #1
0040b9c8: blx      r5
0040b9ca: lsls     r4, r0, #1
0040b9cc: push.w   {r3, r4, fp, lr}
0040b9d0: add.w    fp, sp, #8
0040b9d4: movs     r3, #0
0040b9d6: mov      r2, sp
0040b9d8: movs     r1, #0x28
0040b9da: movs     r0, #1
0040b9dc: strb.w   r3, [sp]
0040b9e0: bl       #0x406c9c
0040b9e4: ldrb.w   r3, [sp]
0040b9e8: cbnz     r3, #0x40b9f4
0040b9ea: bl       #0x40b7cc
0040b9ee: cbnz     r0, #0x40b9f4
0040b9f0: movs     r0, #0
0040b9f2: b        #0x40ba4c
0040b9f4: ldr      r4, [pc, #0x60] ; =00444b4c .data:00444b4c
0040b9f6: movs     r3, #0x46
0040b9f8: mov      r2, sp
0040b9fa: strb     r3, [r4]
0040b9fc: movs     r3, #0x45
0040b9fe: strb     r3, [r4, #1]
0040ba00: movs     r3, #0x30
0040ba02: strb     r3, [r4, #2]
0040ba04: movs     r1, #0xb
0040ba06: movs     r0, #1
0040ba08: strb     r3, [r4, #3]
0040ba0a: bl       #0x406c9c
