00422650: strh     r0, [r1]
00422652: str.w    r8, [r0, #0x558]
00422656: strd     r3, r7, [r5]
0042265a: movs     r3, #9
0042265c: str.w    r8, [r0, #0x55c]
00422660: adds     r0, #0x10
00422662: mov.w    r2, #0x238
00422666: movs     r1, #0
00422668: str      r3, [r5, #0xc]
0042266a: bl       #0x401040
0042266e: add.w    r0, r5, #0x248
00422672: mov.w    r2, #0x310
00422676: movs     r1, #0
00422678: bl       #0x401040
0042267c: movs     r3, #0
0042267e: str.w    r3, [r5, #0x560]
00422682: str.w    r3, [r5, #0x564]
00422686: str.w    r3, [r5, #0x568]
0042268a: add.w    r0, r5, #0x570
0042268e: movs     r2, #0x30
00422690: movs     r1, #0
00422692: str.w    r3, [r5, #0x56c]
00422696: bl       #0x401040
0042269a: movs     r4, #0
0042269c: b        #0x4226a0
0042269e: movs     r5, #0
004226a0: str      r5, [r6, #0x34]
004226a2: cbnz     r5, #0x4226b8
004226a4: movs     r4, #2
004226a6: mov      r5, r4
004226a8: ldr      r1, [pc, #0x48] ; =00572310 'EIS ELFS component create failed with error %d'
004226aa: ldr      r0, [pc, #0x44] ; =005e4c80 .rdata:005e4c80
004226ac: mov      r2, r4
004226ae: bl       #0x426700
004226b2: mov      r0, r5
004226b4: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
004226b8: cbz      r4, #0x4226c6
004226ba: ldr      r3, [r5]
004226bc: mov      r0, r5
004226be: ldr      r3, [r3, #0x58]
004226c0: blx      r3
004226c2: str.w    r8, [r6, #0x34]
004226c6: mov      r5, r4
004226c8: cmp      r4, #0
004226ca: bne      #0x4226a8
004226cc: ldr      r3, [r6, #0x34]
004226ce: cmp      r3, #0
004226d0: beq      #0x4226a8
004226d2: mov      r0, r3
004226d4: ldr      r3, [r3]
004226d6: ldr      r3, [r3, #4]
004226d8: blx      r3
004226da: mov      r5, r0
004226dc: cmp      r5, #0
004226de: beq      #0x4226b2
004226e0: ldr      r1, [pc, #8] ; =005722e0 'EIS ELFS component Init Failed with error %d'
004226e2: ldr      r0, [pc, #4] ; =005e4d50 .rdata:005e4d50
004226e4: mov      r2, r5
004226e6: b        #0x4226ae
004226e8: ldr      r5, [pc, #0x140] ; =005e4cb0 .rdata:005e4cb0
004226ea: lsls     r6, r3, #1
004226ec: movs     r2, #0xe0
004226ee: lsls     r7, r2, #1
004226f0: ldr      r4, [pc, #0x200] ; =68634604 
004226f2: lsls     r6, r3, #1
004226f4: movs     r3, #0x10
004226f6: lsls     r7, r2, #1
004226f8: subs     r2, #0xd0
004226fa: lsls     r7, r3, #1
004226fc: push.w   {r3, r4, r5, r6, fp, lr}
00422700: add.w    fp, sp, #0x10
00422704: mov      r5, r1
00422706: mov      r6, r0
00422708: movs     r4, #0
0042270a: movw     r1, #0x7690
0042270e: movs     r0, #0x59
00422710: str      r4, [sp]
00422712: bl       #0x426a24
00422716: cbz      r0, #0x422726
00422718: mov      r2, sp
0042271a: mov      r1, r5
0042271c: bl       #0x534690
00422720: ldr      r4, [sp]
00422722: mov      r3, r0
00422724: b        #0x422728
00422726: movs     r3, #0
00422728: str      r3, [r6, #0x3c]
0042272a: cbnz     r3, #0x422740
0042272c: movs     r4, #2
0042272e: mov      r5, r4
00422730: ldr      r1, [pc, #0x60] ; =005723cc 'TintCorrection ELFS component create failed with error %d'
00422732: ldr      r0, [pc, #0x5c] ; =005e4e20 .rdata:005e4e20
00422734: mov      r2, r4
00422736: bl       #0x426700
0042273a: mov      r0, r5
0042273c: pop.w    {r3, r4, r5, r6, fp, pc}
00422740: cbz      r4, #0x42274e
00422742: mov      r0, r3
00422744: ldr      r3, [r3]
00422746: ldr      r3, [r3, #0x58]
00422748: blx      r3
0042274a: movs     r3, #0
0042274c: str      r3, [r6, #0x3c]
0042274e: mov      r5, r4
00422750: cbnz     r4, #0x42276e
00422752: ldr      r3, [r6, #0x3c]
00422754: cmp      r3, #0
00422756: beq      #0x422730
00422758: mov      r0, r3
0042275a: ldr      r3, [r3]
0042275c: ldr      r3, [r3, #4]
0042275e: blx      r3
00422760: mov      r5, r0
00422762: cmp      r5, #0
