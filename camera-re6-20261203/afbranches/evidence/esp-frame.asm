00401ba8: push.w   {r4, r5, fp, lr}
00401bac: add.w    fp, sp, #8
00401bb0: movw     r1, #0x42a9
00401bb4: movt     r1, #0x40 ; =004042a9 .data:004042a9
00401bb8: movw     r2, #0x4310
00401bbc: movt     r2, #0x40 ; =00404310 .data:00404310
00401bc0: mov      r5, r0
00401bc2: ldrb     r3, [r1]
00401bc4: cbnz     r3, #0x401bfc
00401bc6: vldr     s0, [pc, #0x44]
00401bca: movs     r3, #0
00401bcc: strd     r3, r3, [r2]
00401bd0: vstr     s0, [r2, #8]
00401bd4: vstr     s0, [r2, #0xc]
00401bd8: vstr     s0, [r2, #0x10]
00401bdc: str      r3, [r2, #0x14]
00401bde: vstr     s0, [r2, #0x18]
00401be2: vstr     s0, [r2, #0x1c]
00401be6: vstr     s0, [r2, #0x20]
00401bea: strd     r3, r3, [r2, #0x24]
00401bee: strb.w   r3, [r2, #0x2c]
00401bf2: str      r3, [r2, #0x30]
00401bf4: movs     r3, #0x64
00401bf6: str      r3, [r2, #0x34]
00401bf8: movs     r3, #1
00401bfa: strb     r3, [r1]
00401bfc: adds     r4, r2, #4
00401bfe: ldm      r5!, {r0, r1, r2, r3}
00401c00: stm      r4!, {r0, r1, r2, r3}
00401c02: ldm      r5!, {r0, r1, r2, r3}
00401c04: stm      r4!, {r0, r1, r2, r3}
00401c06: pop.w    {r4, r5, fp, pc}
00401c10: push.w   {r4, r5, fp, lr}
00401c14: add.w    fp, sp, #8
00401c18: movw     r1, #0x42a9
00401c1c: movt     r1, #0x40 ; =004042a9 .data:004042a9
00401c20: movw     r2, #0x4310
00401c24: movt     r2, #0x40 ; =00404310 .data:00404310
00401c28: mov      r5, r0
00401c2a: ldrb     r3, [r1]
00401c2c: cbnz     r3, #0x401c64
00401c2e: vldr     s0, [pc, #0x44]
00401c32: movs     r3, #0
00401c34: strd     r3, r3, [r2]
00401c38: vstr     s0, [r2, #8]
00401c3c: vstr     s0, [r2, #0xc]
00401c40: vstr     s0, [r2, #0x10]
00401c44: str      r3, [r2, #0x14]
00401c46: vstr     s0, [r2, #0x18]
00401c4a: vstr     s0, [r2, #0x1c]
00401c4e: vstr     s0, [r2, #0x20]
00401c52: strd     r3, r3, [r2, #0x24]
00401c56: strb.w   r3, [r2, #0x2c]
00401c5a: str      r3, [r2, #0x30]
00401c5c: movs     r3, #0x64
00401c5e: str      r3, [r2, #0x34]
00401c60: movs     r3, #1
00401c62: strb     r3, [r1]
00401c64: adds     r4, r2, #4
00401c66: ldm      r4!, {r0, r1, r2, r3}
00401c68: stm      r5!, {r0, r1, r2, r3}
00401c6a: ldm      r4!, {r0, r1, r2, r3}
00401c6c: stm      r5!, {r0, r1, r2, r3}
00401c6e: pop.w    {r4, r5, fp, pc}

00401d38: push.w   {fp, lr}
00401d3c: mov      fp, sp
00401d3e: movw     r2, #0x42a9
00401d42: movt     r2, #0x40 ; =004042a9 .data:004042a9
00401d46: ldrb     r3, [r2]
00401d48: cmp      r3, #0
00401d4a: movw     r3, #0x4310
00401d4e: movt     r3, #0x40 ; =00404310 .data:00404310
00401d52: bne      #0x401d90
00401d54: vldr     s0, [pc, #0x40]
00401d58: movs     r1, #0
00401d5a: strd     r1, r1, [r3]
00401d5e: vstr     s0, [r3, #8]
00401d62: vstr     s0, [r3, #0xc]
00401d66: vstr     s0, [r3, #0x10]
00401d6a: str      r1, [r3, #0x14]
00401d6c: vstr     s0, [r3, #0x18]
00401d70: vstr     s0, [r3, #0x1c]
00401d74: vstr     s0, [r3, #0x20]
00401d78: strd     r1, r1, [r3, #0x24]
00401d7c: strb.w   r1, [r3, #0x2c]
00401d80: str      r1, [r3, #0x30]
00401d82: movs     r1, #0x64
00401d84: str      r1, [r3, #0x34]
00401d86: movs     r3, #1
00401d88: strb     r3, [r2]
00401d8a: str      r1, [r0]
00401d8c: pop.w    {fp, pc}
00401d90: ldr      r3, [r3, #0x34]
00401d92: str      r3, [r0]
00401d94: pop.w    {fp, pc}

00401eb8: push.w   {r3, r4, r5, r6, fp, lr}
00401ebc: add.w    fp, sp, #0x10
00401ec0: movw     r6, #0x42a9
00401ec4: movt     r6, #0x40 ; =004042a9 .data:004042a9
00401ec8: mov      r5, r2
00401eca: movw     r2, #0x4310
00401ece: movt     r2, #0x40 ; =00404310 .data:00404310
00401ed2: ldrb     r4, [r6]
00401ed4: cbnz     r4, #0x401f0a
00401ed6: vldr     s0, [pc, #0x74]
00401eda: movs     r4, #0
00401edc: strd     r4, r4, [r2]
00401ee0: vstr     s0, [r2, #8]
00401ee4: vstr     s0, [r2, #0xc]
00401ee8: vstr     s0, [r2, #0x10]
00401eec: str      r4, [r2, #0x14]
00401eee: vstr     s0, [r2, #0x18]
00401ef2: vstr     s0, [r2, #0x1c]
00401ef6: vstr     s0, [r2, #0x20]
00401efa: strd     r4, r4, [r2, #0x24]
00401efe: strb.w   r4, [r2, #0x2c]
00401f02: movs     r4, #0x64
00401f04: str      r4, [r2, #0x34]
00401f06: movs     r4, #1
00401f08: strb     r4, [r6]
00401f0a: movs     r4, #0
00401f0c: str      r4, [r2, #0x30]
00401f0e: cbnz     r0, #0x401f16
00401f10: ldr      r0, [pc, #0x34] ; =c000000d 
00401f12: pop.w    {r3, r4, r5, r6, fp, pc}
00401f16: cmp      r1, #4
00401f18: bne      #0x401f10
00401f1a: cmp      r5, #0
00401f1c: beq      #0x401f10
00401f1e: cmp      r3, #0x24
00401f20: bne      #0x401f10
00401f22: ldr      r4, [sp, #0x18]
00401f24: cmp      r4, #0
00401f26: beq      #0x401f10
00401f28: ldr      r0, [r0]
00401f2a: bl       #0x401f50
00401f2e: mov      r0, r5
00401f30: bl       #0x401c10
00401f34: add.w    r0, r5, #0x20
00401f38: bl       #0x401d38
00401f3c: movs     r3, #0x24
00401f3e: str      r3, [r4]
00401f40: movs     r0, #0
00401f42: pop.w    {r3, r4, r5, r6, fp, pc}

00401f50: push     {r0, r1}
00401f52: push.w   {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
00401f56: add.w    fp, sp, #0x20
00401f5a: movw     r3, #0x403c
00401f5e: movt     r3, #0x40 ; =0040403c .data:0040403c
00401f62: movw     r6, #0x4094
00401f66: movt     r6, #0x40 ; =00404094 .data:00404094
00401f6a: movw     r5, #0x4090
00401f6e: movt     r5, #0x40 ; =00404090 .data:00404090
00401f72: ldr      r2, [r3, #0xc]
00401f74: movw     r3, #0x4350
00401f78: movt     r3, #0x40 ; =00404350 .data:00404350
00401f7c: ldr      r0, [r5]
00401f7e: ldr      r1, [r3]
00401f80: ldr      r3, [r6]
00401f82: ldr.w    r3, [r3, #0x328]
00401f86: blx      r3
00401f88: mov      r7, r0
00401f8a: bl       #0x402308
00401f8e: cmp      r0, #0
00401f90: bge      #0x401f9e
00401f92: movs     r0, #0
00401f94: add      sp, #0x10
00401f96: pop.w    {r4, r5, r6, r7, fp}
00401f9a: ldr      pc, [sp], #0xc
00401f9e: ldr      r4, [r6]
00401fa0: ldr      r0, [r5]
00401fa2: add      r3, sp, #8
00401fa4: ldr.w    r4, [r4, #0x304]
00401fa8: str      r3, [sp]
00401faa: movs     r3, #4
00401fac: add      r2, sp, #0x28
00401fae: movs     r1, #0
00401fb0: blx      r4
00401fb2: cmp      r0, #0
00401fb4: blt      #0x401f94
00401fb6: ldr      r1, [pc, #0x24] ; =00222400 
00401fb8: ldr      r0, [r7, #8]
00401fba: ldr      r2, [sp, #8]
00401fbc: bl       #0x401fe4
00401fc0: ldr      r3, [r6]
00401fc2: ldr      r1, [sp, #8]
00401fc4: mov      r4, r0
00401fc6: ldr.w    r3, [r3, #0x340]
00401fca: ldr      r0, [r5]
00401fcc: blx      r3
00401fce: mov      r0, r4
00401fd0: add      sp, #0x10
00401fd2: pop.w    {r4, r5, r6, r7, fp}
00401fd6: ldr      pc, [sp], #0xc

00402492: ldr      r2, [pc, #0x310] ; =00222400 
00402494: ldr      r3, [sp, #0x48]
00402496: subs     r2, r3, r2
00402498: cmp      r2, #0x44
0040249a: bhi.w    #0x40277e
0040249e: tbh      [pc, r2, lsl #1]

00402574: bl       #0x4018e8
00402578: movw     r3, #0x4310
0040257c: movt     r3, #0x40 ; =00404310 .data:00404310
00402580: ldr      r3, [r3, #0x30]
00402582: cmp.w    r3, #0x708
00402586: bgt      #0x40258c
00402588: movs     r3, #1
0040258a: b        #0x40258e
0040258c: movs     r3, #0
0040258e: cbnz     r3, #0x402594
00402590: bl       #0x406074
00402594: cmp      r5, #0
00402596: beq      #0x40252e
00402598: cmp      r6, #0x20
0040259a: bne      #0x40252e
0040259c: cmp.w    r8, #0
004025a0: bne      #0x40252e
004025a2: ldr      r2, [sp, #0xc]
004025a4: cmp      r2, #0
004025a6: bne      #0x40252e
004025a8: cmp      r7, #0
004025aa: bne      #0x40252e
004025ac: mov      r0, r5
004025ae: bl       #0x401ba8
004025b2: movs     r2, #0
004025b4: b        #0x402780

0040261e: mov      r3, r0
00402620: mov      r0, r5
00402622: mov      r2, r8
00402624: mov      r1, r6
00402626: str      r7, [sp]
00402628: bl       #0x401eb8
0040262c: ldr      r3, [sp, #8]
0040262e: mov      r2, r0
00402630: b        #0x402782
