0040734c: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00407350: add.w    fp, sp, #0x1c
00407354: bl       #0x4018dc
00407358: sub      sp, #0x78
0040735a: ldr      r7, [pc, #0xf8] ; =00433f6c '\\SystemRoot\\System32\\Drivers\\'
0040735c: add.w    lr, sp, #8
00407360: mov      sl, r2
00407362: ldm      r7!, {r3, r4, r5, r6}
00407364: stm.w    lr!, {r3, r4, r5, r6}
00407368: ldm.w    r7, {r3, r4, r5}
0040736c: stm.w    lr, {r3, r4, r5}
00407370: mov      r8, r1
00407372: mov      sb, r0
00407374: mvn      r6, #0x80000000
00407378: mov      r4, r6
0040737a: add      r5, sp, #8
0040737c: ldrh     r3, [r7, #0xc]
0040737e: strh.w   r3, [lr, #0xc]
00407382: ldrsb    r3, [r5], #1
00407386: cbz      r3, #0x40738c
00407388: subs     r4, r4, #1
0040738a: bne      #0x407382
0040738c: cbz      r4, #0x4073c6
0040738e: mov.w    r3, #-0x80000000
00407392: subs     r3, r3, #2
00407394: subs     r2, r6, r4
00407396: cmp      r2, r3
00407398: bls      #0x4073a2
0040739a: movs     r3, #0
0040739c: strb.w   r3, [sp, #0x28]
004073a0: b        #0x4073c6
004073a2: movs     r0, #0x50
004073a4: subs     r4, r2, r0
004073a6: add      r2, sp, #8
004073a8: add      r3, sp, #0x28
004073aa: add      r1, sp, #0x28
004073ac: subs     r2, r2, r3
004073ae: adds     r3, r4, r0
004073b0: beq      #0x4073be
004073b2: ldrsb    r3, [r2, r1]
004073b4: cbz      r3, #0x4073be
004073b6: strb     r3, [r1]
004073b8: adds     r1, r1, #1
004073ba: subs     r0, r0, #1
004073bc: bne      #0x4073ae
004073be: cbnz     r0, #0x4073c2
004073c0: subs     r1, r1, #1
004073c2: movs     r3, #0
004073c4: strb     r3, [r1]
004073c6: add      r0, sp, #0x28
004073c8: mov      r1, sb
004073ca: bl       #0x4036f4
004073ce: ldr      r1, [pc, #0x80] ; =00433f8c '.dfc'
004073d0: add      r0, sp, #0x28
004073d2: bl       #0x4036f4
004073d6: add      r0, sp, #0x28
004073d8: mov      r1, r8
004073da: bl       #0x403ca0
004073de: cbnz     r0, #0x40742e
004073e0: ldr.w    r3, [r8]
004073e4: ldr      r4, [pc, #0x64] ; =00438000 .rdata:00438000
004073e6: ldr      r1, [pc, #0x60] ; =00433f94 'DFC size: %d'
004073e8: ldrb     r2, [r3, #2]
004073ea: ldrb     r3, [r3, #1]
004073ec: add.w    r0, r4, #0xe0
004073f0: orr.w    r2, r3, r2, lsl #8
004073f4: str.w    r2, [sl]
004073f8: bl       #0x403930
004073fc: ldr.w    r2, [r8]
00407400: mov      r0, r4
00407402: ldrsb.w  r3, [r2, #0xb]
00407406: ldrb     r1, [r2, #9]
00407408: str      r3, [sp]
0040740a: ldrsb.w  r3, [r2, #0xa]
0040740e: ldrb     r2, [r2, #8]
00407410: orr.w    r2, r2, r1, lsl #8
00407414: ldr      r1, [pc, #0x2c] ; =00433fa4 'DFC date: %d/%d/%d'
00407416: bl       #0x403930
0040741a: ldr.w    r3, [sl]
0040741e: cmp.w    r3, #0x1000
00407422: ble      #0x40743a
00407424: ldr      r1, [pc, #0x18] ; =00433fb8 'Camflashdrv: DFC file size exceeds the allowed limit!'
00407426: add.w    r0, r4, #0x40
0040742a: bl       #0x403930
0040742e: movs     r0, #0
00407430: add      sp, #0x78
00407432: bl       #0x4018f4
00407436: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0040743a: movs     r0, #1
0040743c: b        #0x407430
0040743e: trap     
00407440: subs     r7, #0xb8
00407442: lsls     r3, r0, #1
00407444: subs     r7, #0xa4
00407446: lsls     r3, r0, #1
00407448: subs     r7, #0x94
0040744a: lsls     r3, r0, #1
0040744c: strh     r0, [r0]
0040744e: lsls     r3, r0, #1
00407450: subs     r7, #0x8c
00407452: lsls     r3, r0, #1
00407454: subs     r7, #0x6c
00407456: lsls     r3, r0, #1
00407458: push.w   {r2, r3, r4, r5, fp, lr}
0040745c: add.w    fp, sp, #0x10
00407460: movs     r3, #0
00407462: mov      r2, sp
00407464: movs     r1, #0x28
00407466: movs     r0, #1
00407468: strb.w   r3, [sp]
0040746c: bl       #0x406c9c
00407470: ldrb.w   r3, [sp]
00407474: cbz      r3, #0x407480
00407476: ldr      r1, [pc, #0xf0] ; =0043401c 'store_driver_data: data already stored'
00407478: ldr      r0, [pc, #0xd8] ; =00438140 .rdata:00438140
0040747a: bl       #0x403930
0040747e: b        #0x407546
00407480: ldr      r3, [pc, #0xe0] ; =004449f5 .data:004449f5
00407482: ldrb     r0, [r3]
00407484: bl       #0x40580c
00407488: cbnz     r0, #0x40748e
0040748a: movs     r0, #0
0040748c: b        #0x407548
0040748e: mov      r2, sp
00407490: movs     r1, #0x29
00407492: movs     r0, #2
00407494: bl       #0x406c9c
00407498: mov      r2, sp
0040749a: movs     r1, #0x2b
0040749c: movs     r0, #0
0040749e: bl       #0x406c9c
004074a2: bl       #0x4077cc
004074a6: cbnz     r0, #0x4074b6
004074a8: ldr      r3, [pc, #0xa8] ; =00438140 .rdata:00438140
004074aa: ldr      r1, [pc, #0xb4] ; =00434044 'Camflashdrv: reading HW info failed'
004074ac: add.w    r0, r3, #0x50
004074b0: bl       #0x403930
004074b4: b        #0x40748a
004074b6: ldr      r4, [pc, #0xa4] ; =00444a88 .data:00444a88
004074b8: movs     r1, #8
004074ba: movs     r0, #0
004074bc: mov      r2, r4
004074be: bl       #0x406c9c
004074c2: adds     r2, r4, #1
004074c4: movs     r1, #9
004074c6: movs     r0, #0
004074c8: bl       #0x406c9c
004074cc: movs     r3, #1
004074ce: mov      r2, sp
004074d0: movs     r1, #7
004074d2: movs     r0, #0
004074d4: strb.w   r3, [sp]
004074d8: bl       #0x406c9c
004074dc: movs     r3, #0
004074de: strb.w   r3, [sp]
004074e2: ldr      r3, [pc, #0x74] ; =00444784 .data:00444784
004074e4: mov      r0, sp
004074e6: ldr      r1, [r3]
004074e8: bl       #0x407270
004074ec: ldr      r5, [pc, #0x64] ; =00438140 .rdata:00438140
004074ee: cbnz     r0, #0x4074fa
004074f0: ldr      r1, [pc, #0x5c] ; =00434068 'Camflashdrv: identification of LED module failed!'
004074f2: add.w    r0, r5, #0xe0
004074f6: bl       #0x403930
004074fa: ldrb.w   r4, [sp]
004074fe: ldr      r1, [pc, #0x4c] ; =0043409c 'Flash LED module ID: %d'
00407500: add.w    r0, r5, #0x90
00407504: mov      r2, r4
00407506: bl       #0x403930
0040750a: cmp      r4, #0
0040750c: ble      #0x407516
0040750e: cmp      r4, #2
00407510: ble      #0x40751c
00407512: cmp      r4, #4
00407514: beq      #0x40751c
00407516: movs     r3, #3
00407518: strb.w   r3, [sp]
0040751c: mov      r2, sp
0040751e: movs     r1, #0xb
00407520: movs     r0, #0
00407522: bl       #0x406c9c
00407526: movs     r3, #1
00407528: mov      r2, sp
0040752a: movs     r1, #0xa
004053b0: movs     r5, #1
004053b2: str      r4, [sp, #0x24]
004053b4: mov      r8, r1
004053b6: cbnz     r4, #0x4053bc
004053b8: movs     r0, #0x1d
004053ba: b        #0x40568e
004053bc: bl       #0x404c3c
004053c0: cbnz     r0, #0x4053c6
004053c2: movs     r0, #1
004053c4: b        #0x40568e
004053c6: ldr.w    sl, [pc, #0x314] ; =00444964 .data:00444964
004053ca: ldr.w    r3, [sl, #0x10]
004053ce: cbnz     r3, #0x4053d6
004053d0: movs     r0, #0x14
004053d2: movs     r7, #0
004053d4: b        #0x4055ea
004053d6: ldrb.w   r3, [r8, #0xe]
004053da: ldr.w    r2, [r8]
004053de: ldr      r1, [pc, #0x2f8] ; =004327d8 'State: 0x%x, Power: 0x%x, Length: 0x%x, Mode: 0x%x, AF: 0x%x'
004053e0: str      r3, [sp, #0xc]
004053e2: ldrb.w   r3, [r8, #0xd]
004053e6: ldr      r0, [pc, #0x2ec] ; =004378a0 .rdata:004378a0
004053e8: str      r3, [sp, #8]
004053ea: ldrb.w   r3, [r8, #0xc]
004053ee: str      r3, [sp, #4]
004053f0: ldr.w    r3, [r8, #8]
004053f4: str      r3, [sp]
004053f6: ldrsb.w  r3, [r8, #4]
004053fa: bl       #0x403930
004053fe: ldr      r6, [pc, #0x2a8] ; =0044474c .data:0044474c
00405400: ldr      r3, [r6]
00405402: cmp      r3, #0xfe
00405404: bne      #0x40541c
00405406: movs     r3, #4
00405408: str      r3, [sp, #0x28]
0040540a: ldr.w    r3, [sl, #0x14]
0040540e: add      r0, sp, #0x28
00405410: blx      r3
00405412: cbnz     r0, #0x40541c
00405414: ldr      r1, [pc, #0x2b8] ; =00432818 'Camflashdrv: Checking the battery status failed!'
00405416: ldr      r0, [pc, #0x2b4] ; =004377d0 .rdata:004377d0
00405418: bl       #0x403930
0040541c: ldr.w    r3, [r8, #8]
00405420: ldr.w    sb, [pc, #0x2a4] ; =00444924 .data:00444924
00405424: ldrsb.w  r0, [r8, #4]
00405428: strd     r0, r3, [sp, #0x5c]
0040542c: ldr.w    r3, [r8, #0x2c]
00405430: ldr.w    r1, [r8]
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
00406814: push.w   {fp, lr}
00406818: mov      fp, sp
0040681a: bl       #0x403b7c
0040681e: cbnz     r0, #0x40682c
00406820: ldr      r1, [pc, #0x14] ; =004335e4 'Camflashdrv: Could not get system time!'
00406822: ldr      r0, [pc, #0x10] ; =00437cc0 .rdata:00437cc0
00406824: bl       #0x403930
00406828: movs     r0, #0
0040682a: b        #0x40682e
0040682c: movs     r0, #1
0040682e: pop.w    {fp, pc}
00406832: trap     
00406834: ldrb     r0, [r0, #0x13]
00406836: lsls     r3, r0, #1
00406838: adds     r5, #0xe4
0040683a: lsls     r3, r0, #1
0040683c: push.w   {r4, r5, fp, lr}
00406840: add.w    fp, sp, #8
00406844: ldr      r4, [pc, #0x2d0] ; =00444a38 .data:00444a38
00406846: ldr      r5, [pc, #0x2cc] ; =00437cd0 .rdata:00437cd0
00406848: ldr      r1, [pc, #0x2c4] ; =00433648 'camflashdrv_info_version : %d'
0040684a: ldrh     r2, [r4]
0040684c: add.w    r0, r5, #0xd8
00406850: bl       #0x403930
00406854: ldr      r1, [pc, #0x2b4] ; =00433668 'camflashdrv_driver_version_ginormous   : %d'
00406856: ldr      r0, [pc, #0x2b0] ; =00437e20 .rdata:00437e20
00406858: ldrb     r2, [r4, #2]
0040685a: bl       #0x403930
0040685e: ldr      r1, [pc, #0x2a4] ; =00433694 'camflashdrv_driver_version_huge : %d'
00406860: ldrb     r2, [r4, #3]
00406862: mov      r0, r5
00406864: bl       #0x403930
00406868: ldr      r1, [pc, #0x294] ; =004336bc 'camflashdrv_driver_version_major : %d'
0040686a: ldr      r0, [pc, #0x290] ; =00437ec0 .rdata:00437ec0
0040686c: ldrb     r2, [r4, #4]
0040686e: bl       #0x403930
00406872: ldr      r1, [pc, #0x284] ; =004336e4 'camflashdrv_driver_version_minor : %d'
00406874: ldr      r0, [pc, #0x27c] ; =00437de8 .rdata:00437de8
00406876: ldrb     r2, [r4, #5]
00406878: bl       #0x403930
0040687c: ldr      r1, [pc, #0x270] ; =0043370c 'camflashdrv_branch_id : %d'
0040687e: ldr      r0, [pc, #0x26c] ; =00437e30 .rdata:00437e30
00406880: ldrb     r2, [r4, #6]
00406882: bl       #0x403930
00406886: ldr      r1, [pc, #0x260] ; =00433728 'camflashdrv_branch_version : %d'
00406888: ldr      r0, [pc, #0x258] ; =00437ee0 .rdata:00437ee0
0040688a: ldrb     r2, [r4, #7]
0040688c: bl       #0x403930
00406890: ldr      r1, [pc, #0x24c] ; =00433748 'hw_info_available : 0x%x'
00406892: ldrb     r2, [r4, #8]
00406894: add.w    r0, r5, #0x40
00406898: bl       #0x403930
0040689c: ldr      r1, [pc, #0x23c] ; =00433764 'hw_design : 0x%x'
0040689e: ldrb     r2, [r4, #9]
004068a0: add.w    r0, r5, #0xf8
004068a4: bl       #0x403930
004068a8: ldr      r1, [pc, #0x22c] ; =00433778 'hw_version : 0x%x'
004068aa: ldr      r0, [pc, #0x228] ; =00437f40 .rdata:00437f40
004068ac: ldrb     r2, [r4, #0xa]
004068ae: bl       #0x403930
004068b2: ldr      r1, [pc, #0x21c] ; =0043378c 'led_info_available : 0x%x'
004068b4: ldrb     r2, [r4, #0xb]
004068b6: add.w    r0, r5, #0xc8
004068ba: bl       #0x403930
004068be: ldr      r1, [pc, #0x20c] ; =004337a8 'led_info_1 : 0x%x'
004068c0: ldr      r0, [pc, #0x204] ; =00437df8 .rdata:00437df8
004068c2: ldrb     r2, [r4, #0xc]
004068c4: bl       #0x403930
004068c8: ldr      r1, [pc, #0x1f8] ; =004337bc 'led_info_2 : 0x%x'
004068ca: ldrb     r2, [r4, #0xd]
004068cc: add.w    r0, r5, #0x98
004068d0: bl       #0x403930
004068d4: ldr      r1, [pc, #0x1e8] ; =004337d0 'memory_info_available : 0x%x'
004068d6: ldr      r0, [pc, #0x1e4] ; =00437e60 .rdata:00437e60
