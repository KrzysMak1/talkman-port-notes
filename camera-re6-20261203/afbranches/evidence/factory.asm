0042229c: push.w   {r1, r2, r3, r4, r5, r6, fp, lr}
004222a0: add.w    fp, sp, #0x18
004222a4: ldr      r3, [pc, #0xb0] ; =006028bc .data:006028bc
004222a6: movs     r4, #1
004222a8: mov      r5, r1
004222aa: ldr      r3, [r3]
004222ac: mov      r6, r0
004222ae: str      r4, [sp, #8]
004222b0: tst.w    r3, #0x800
004222b4: beq      #0x4222c6
004222b6: ldr      r3, [pc, #0x9c] ; =0059c850 'CAFElfs::CreateInstance()'
004222b8: ldr      r2, [pc, #0x94] ; =0059c8a0 '..\\..\\src\\CAFElfs.cpp'
004222ba: movs     r1, #3
004222bc: str      r3, [sp]
004222be: movs     r3, #0x60
004222c0: movs     r0, #2
004222c2: bl       #0x543bf4
004222c6: movw     r1, #0xe880
004222ca: movs     r0, #9
004222cc: bl       #0x426a24
004222d0: cbz      r0, #0x4222e0
004222d2: add      r2, sp, #8
004222d4: mov      r1, r5
004222d6: bl       #0x54babc
004222da: ldr      r4, [sp, #8]
004222dc: mov      r3, r0
004222de: b        #0x4222e2
004222e0: movs     r3, #0
004222e2: str      r3, [r6, #0x14]
004222e4: cbnz     r3, #0x4222fa
004222e6: movs     r4, #2
004222e8: mov      r5, r4
004222ea: ldr      r1, [pc, #0x60] ; =0057204c 'AF ELFS component create failed with error %d'
004222ec: ldr      r0, [pc, #0x58] ; =005e4f34 .rdata:005e4f34
004222ee: mov      r2, r4
004222f0: bl       #0x426700
004222f4: mov      r0, r5
004222f6: pop.w    {r1, r2, r3, r4, r5, r6, fp, pc}
004222fa: cbz      r4, #0x422308
004222fc: mov      r0, r3
004222fe: ldr      r3, [r3]
00422300: ldr      r3, [r3, #0x58]
00422302: blx      r3
00422304: movs     r3, #0
00422306: str      r3, [r6, #0x14]
00422308: mov      r5, r4
0042230a: cbnz     r4, #0x422328
0042230c: ldr      r3, [r6, #0x14]
0042230e: cmp      r3, #0
00422310: beq      #0x4222ea
00422312: mov      r0, r3
00422314: ldr      r3, [r3]
00422316: ldr      r3, [r3, #4]
00422318: blx      r3
0042231a: mov      r5, r0
0042231c: cmp      r5, #0
0042231e: beq      #0x4222f4
00422320: ldr      r1, [pc, #0x20] ; =00571ffc 'AF ELFS component Init Failed with error %d'
00422322: ldr      r0, [pc, #0x1c] ; =005e4da0 .rdata:005e4da0
00422324: mov      r2, r5
00422326: b        #0x4222f0
00422328: cmp      r4, #0x14
0042232a: bne      #0x4222ea
0042232c: ldr      r1, [pc, #0xc] ; =00572028 'AF ELFS component is not supported'
0042232e: ldr      r0, [pc, #8] ; =005e4b60 .rdata:005e4b60
00422330: bl       #0x426700
00422334: movs     r5, #0
00422336: b        #0x4222f4
00422338: ldr      r3, [pc, #0x180] ; =0b10f10d 
0042233a: lsls     r6, r3, #1
0042233c: movs     r0, #0x28
0042233e: lsls     r7, r2, #1
00422340: ldr      r5, [pc, #0x280] ; =f7de62a3 
00422342: lsls     r6, r3, #1
00422344: subs     r4, r7, #7
00422346: lsls     r7, r2, #1
00422348: ldr      r7, [pc, #0xd0] ; =f8c03700 
0042234a: lsls     r6, r3, #1
0042234c: movs     r0, #0x4c
0042234e: lsls     r7, r2, #1
00422350: ldm      r0!, {r5, r7}
00422352: lsls     r1, r3, #1
00422354: ldm      r0!, {r4, r6}
00422356: lsls     r1, r3, #1
00422358: cmp      r0, #0xbc
0042235a: lsls     r0, r4, #1
0042235c: push.w   {r3, r4, r5, r6, fp, lr}
00422360: add.w    fp, sp, #0x10
00422364: mov      r5, r1
00422366: mov      r6, r0
00422368: movs     r4, #1
0042236a: movw     r1, #0x4b5c
0042236e: movs     r0, #0x13
00422370: str      r4, [sp]
00422372: bl       #0x426a24
00422376: cbz      r0, #0x422386
00422378: mov      r2, sp
0042237a: mov      r1, r5
0042237c: bl       #0x552524
00422380: ldr      r4, [sp]
00422382: mov      r3, r0
00422384: b        #0x422388
00422386: movs     r3, #0
00422388: str      r3, [r6, #0x20]
0042238a: cbnz     r3, #0x4223a0
0042238c: movs     r4, #2
0042238e: mov      r5, r4
00422390: ldr      r1, [pc, #0x60] ; =005720d0 'ASD ELFS component create failed with error %d'
00422392: ldr      r0, [pc, #0x5c] ; =005e4ef0 .rdata:005e4ef0
00422394: mov      r2, r4
00422396: bl       #0x426700
0042239a: mov      r0, r5
0042239c: pop.w    {r3, r4, r5, r6, fp, pc}
004223a0: cbz      r4, #0x4223ae
004223a2: mov      r0, r3
004223a4: ldr      r3, [r3]
004223a6: ldr      r3, [r3, #0x58]
004223a8: blx      r3
004223aa: movs     r3, #0
004223ac: str      r3, [r6, #0x20]
004223ae: mov      r5, r4
004223b0: cbnz     r4, #0x4223ce
004223b2: ldr      r3, [r6, #0x20]
004223b4: cmp      r3, #0
004223b6: beq      #0x422390
004223b8: mov      r0, r3
004223ba: ldr      r3, [r3]
004223bc: ldr      r3, [r3, #4]
004223be: blx      r3
004223c0: mov      r5, r0
004223c2: cmp      r5, #0
004223c4: beq      #0x42239a
004223c6: ldr      r1, [pc, #0x24] ; =0057207c 'ASD ELFS component Init Failed with error %d'
004223c8: ldr      r0, [pc, #0x1c] ; =005e4b00 .rdata:005e4b00
004223ca: mov      r2, r5
004223cc: b        #0x422396
004223ce: cmp      r4, #0x14
004223d0: bne      #0x422390
004223d2: ldr      r1, [pc, #0x10] ; =005720ac 'ASD ELFS component is not supported'
004223d4: ldr      r0, [pc, #8] ; =005e4f84 .rdata:005e4f84
004223d6: bl       #0x426700
004223da: movs     r5, #0
004223dc: b        #0x42239a
004223de: trap     
004223e0: ldr      r7, [pc, #0x210] ; =462c8030 
004223e2: lsls     r6, r3, #1
004223e4: movs     r0, #0xac
004223e6: lsls     r7, r2, #1
004223e8: ldr      r3, [pc, #0] ; =0057207c 'ASD ELFS component Init Failed with error %d'
004223ea: lsls     r6, r3, #1
004223ec: movs     r0, #0x7c
004223ee: lsls     r7, r2, #1
004223f0: ldr      r6, [pc, #0x3c0] ; =4629466a 
004223f2: lsls     r6, r3, #1
004223f4: movs     r0, #0xd0
004223f6: lsls     r7, r2, #1
004223f8: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
004223fc: add.w    fp, sp, #0x18
00422400: mov      r7, r1
00422402: mov      r6, r0
00422404: mov.w    r1, #0x378
00422408: movs     r0, #0x3f
0042240a: movs     r4, #1
0042240c: bl       #0x426a24
00422410: mov      r5, r0
00422412: mov.w    r8, #0
00422416: cbz      r5, #0x422458
00422418: ldr      r3, [pc, #0x98] ; =005f0330 .rdata:005f0330
0042241a: strd     r3, r7, [r5]
0042241e: str.w    r8, [r0, #8]
00422422: strb.w   r8, [r0, #0x36c]
00422426: strd     r8, r8, [r0, #0x370]
