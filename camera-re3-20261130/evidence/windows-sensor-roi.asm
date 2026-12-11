00411240: bl       #0x40f138
00411244: ldrh     r2, [r4, #8]
00411246: mov      r0, sp
00411248: mov.w    r1, #0x210
0041124c: bl       #0x40f138
00411250: ldrh     r2, [r4, #8]
00411252: mov      r0, sp
00411254: movw     r1, #0x212
00411258: bl       #0x40f138
0041125c: ldrh     r2, [r4, #8]
0041125e: mov      r0, sp
00411260: mov.w    r1, #0x214
00411264: bl       #0x40f138
00411268: ldr      r2, [r4, #4]
0041126a: cbz      r2, #0x4112a4
0041126c: ldrh     r3, [r4, #0x2c]
0041126e: add.w    r3, r3, r3, lsl #2
00411272: add.w    r3, r2, r3, lsl #2
00411276: ldr      r3, [r3, #0x10]
00411278: cmp      r3, #1
0041127a: bne      #0x4112a4
0041127c: ldr      r1, [pc, #0x3c] ; =0042d0c8 'cam_drv_SMIApp_update_configs() config AF ROIs'
0041127e: ldr      r0, [pc, #0x38] ; =00438c68 .rdata:00438c68
00411280: bl       #0x41f458
00411284: ldrh     r1, [r4, #0x2c]
00411286: ldr      r3, [r4, #4]
00411288: add.w    r2, r1, r1, lsl #2
0041128c: add.w    r0, r3, r2, lsl #2
00411290: bl       #0x417028
00411294: ldrh     r3, [r4, #0x2c]
00411296: add.w    r2, r3, r3, lsl #2
0041129a: ldr      r3, [r4, #4]
0041129c: add.w    r3, r3, r2, lsl #2
004112a0: str.w    sb, [r3, #0x10]
004112a4: ldr      r1, [pc, #0xc] ; =0042d0f8 '<- cam_drv_SMIApp_update_configs()'
004112a6: ldr      r0, [pc, #8] ; =004386e8 .rdata:004386e8
004112a8: bl       #0x41f458
004112ac: pop.w    {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
004112b0: strh     r0, [r5, #0x36]
004112b2: lsls     r3, r0, #1
004112b4: beq      #0x4112a8
004112b6: lsls     r2, r0, #1
004112b8: ldrh     r0, [r5, #0x22]
004112ba: lsls     r3, r0, #1
004112bc: beq      #0x411250
004112be: lsls     r2, r0, #1
004112c0: lsrs     r0, r3, #0x16
004112c2: lsls     r6, r0, #1
004112c4: str      r3, [sp, #0xa0]
004112c6: lsls     r3, r0, #1
004112c8: beq      #0x411224
004112ca: lsls     r2, r0, #1
004112cc: cbz      r0, #0x411320
004112ce: lsls     r3, r0, #2
004112d0: cbz      r4, #0x41133e
004112d2: lsls     r3, r0, #2
004112d4: ldrb     r0, [r3, #0x1b]
004112d6: lsls     r3, r0, #1
004112d8: beq      #0x411204
004112da: lsls     r2, r0, #1
004112dc: subs     r4, r1, #3
004112de: lsls     r3, r0, #2
004112e0: ldrb     r4, [r2, #9]
004112e2: lsls     r3, r0, #1
004112e4: beq      #0x4113c8
004112e6: lsls     r2, r0, #1
004112e8: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004112ec: add.w    fp, sp, #0x1c
004112f0: bl       #0x401514
004112f4: sub      sp, #0x1e0
004112f6: ldr.w    r3, [pc, #0x5c0] ; =0083a0d8 .data:0083a0d8
004112fa: ldr.w    r1, [pc, #0x5b8] ; =0042d11c '-> cam_drv_SMIApp_create_positional_map (p_data: 0x%p)'
004112fe: mov      r2, r0
00411300: ldr      r3, [r3]
00411302: ldr.w    r0, [pc, #0x5ac] ; =00438aa8 .rdata:00438aa8
00411306: movs     r7, #0
00411308: ldrh     r4, [r3, #4]
0041130a: movs     r3, #0
0041130c: strd     r3, r4, [sp, #8]
00411310: strd     r3, r3, [sp, #0x48]
00411314: str      r3, [sp, #0x50]
00411316: str      r3, [sp, #0x3c]
00411318: movs     r3, #2
0041131a: strd     r2, r3, [sp, #0x20]
0041131e: movs     r3, #0
00411320: str      r3, [sp, #0x10]
00411322: str      r3, [sp, #0x2c]
00411324: strd     r3, r3, [sp, #0x18]
00411328: str      r7, [sp]
0041132a: movs     r6, #1
0041132c: bl       #0x41f458
00411330: ldr.w    r5, [pc, #0x558] ; =00831f54 .data:00831f54
00411334: ldr      r3, [r5]
00411336: cbnz     r3, #0x411340
00411338: add.w    r3, r4, r4, lsl #2
0041133c: lsrs     r4, r3, #2
0041133e: str      r4, [sp, #0xc]
00411340: ldr.w    r4, [pc, #0x528] ; =0083a438 .data:0083a438
00411344: mov.w    r2, #0x174
00411348: movs     r1, #0
0041134a: mov      r0, r4
0041134c: bl       #0x401fe0
00411350: movs     r3, #5
00411352: strh     r3, [r4]
00411354: mov.w    r3, #0x200
00411358: strh     r3, [r4, #6]
0041135a: adds     r3, r3, #1
0041135c: strh     r3, [r4, #0xc]
0041135e: movw     r3, #0x202
00411362: strh     r3, [r4, #0x12]
00411364: adds     r3, r3, #1
00411366: strh     r3, [r4, #0x18]
00411368: mov.w    r3, #0x204
0041136c: strh     r3, [r4, #0x1e]
0041136e: adds     r3, r3, #1
00411370: strh     r3, [r4, #0x24]
00411372: movw     r3, #0x20e
00411376: strh     r3, [r4, #0x2a]
00411378: adds     r3, r3, #1
0041137a: strh     r3, [r4, #0x30]
0041137c: mov.w    r3, #0x300
00411380: strh     r3, [r4, #0x36]
00411382: adds     r3, r3, #1
00411384: strh     r3, [r4, #0x3c]
00411386: movw     r3, #0x302
0041138a: strh.w   r3, [r4, #0x42]
0041138e: adds     r3, r3, #1
00411390: strh.w   r3, [r4, #0x48]
00411394: mov.w    r3, #0x304
00411398: strh.w   r3, [r4, #0x4e]
0041139c: adds     r3, r3, #1
0041139e: strh.w   r3, [r4, #0x54]
004113a2: movw     r3, #0x306
004113a6: strh.w   r3, [r4, #0x5a]
004113aa: adds     r3, r3, #1
004113ac: strh.w   r3, [r4, #0x60]
004113b0: movw     r3, #0x342
004113b4: strh.w   r3, [r4, #0x66]
004113b8: adds     r3, r3, #1
004113ba: strh.w   r3, [r4, #0x6c]
