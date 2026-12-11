004a8244: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004a8248: add.w    fp, sp, #0x1c
004a824c: bl       #0x401f1c
004a8250: sub      sp, #0xc0
004a8252: ldr.w    sl, [r0, #0x38]
004a8256: add      r6, sp, #0x20
004a8258: mov      r7, r0
004a825a: add.w    r5, sl, #0xc
004a825e: ldm      r5!, {r1, r2, r3, r4}
004a8260: stm      r6!, {r1, r2, r3, r4}
004a8262: ldm      r5!, {r1, r2, r3, r4}
004a8264: stm      r6!, {r1, r2, r3, r4}
004a8266: mov.w    sb, #0
004a826a: ldm.w    r5, {r1, r2, r3, r4}
004a826e: stm.w    r6, {r1, r2, r3, r4}
004a8272: add.w    r4, sl, #0xc
004a8276: ldr      r3, [r5, #0x10]
004a8278: ldr.w    lr, [r7, #0x30]
004a827c: add      r5, sp, #0x20
004a827e: str      r3, [r6, #0x10]
004a8280: ldm      r4!, {r0, r1, r2, r3}
004a8282: cmp.w    lr, #0
004a8286: ldr      r6, [sp, #0x24]
004a8288: stm      r5!, {r0, r1, r2, r3}
004a828a: ldm      r4!, {r0, r1, r2, r3}
004a828c: stm      r5!, {r0, r1, r2, r3}
004a828e: ldm.w    r4, {r0, r1, r2, r3}
004a8292: stm.w    r5, {r0, r1, r2, r3}
004a8296: ldr      r3, [r4, #0x10]
004a8298: str      r3, [r5, #0x10]
004a829a: ldr.w    r8, [sp, #0x28]
004a829e: beq      #0x4a835a
004a82a0: ldrb.w   r3, [lr, #0x40]
004a82a4: cmp      r3, #0
004a82a6: beq      #0x4a835a
004a82a8: add.w    r4, sl, #0xc
004a82ac: ldm      r4!, {r0, r1, r2, r3}
004a82ae: add      r5, sp, #0x20
004a82b0: stm      r5!, {r0, r1, r2, r3}
004a82b2: ldm      r4!, {r0, r1, r2, r3}
004a82b4: stm      r5!, {r0, r1, r2, r3}
004a82b6: ldm.w    r4, {r0, r1, r2, r3}
004a82ba: stm.w    r5, {r0, r1, r2, r3}
004a82be: ldr      r3, [r4, #0x10]
004a82c0: add.w    r4, lr, #0xc
004a82c4: str      r3, [r5, #0x10]
004a82c6: ldm      r4!, {r0, r1, r2, r3}
004a82c8: add      r5, sp, #0x58
004a82ca: stm      r5!, {r0, r1, r2, r3}
004a82cc: ldm      r4!, {r0, r1, r2, r3}
004a82ce: stm      r5!, {r0, r1, r2, r3}
004a82d0: ldm.w    r4, {r0, r1, r2, r3}
004a82d4: stm.w    r5, {r0, r1, r2, r3}
004a82d8: ldr      r3, [r4, #0x10]
004a82da: ldr      r2, [sp, #0x24]
004a82dc: str      r3, [r5, #0x10]
004a82de: ldr      r3, [sp, #0x5c]
004a82e0: cmp      r2, r3
004a82e2: bhi      #0x4a835a
004a82e4: add.w    r4, sl, #0xc
004a82e8: ldm      r4!, {r0, r1, r2, r3}
004a82ea: add      r5, sp, #0x58
004a82ec: stm      r5!, {r0, r1, r2, r3}
004a82ee: ldm      r4!, {r0, r1, r2, r3}
004a82f0: stm      r5!, {r0, r1, r2, r3}
004a82f2: ldm.w    r4, {r0, r1, r2, r3}
004a82f6: stm.w    r5, {r0, r1, r2, r3}
004a82fa: ldr      r3, [r4, #0x10]
004a82fc: add.w    r4, lr, #0xc
004a8300: str      r3, [r5, #0x10]
004a8302: ldm      r4!, {r0, r1, r2, r3}
004a8304: add      r5, sp, #0x20
004a8306: stm      r5!, {r0, r1, r2, r3}
004a8308: ldm      r4!, {r0, r1, r2, r3}
004a830a: stm      r5!, {r0, r1, r2, r3}
004a830c: ldm.w    r4, {r0, r1, r2, r3}
004a8310: stm.w    r5, {r0, r1, r2, r3}
004a8314: ldr      r3, [r4, #0x10]
004a8316: ldr      r2, [sp, #0x60]
004a8318: str      r3, [r5, #0x10]
004a831a: ldr      r3, [sp, #0x28]
004a831c: cmp      r2, r3
004a831e: bhi      #0x4a835a
004a8320: add.w    r4, lr, #0xc
004a8324: ldm      r4!, {r0, r1, r2, r3}
004a8326: add      r5, sp, #0x58
004a8328: stm      r5!, {r0, r1, r2, r3}
004a832a: ldm      r4!, {r0, r1, r2, r3}
004a832c: stm      r5!, {r0, r1, r2, r3}
004a832e: ldm.w    r4, {r0, r1, r2, r3}
004a8332: stm.w    r5, {r0, r1, r2, r3}
004a8336: ldr      r3, [r4, #0x10]
004a8338: add.w    r4, lr, #0xc
004a833c: str      r3, [r5, #0x10]
004a833e: ldm      r4!, {r0, r1, r2, r3}
004a8340: add      r5, sp, #0x58
004a8342: ldr      r6, [sp, #0x5c]
004a8344: stm      r5!, {r0, r1, r2, r3}
004a8346: ldm      r4!, {r0, r1, r2, r3}
004a8348: stm      r5!, {r0, r1, r2, r3}
004a834a: ldm.w    r4, {r0, r1, r2, r3}
004a834e: stm.w    r5, {r0, r1, r2, r3}
004a8352: ldr      r3, [r4, #0x10]
004a8354: str      r3, [r5, #0x10]
004a8356: ldr.w    r8, [sp, #0x60]
004a835a: ldr      r4, [r7, #0xc]
004a835c: ldr.w    r1, [sl, #0x48]
004a8360: mov      r3, r6
004a8362: mov      r0, r4
004a8364: ldr      r4, [r4]
004a8366: movs     r2, #0
004a8368: strd     r6, r8, [sp, #4]
004a836c: ldr.w    r4, [r4, #0x1d0]
004a8370: str.w    r8, [sp]
004a8374: blx      r4
004a8376: ldr      r4, [r7, #0xc]
004a8378: ldr      r1, [r7, #0x38]
004a837a: mov      r3, r6
004a837c: mov      r0, r4
004a837e: ldr      r4, [r4]
004a8380: ldr      r1, [r1, #0x48]
004a8382: movs     r2, #0
004a8384: ldr.w    r4, [r4, #0x1c8]
004a8388: str.w    r8, [sp]
004a838c: blx      r4
004a838e: ldrb.w   r3, [r7, #0x1b8]
004a8392: tst.w    r3, #2
004a8396: beq      #0x4a845e
004a8398: mov      r2, r8
004a839a: mov      r1, r6
004a839c: bl       #0x4a6da0
004a83a0: ldr      r5, [pc, #0x1ec] ; =e8010000 
004a83a2: cbz      r0, #0x4a83ee
004a83a4: ldr      r4, [r7, #0xc]
004a83a6: ldr      r1, [r7, #0x38]
004a83a8: mov      r3, r6
004a83aa: mov      r0, r4
004a83ac: ldr      r4, [r4]
004a83ae: ldr      r1, [r1, #0x48]
004a83b0: movs     r2, #1
004a83b2: ldr.w    r4, [r4, #0x1c8]
004a83b6: str.w    r8, [sp]
004a83ba: blx      r4
004a83bc: cbz      r0, #0x4a83ee
004a83be: orr.w    sb, r0, r5
004a83c2: ldr      r3, [r7, #0x38]
004a83c4: movw     r1, #0xa602
004a83c8: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a83cc: str      r0, [sp, #4]
004a83ce: ldr      r3, [r3, #0x48]
004a83d0: movs     r2, #0
004a83d2: movs     r0, #0
004a83d4: str      r3, [sp]
004a83d6: movw     r3, #0xdc98
004a83da: movt     r3, #0x4b ; =004bdc98 PAGE:004bdc98
004a83de: bl       #0x42b974
004a83e2: mov      r0, sb
004a83e4: add      sp, #0xc0
004a83e6: bl       #0x401f34
004a83ea: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a83ee: add      r0, sp, #0x58
004a83f0: movs     r2, #0x68
004a83f2: bl       #0x42c098
004a83f6: ldr      r3, [pc, #0x1a0] ; =3231564e 
004a83f8: ldr      r4, [r7, #0xc]
004a83fa: strd     r3, r6, [sp, #0x5c]
004a83fe: movs     r3, #0
004a8400: str      r3, [sp, #0x58]
004a8402: str.w    r8, [sp, #0x64]
004a8406: add.w    r0, r4, #8
004a840a: ldr      r4, [r4, #8]
004a840c: add      r3, sp, #0x10
004a840e: add      r2, sp, #0x18
004a8410: ldr      r4, [r4, #0x1c]
004a8412: add      r1, sp, #0x58
004a8414: blx      r4
004a8416: cbnz     r0, #0x4a844e
004a8418: ldr      r3, [sp, #0x10]
004a841a: ldr      r0, [pc, #0x178] ; =aaaaaaab 
004a841c: ldr      r4, [r7, #0x38]
004a841e: lsls     r1, r3, #1
004a8420: umull    r3, r2, r1, r0
004a8424: lsrs     r3, r2, #1
004a8426: adds     r3, #0x7f
004a8428: bic      r3, r3, #0x7f
004a842c: str      r3, [r4, #0x34]
004a842e: ldr      r2, [sp, #0x10]
004a8430: umull    r3, r1, r2, r0
004a8434: lsrs     r3, r1, #1
004a8436: adds     r3, #0x7f
004a8438: bic      r3, r3, #0x7f
004a843c: str      r3, [r4, #0x38]
004a843e: mov.w    sb, #0
004a8442: mov      r0, sb
004a8444: add      sp, #0xc0
004a8446: bl       #0x401f34
004a844a: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a844e: orr.w    sb, r0, r5
004a8452: mov      r0, sb
004a8454: add      sp, #0xc0
004a8456: bl       #0x401f34
004a845a: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a845e: tst.w    r3, #4
004a8462: beq      #0x4a84fa
004a8464: ldr      r6, [r7, #0x38]
004a8466: movs     r3, #0
004a8468: strd     r3, r3, [sp, #0x18]
004a846c: add.w    r4, r6, #0xc
004a8470: ldm      r4!, {r0, r1, r2, r3}
004a8472: add      r5, sp, #0x58
004a8474: stm      r5!, {r0, r1, r2, r3}
004a8476: ldm      r4!, {r0, r1, r2, r3}
004a8478: stm      r5!, {r0, r1, r2, r3}
004a847a: ldm.w    r4, {r0, r1, r2, r3}
004a847e: stm.w    r5, {r0, r1, r2, r3}
004a8482: ldr      r3, [r4, #0x10]
004a8484: add.w    r4, r6, #0xc
004a8488: str      r3, [r5, #0x10]
004a848a: ldm      r4!, {r0, r1, r2, r3}
004a848c: add      r5, sp, #0x20
004a848e: stm      r5!, {r0, r1, r2, r3}
004a8490: ldm      r4!, {r0, r1, r2, r3}
004a8492: stm      r5!, {r0, r1, r2, r3}
004a8494: ldm.w    r4, {r0, r1, r2, r3}
004a8498: stm.w    r5, {r0, r1, r2, r3}
004a849c: movs     r1, #0
004a849e: ldr      r3, [r4, #0x10]
004a84a0: ldr      r0, [sp, #0x5c]
004a84a2: str      r3, [r5, #0x10]
004a84a4: movw     r5, #0x10d8
004a84a8: movt     r5, #0x44 ; =004410d8 .rdata:004410d8
004a84ac: ldr      r4, [sp, #0x28]
004a84ae: mov      r2, r5
004a84b0: ldr      r3, [r2, #8]
004a84b2: cmp      r0, r3
004a84b4: bne      #0x4a84bc
004a84b6: ldr      r3, [r2, #0xc]
004a84b8: cmp      r4, r3
004a84ba: beq      #0x4a84d4
004a84bc: adds     r1, r1, #1
004a84be: adds     r2, #0x10
004a84c0: cmp      r1, #0xa
004a84c2: blo      #0x4a84b0
004a84c4: mov.w    sb, #0
004a84c8: mov      r0, sb
004a84ca: add      sp, #0xc0
004a84cc: bl       #0x401f34
004a84d0: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a84d4: ldr      r4, [r7, #0xc]
004a84d6: lsls     r2, r1, #4
004a84d8: ldr      r3, [r2, r5]
004a84da: mov      r0, r4
004a84dc: ldr      r4, [r4]
004a84de: add      r2, r5
004a84e0: ldr      r2, [r2, #4]
004a84e2: ldr.w    r4, [r4, #0x1c8]
004a84e6: ldr      r1, [r6, #0x48]
004a84e8: str      r2, [sp]
004a84ea: movs     r2, #1
004a84ec: blx      r4
004a84ee: cmp      r0, #0
004a84f0: beq      #0x4a843e
004a84f2: ldr      r3, [pc, #0x9c] ; =e8010000 
004a84f4: orr.w    sb, r0, r3
004a84f8: b        #0x4a83c2
004a84fa: tst.w    r3, #8
004a84fe: beq      #0x4a8442
004a8500: movw     r0, #0x10d8
004a8504: movt     r0, #0x44 ; =004410d8 .rdata:004410d8
004a8508: movs     r3, #0
004a850a: strd     r3, r3, [sp, #0x18]
004a850e: mov      r2, r0
004a8510: movs     r1, #0
004a8512: ldr      r3, [r2, #8]
004a8514: cmp      r6, r3
004a8516: bne      #0x4a851e
004a8518: ldr      r3, [r2, #0xc]
004a851a: cmp      r8, r3
004a851c: beq      #0x4a8536
004a851e: adds     r1, r1, #1
004a8520: adds     r2, #0x10
004a8522: cmp      r1, #0xa
004a8524: blo      #0x4a8512
004a8526: mov.w    sb, #0
004a852a: mov      r0, sb
004a852c: add      sp, #0xc0
004a852e: bl       #0x401f34
004a8532: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a8536: ldr      r4, [r7, #0xc]
004a8538: lsls     r2, r1, #4
004a853a: ldr      r3, [r2, r0]
004a853c: add      r2, r0
004a853e: ldr      r1, [r7, #0x38]
004a8540: mov      r0, r4
004a8542: ldr      r4, [r4]
004a8544: ldr      r2, [r2, #4]
004a8546: ldr      r1, [r1, #0x48]
004a8548: ldr.w    r4, [r4, #0x1d0]
004a854c: str      r2, [sp]
004a854e: movs     r2, #1
004a8550: strd     r6, r8, [sp, #4]
004a8554: blx      r4
004a8556: mov      r4, r0
004a8558: cmp      r4, #0
004a855a: beq.w    #0x4a843e
004a855e: ldr      r3, [r7, #0x38]
004a8560: movw     r1, #0xa602
004a8564: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a8568: movs     r2, #0
004a856a: ldr      r3, [r3, #0x48]
004a856c: movs     r0, #0
004a856e: str      r4, [sp, #4]
004a8570: str      r3, [sp]
004a8572: movw     r3, #0xdd00
004a8576: movt     r3, #0x4b ; =004bdd00 PAGE:004bdd00
004a857a: bl       #0x42b974
004a857e: ldr      r3, [pc, #0x10] ; =e8010000 
004a8580: orr.w    sb, r4, r3
004a8584: mov      r0, sb
004a8586: add      sp, #0xc0
004a8588: bl       #0x401f34
004a858c: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004a8590: movs     r0, r0
