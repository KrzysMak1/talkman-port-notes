100323dc: push.w   {r4, r5, r6, r7, r8, sb, fp, lr}
100323e0: add.w    fp, sp, #0x18
100323e4: movw     r3, #0x1d8
100323e8: movt     r3, #0x100e ; =100e01d8 .rdata:100e01d8
100323ec: mov      r5, r0
100323ee: ldr      r0, [r5, #0x14]
100323f0: str      r3, [r5]
100323f2: movw     r3, #0xf364
100323f6: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
100323fa: ldr      r3, [r3]
100323fc: blx      r3
100323fe: movw     r3, #0xf364
10032402: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
10032406: ldr      r0, [r5, #0x20]
10032408: mov.w    sb, #0
1003240c: ldr      r3, [r3]
1003240e: str.w    sb, [r5, #0x14]
10032412: blx      r3
10032414: movw     r3, #0xf364
10032418: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
1003241c: ldr      r0, [r5, #0x34]
1003241e: str.w    sb, [r5, #0x20]
10032422: ldr      r3, [r3]
10032424: blx      r3
10032426: movw     r3, #0xf364
1003242a: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
1003242e: ldr      r0, [r5, #0x3c]
10032430: str.w    sb, [r5, #0x34]
10032434: ldr      r3, [r3]
10032436: blx      r3
10032438: movw     r3, #0xf364
1003243c: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
10032440: ldr      r0, [r5, #0x40]
10032442: str.w    sb, [r5, #0x3c]
10032446: ldr      r3, [r3]
10032448: blx      r3
1003244a: movw     r3, #0xf364
1003244e: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
10032452: ldr      r0, [r5, #0x44]
10032454: str.w    sb, [r5, #0x40]
10032458: ldr      r3, [r3]
1003245a: blx      r3
1003245c: ldrh.w   r2, [r5, #0x52]
10032460: ldrh.w   r3, [r5, #0x50]
10032464: str.w    sb, [r5, #0x44]
10032468: mov      r8, sb
1003246a: mul      r3, r2, r3
1003246e: cmp      r3, #0
10032470: ble      #0x100324ce
10032472: movw     r6, #0xf364
10032476: movt     r6, #0x1007 ; =1007f364 .rdata:1007f364
1003247a: movw     r7, #0xf364
1003247e: movt     r7, #0x1007 ; =1007f364 .rdata:1007f364
10032482: movs     r1, #0
10032484: ldr      r3, [r5, #0x54]
10032486: add.w    r4, r1, r1, lsl #1
1003248a: ldr      r1, [r6]
1003248c: add.w    r2, r3, r4, lsl #2
10032490: ldr      r0, [r2, #8]
10032492: blx      r1
10032494: ldr      r3, [r5, #0x54]
10032496: add.w    r2, r3, r4, lsl #2
1003249a: str.w    sb, [r2, #8]
1003249e: ldr      r1, [r5, #0x54]
100324a0: ldr      r3, [r7]
100324a2: add.w    r0, r1, r4, lsl #2
100324a6: ldr      r0, [r0, #4]
100324a8: blx      r3
100324aa: ldr      r3, [r5, #0x54]
100324ac: add.w    r1, r8, #1
100324b0: uxth.w   r8, r1
100324b4: add.w    r2, r3, r4, lsl #2
100324b8: str.w    sb, [r2, #4]
100324bc: ldrh.w   r2, [r5, #0x52]
100324c0: ldrh.w   r3, [r5, #0x50]
100324c4: mov      r1, r8
100324c6: mul      r2, r2, r3
100324ca: cmp      r8, r2
100324cc: blt      #0x10032484
100324ce: ldr      r0, [r5, #0x54]
100324d0: bl       #0x1007d738
100324d4: movw     r3, #0xf364
100324d8: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
100324dc: ldr      r0, [r5, #0x58]
100324de: str.w    sb, [r5, #0x54]
100324e2: ldr      r3, [r3]
100324e4: blx      r3
100324e6: movw     r3, #0xf364
100324ea: movt     r3, #0x1007 ; =1007f364 .rdata:1007f364
100324ee: ldr      r0, [r5, #0x5c]
100324f0: str.w    sb, [r5, #0x58]
100324f4: ldr      r3, [r3]
100324f6: blx      r3
100324f8: movw     r2, #0xf0c8
100324fc: movt     r2, #0x1007 ; =1007f0c8 .rdata:1007f0c8
10032500: str.w    sb, [r5, #0x5c]
10032504: ldr      r3, [r2]
10032506: str      r3, [r5, #0x64]
10032508: ldr      r3, [r2]
1003250a: str      r3, [r5, #0x18]
1003250c: ldr      r3, [r2]
1003250e: str      r3, [r5, #0xc]
10032510: pop.w    {r4, r5, r6, r7, r8, sb, fp, pc}
