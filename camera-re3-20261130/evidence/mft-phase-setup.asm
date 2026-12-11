10032028: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1003202c: add.w    fp, sp, #0x1c
10032030: sub      sp, #0x2c
10032032: mov      r7, sp
10032034: mvn      r3, #1
10032038: strd     r3, r3, [r7]
1003203c: movs     r3, #0xb
1003203e: mov      r5, r0
10032040: str      r3, [r5, #8]
10032042: mov.w    r8, #0
10032046: mov.w    r3, #0x14e0
1003204a: str.w    r8, [r0, #4]
1003204e: strh     r3, [r5, #0x24]
10032050: mov.w    r3, #0xfb0
10032054: movw     r4, #0xf014
10032058: movt     r4, #0x1007 ; =1007f014 .rdata:1007f014
1003205c: strh     r3, [r5, #0x26]
1003205e: vldr     s2, [pc, #0x378]
10032062: vldr     s0, [pc, #0x370]
10032066: movs     r3, #8
10032068: strh.w   r3, [r0, #0x50]
1003206c: strh     r3, [r5, #0x30]
1003206e: ldr      r4, [r4]
10032070: mov.w    r3, #0x900
10032074: movs     r2, #6
10032076: str      r3, [r5, #0x48]
10032078: str      r3, [r5, #0x60]
1003207a: strh.w   r2, [r0, #0x52]
1003207e: strh     r2, [r5, #0x32]
10032080: movs     r3, #0
10032082: movs     r2, #0xc
10032084: movs     r1, #0x10
10032086: vmov.f32 s3, s2
1003208a: vmov.f32 s1, s0
1003208e: adds.w   r0, r7, #8
10032092: blx      r4
10032094: adds.w   r1, r7, #8
10032098: movs     r2, #0
1003209a: mov      r0, r5
1003209c: bl       #0x1003270c
100320a0: movw     r1, #0x9200
100320a4: movt     r1, #0x100f ; =100f9200 .data:100f9200
100320a8: mov.w    r4, #0x300
100320ac: mov      r0, r4
100320ae: bl       #0x1007def8
100320b2: str      r0, [r5, #0x14]
100320b4: cmp      r0, #0
100320b6: beq.w    #0x1003238e
100320ba: movw     r1, #0x9200
100320be: movt     r1, #0x100f ; =100f9200 .data:100f9200
100320c2: mov      r0, r4
100320c4: bl       #0x1007def8
100320c8: str      r0, [r5, #0x20]
100320ca: cmp      r0, #0
100320cc: beq.w    #0x1003238e
100320d0: movs     r2, #0
100320d2: ldr      r3, [r5, #0x14]
100320d4: str.w    r8, [r2, r3]
100320d8: ldr      r3, [r5, #0x20]
100320da: str.w    r8, [r2, r3]
100320de: adds     r2, r2, #4
100320e0: cmp      r2, r4
100320e2: blt      #0x100320d2
100320e4: ldrh     r2, [r5, #0x32]
100320e6: ldrh     r3, [r5, #0x30]
100320e8: mvn      r6, #0xc0000000
100320ec: movw     r1, #0x9200
100320f0: movt     r1, #0x100f ; =100f9200 .data:100f9200
100320f4: mul      r3, r2, r3
100320f8: mvn      r4, #0
100320fc: cmp      r3, r6
100320fe: it       ls
10032100: lslls    r0, r3, #2
10032102: it       hi
10032104: movhi    r0, r4
10032106: bl       #0x1007def8
1003210a: cmp      r0, #0
1003210c: str      r0, [r5, #0x34]
1003210e: beq.w    #0x1003238e
10032112: ldrh     r2, [r5, #0x32]
10032114: ldrh     r3, [r5, #0x30]
10032116: movw     r1, #0x9200
1003211a: movt     r1, #0x100f ; =100f9200 .data:100f9200
1003211e: mul      r3, r2, r3
10032122: cmp      r3, r6
10032124: it       ls
10032126: lslls    r0, r3, #2
10032128: it       hi
1003212a: movhi    r0, r4
1003212c: bl       #0x1007def8
10032130: str      r0, [r5, #0x3c]
10032132: cmp      r0, #0
10032134: beq.w    #0x1003238e
10032138: ldrh     r3, [r5, #0x30]
1003213a: movw     r1, #0x9200
1003213e: movt     r1, #0x100f ; =100f9200 .data:100f9200
10032142: lsls     r0, r3, #1
10032144: bl       #0x1007def8
10032148: str      r0, [r5, #0x40]
1003214a: cmp      r0, #0
1003214c: beq.w    #0x1003238e
10032150: ldrh     r3, [r5, #0x32]
10032152: movw     r1, #0x9200
10032156: movt     r1, #0x100f ; =100f9200 .data:100f9200
1003215a: lsls     r0, r3, #1
1003215c: bl       #0x1007def8
10032160: str      r0, [r5, #0x44]
10032162: cmp      r0, #0
10032164: beq.w    #0x1003238e
10032168: ldrh.w   r2, [r5, #0x52]
1003216c: ldrh.w   r3, [r5, #0x50]
10032170: mul      r2, r2, r3
10032174: ldr      r3, [pc, #0x258] ; =15555555 
10032176: cmp      r2, r3
10032178: bhi      #0x10032180
1003217a: add.w    r3, r2, r2, lsl #1
1003217e: lsls     r4, r3, #2
10032180: movw     r1, #0x9200
10032184: movt     r1, #0x100f ; =100f9200 .data:100f9200
10032188: mov      r0, r4
1003218a: bl       #0x1007def8
1003218e: str      r0, [r5, #0x54]
10032190: cmp      r0, #0
10032192: beq.w    #0x1003238e
10032196: ldrh.w   r2, [r5, #0x52]
1003219a: ldrh.w   r3, [r5, #0x50]
1003219e: movs     r4, #0
100321a0: mul      r3, r2, r3
100321a4: cmp      r3, #0
100321a6: ble      #0x100321d8
100321a8: movs     r0, #0
100321aa: ldr      r3, [r5, #0x54]
100321ac: add.w    r0, r0, r0, lsl #1
100321b0: add.w    r2, r3, r0, lsl #2
100321b4: str.w    r8, [r2, #4]
100321b8: ldr      r1, [r5, #0x54]
100321ba: adds     r3, r4, #1
100321bc: uxth     r4, r3
100321be: add.w    r0, r1, r0, lsl #2
100321c2: str.w    r8, [r0, #8]
100321c6: ldrh.w   r1, [r5, #0x52]
100321ca: ldrh.w   r2, [r5, #0x50]
100321ce: mov      r0, r4
100321d0: mul      r3, r1, r2
100321d4: cmp      r4, r3
100321d6: blt      #0x100321aa
100321d8: ldrh.w   r3, [r5, #0x50]
100321dc: movw     r1, #0x9200
100321e0: movt     r1, #0x100f ; =100f9200 .data:100f9200
100321e4: lsls     r0, r3, #1
100321e6: bl       #0x1007def8
100321ea: str      r0, [r5, #0x58]
100321ec: cmp      r0, #0
100321ee: beq.w    #0x1003238e
100321f2: ldrh.w   r3, [r5, #0x52]
100321f6: movw     r1, #0x9200
100321fa: movt     r1, #0x100f ; =100f9200 .data:100f9200
100321fe: lsls     r0, r3, #1
10032200: bl       #0x1007def8
10032204: str      r0, [r5, #0x5c]
10032206: cmp      r0, #0
10032208: beq.w    #0x1003238e
1003220c: ldrh.w   r2, [r5, #0x52]
10032210: ldrh.w   r3, [r5, #0x50]
10032214: mov.w    sb, #1
10032218: movs     r6, #0
1003221a: mul      r3, r2, r3
1003221e: str.w    sb, [r5, #0x4c]
10032222: cmp      r3, #0
10032224: ble      #0x1003228a
10032226: movs     r4, #0
10032228: movw     r1, #0x9200
1003222c: movt     r1, #0x100f ; =100f9200 .data:100f9200
10032230: movs     r0, #0x10
10032232: bl       #0x1007def8
10032236: ldr      r3, [r5, #0x54]
10032238: add.w    r4, r4, r4, lsl #1
1003223c: add.w    r2, r3, r4, lsl #2
10032240: str      r0, [r2, #4]
10032242: ldr      r1, [r5, #0x54]
10032244: add.w    r0, r1, r4, lsl #2
10032248: ldr      r3, [r0, #4]
1003224a: cmp      r3, #0
1003224c: beq.w    #0x1003238e
10032250: movw     r1, #0x9200
10032254: movt     r1, #0x100f ; =100f9200 .data:100f9200
10032258: movs     r0, #0x10
1003225a: bl       #0x1007def8
1003225e: ldr      r3, [r5, #0x54]
10032260: add.w    r3, r3, r4, lsl #2
10032264: str      r0, [r3, #8]
10032266: ldr      r3, [r5, #0x54]
10032268: add.w    r3, r3, r4, lsl #2
1003226c: ldr      r3, [r3, #8]
1003226e: cmp      r3, #0
10032270: beq.w    #0x1003238e
10032274: adds     r3, r6, #1
10032276: ldrh.w   r2, [r5, #0x52]
1003227a: uxth     r6, r3
1003227c: ldrh.w   r3, [r5, #0x50]
10032280: mov      r4, r6
10032282: mul      r3, r2, r3
10032286: cmp      r6, r3
10032288: blt      #0x10032228
1003228a: ldrh.w   r2, [r5, #0x52]
1003228e: ldrh.w   r3, [r5, #0x50]
10032292: movs     r6, #0
10032294: mul      r3, r2, r3
10032298: cmp      r3, #0
1003229a: ble      #0x10032326
1003229c: movs     r0, #0
1003229e: mov.w    lr, #4
100322a2: mov.w    sl, #2
100322a6: ldr      r3, [r5, #0x54]
100322a8: add.w    r4, r0, r0, lsl #1
100322ac: str.w    lr, [r3, r4, lsl #2]
100322b0: ldr      r2, [r5, #0x54]
100322b2: add.w    r1, r2, r4, lsl #2
100322b6: ldr      r0, [r1, #4]
100322b8: str.w    r8, [r0]
100322bc: ldr      r3, [r5, #0x54]
100322be: add.w    r2, r3, r4, lsl #2
100322c2: ldr      r1, [r2, #8]
100322c4: str.w    r8, [r1]
100322c8: ldr      r0, [r5, #0x54]
100322ca: add.w    r3, r0, r4, lsl #2
100322ce: ldr      r2, [r3, #4]
100322d0: str.w    sb, [r2, #4]
100322d4: ldr      r1, [r5, #0x54]
100322d6: add.w    r0, r1, r4, lsl #2
100322da: ldr      r3, [r0, #8]
100322dc: str.w    sl, [r3, #4]
100322e0: ldr      r2, [r5, #0x54]
100322e2: add.w    r1, r2, r4, lsl #2
100322e6: ldr      r0, [r1, #4]
100322e8: str.w    sl, [r0, #8]
100322ec: ldr      r3, [r5, #0x54]
100322ee: add.w    r2, r3, r4, lsl #2
100322f2: ldr      r1, [r2, #8]
100322f4: str.w    lr, [r1, #8]
100322f8: ldr      r0, [r5, #0x54]
100322fa: add.w    r3, r0, r4, lsl #2
100322fe: ldr      r2, [r3, #4]
10032300: movs     r3, #3
10032302: str      r3, [r2, #0xc]
10032304: ldr      r1, [r5, #0x54]
10032306: movs     r2, #6
10032308: add.w    r0, r1, r4, lsl #2
1003230c: ldr      r3, [r0, #8]
1003230e: str      r2, [r3, #0xc]
10032310: ldrh.w   r1, [r5, #0x52]
10032314: ldrh.w   r3, [r5, #0x50]
10032318: adds     r2, r6, #1
1003231a: uxth     r6, r2
1003231c: mul      r2, r1, r3
10032320: mov      r0, r6
10032322: cmp      r6, r2
10032324: blt      #0x100322a6
10032326: ldrh.w   r3, [r5, #0x50]
1003232a: movs     r4, #0
1003232c: cbz      r3, #0x10032358
1003232e: movs     r6, #0
10032330: ldrh     r2, [r5, #0x24]
10032332: ldrh.w   r3, [r5, #0x50]
10032336: mul      r1, r2, r4
1003233a: subs     r0, r3, #1
1003233c: cbnz     r0, #0x10032340
