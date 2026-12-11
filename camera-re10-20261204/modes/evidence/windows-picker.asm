# owner PE VA=0x4049a4, file=0x3da4
004049a4: push     {r0, r1, r2, r3}
004049a6: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004049aa: add.w    fp, sp, #0x1c
004049ae: vpush    {d8, d9}
004049b2: bl       #0x401514
004049b6: sub      sp, #0x58
004049b8: ldr      r5, [pc, #0x44] ; =008390c0 .data:008390c0
004049ba: ldr.w    sl, [pc, #0x40] ; =0002b77c 
004049be: str      r3, [sp, #8]
004049c0: ldr      r6, [r5]
004049c2: str      r3, [sp, #0x9c]
004049c4: vldr     s16, [pc, #0x30]
004049c8: ldr.w    r3, [r6, sl]
004049cc: mov      r4, r2
004049ce: ldr      r2, [sp, #0xac]
004049d0: strd     r3, r3, [sp, #0x10]
004049d4: movs     r3, #0
004049d6: vldr     s17, [pc, #0x1c]
004049da: str      r3, [sp, #0xc]
004049dc: vmov.f32 s18, s0
004049e0: strd     r1, r4, [sp, #0x94]
004049e4: mov      r8, r1
004049e6: mov      sb, r0
004049e8: str      r2, [sp, #0x1c]
004049ea: vmov.f32 s19, s16
004049ee: cbnz     r2, #0x404a04
004049f0: movs     r4, #0x1d
004049f2: b        #0x404d72
004049f4: ldr      r0, [r5, #0x30]
004049f6: ldr      r6, [pc, #0x1b8] ; =f04f9302 
004049f8: movs     r0, r0
004049fa: movs     r0, r0
004049fc: .byte    0x7c, 0xb7
004049fe: movs     r2, r0
00404a00: str      r0, [sp, #0x300]
00404a02: lsls     r3, r0, #2
00404a04: movs     r3, #0x64
00404a06: mul      r1, r8, r3
00404a0a: mov      r0, r4
00404a0c: cbnz     r0, #0x404a10
00404a0e: .byte    0xf9, 0xde
00404a10: bl       #0x4010bc
00404a14: ldr      r3, [pc, #0x3c8] ; =0002b778 
00404a16: mov      r1, r0
00404a18: ldr      r2, [pc, #0x37c] ; =004351d0 .rdata:004351d0
00404a1a: ldrb     r3, [r6, r3]
00404a1c: str      r1, [sp, #0x20]
00404a1e: cmp      r3, #0
00404a20: beq      #0x404b16
00404a22: ldr      r1, [pc, #0x3b8] ; =004242f0 'bSensorModeKeepStreaming is set, look for sensor mode with that support HS still'
00404a24: mov      r0, r2
00404a26: bl       #0x41f458
00404a2a: ldr.w    lr, [sp, #0xa8]
00404a2e: ldr      r4, [pc, #0x3a8] ; =0001046a 
00404a30: mov.w    sb, #8
00404a34: cmp      lr, r4
00404a36: bhs      #0x404a54
00404a38: ldr      r1, [pc, #0x398] ; =00424344 'faster than 15 fps HS_STILL, cap at 15fps'
00404a3a: ldr      r0, [pc, #0x394] ; =004352e0 .rdata:004352e0
00404a3c: bl       #0x41f458
00404a40: ldr      r3, [sp, #0x9c]
00404a42: ldr.w    r8, [sp, #0x94]
00404a46: ldr      r6, [r5]
00404a48: ldr      r1, [sp, #0x20]
00404a4a: mov      lr, r4
00404a4c: str      r4, [sp, #0xa8]
00404a4e: ldr      r4, [sp, #0x98]
00404a50: str      r3, [sp, #8]
00404a52: b        #0x404b1a
00404a54: ldr      r3, [sp, #0x9c]
00404a56: ldrd     r8, r4, [sp, #0x94]
00404a5a: ldr      r6, [r5]
00404a5c: str      r3, [sp, #8]
00404a5e: ldr      r7, [sp, #8]
00404a60: ldr.w    r0, [r6, sl]
00404a64: movs     r3, #0
00404a66: str      r3, [sp, #8]
00404a68: cmp      r0, #0
00404a6a: beq.w    #0x404ce2
00404a6e: vmov     s0, r8
00404a72: vmov     s1, r4
00404a76: ldr      r3, [pc, #0x330] ; =0002b3b8 
00404a78: mov      r2, r6
00404a7a: vcvt.f32.s32 s3, s0
00404a7e: vcvt.f32.s32 s4, s1
00404a82: str      r2, [sp, #0x18]
00404a84: movw     r5, #0x8e8
00404a88: movw     r1, #0x8a4
00404a8c: ldr.w    sl, [r2, r3]
00404a90: ldr      r2, [sp, #0x20]
00404a92: mla      r1, sl, r1, r6
00404a96: ldr.w    r3, [r1, #0x8dc]
00404a9a: subs     r2, r2, r3
00404a9c: eor.w    r3, r2, r2, asr #31
00404aa0: sub.w    r3, r3, r2, asr #31
00404aa4: cmp      r3, #7
00404aa6: bgt.w    #0x404cca
00404aaa: ldr.w    r3, [r1, #0x8a8]
00404aae: cmp      r3, lr
00404ab0: bls      #0x404aba
00404ab2: cmp.w    sb, #2
00404ab6: bne.w    #0x404cca
00404aba: ldr.w    r3, [r1, #0x94]
00404abe: tst.w    r3, sb
00404ac2: beq.w    #0x404cca
00404ac6: ldr.w    r2, [r1, #0x880]
00404aca: cmp      r2, r8
00404acc: blt.w    #0x404c18
00404ad0: ldr.w    r3, [r1, #0x884]
00404ad4: cmp      r3, r4
00404ad6: blt.w    #0x404c18
00404ada: vcmp.f32 s16, #0
00404ade: vmrs     apsr_nzcv, fpscr
00404ae2: bne      #0x404bde
00404ae4: vcmp.f32 s18, #0
00404ae8: vmrs     apsr_nzcv, fpscr
00404aec: beq      #0x404afe
00404aee: adds     r3, r1, r5
00404af0: vldr     s0, [r3]
00404af4: vcmp.f32 s18, s0
00404af8: vmrs     apsr_nzcv, fpscr
00404afc: bne      #0x404bde
00404afe: ldr      r3, [sp, #0xc]
00404b00: str.w    sl, [sp, #0x14]
00404b04: cmp      r3, #0
00404b06: beq.w    #0x404ce2
00404b0a: ldr      r2, [r1, #0x7c]
00404b0c: adds     r3, r1, r5
00404b0e: vldr     s16, [r3]
00404b12: str      r2, [sp, #0xc]
00404b14: b        #0x404be0
00404b16: ldr.w    lr, [sp, #0xa8]
00404b1a: mov.w    r7, #0x20000000
00404b1e: cmp.w    sb, #4
00404b22: bne      #0x404bb6
00404b24: mov.w    r2, #0x2d0
00404b28: cmp.w    r8, #0x320
00404b2c: bne      #0x404b3e
00404b2e: cmp.w    r4, #0x1c0
00404b32: bne      #0x404b3e
00404b34: mov.w    r3, #0x500
00404b38: strd     r3, r2, [sp, #0x94]
00404b3c: mov      r4, r2
00404b3e: movw     r3, #0x7a12
00404b42: cmp      lr, r3
00404b44: mov      sb, r7
00404b46: bhs      #0x404b5a
00404b48: ldr      r1, [pc, #0x280] ; =00424370 'faster than 32 fps video, treated as HS video'
00404b4a: ldr      r0, [pc, #0x27c] ; =00435570 .rdata:00435570
00404b4c: bl       #0x41f458
00404b50: mov.w    sb, #0x40000000
00404b54: ldr.w    lr, [sp, #0xa8]
00404b58: b        #0x404a54
00404b5a: ldr      r3, [sp, #0xb0]
00404b5c: tst.w    r3, #0x10
00404b60: bne      #0x404bc2
00404b62: movw     r3, #0x963d
00404b66: cmp      lr, r3
00404b68: bhs      #0x404b90
00404b6a: ldr      r3, [pc, #0x258] ; =0002e738 
00404b6c: ldrb     r3, [r6, r3]
00404b6e: cmp      r3, #1
00404b70: bne      #0x404bc2
00404b72: cmp      r1, #0xaa
00404b74: blo      #0x404bc2
00404b76: cmp      r4, r2
00404b78: ble      #0x404bc2
00404b7a: ldr      r3, [r6, #0x74]
00404b7c: cmp      r3, r2
00404b7e: bge      #0x404b82
00404b80: cbnz     r3, #0x404bc2
00404b82: ldr      r1, [pc, #0x23c] ; =004243a0 '>26fps >=720 resolution 16:9 video, treated as HQ video'
00404b84: ldr      r0, [pc, #0x234] ; =00435410 .rdata:00435410
00404b86: bl       #0x41f458
00404b8a: mov.w    sb, #-0x80000000
00404b8e: b        #0x404b54
00404b90: cmp      r4, r2
00404b92: ble      #0x404bc2
00404b94: ldr      r3, [r6, #0x74]
00404b96: cmp      r3, r2
00404b98: bge      #0x404b9c
00404b9a: cbnz     r3, #0x404bc2
00404b9c: ldr      r1, [pc, #0x218] ; =004243d8 '26fps or slower + >=720 resolution video, treated as HQ video'
00404b9e: ldr      r0, [pc, #0x214] ; =004353b0 .rdata:004353b0
00404ba0: bl       #0x41f458
00404ba4: ldr      r3, [sp, #0x9c]
00404ba6: ldr.w    lr, [sp, #0xa8]
00404baa: ldrd     r8, r4, [sp, #0x94]
00404bae: ldr      r6, [r5]
00404bb0: str      r3, [sp, #8]
00404bb2: mov.w    sb, #-0x80000000
00404bb6: cmp      sb, r7
00404bb8: beq      #0x404bc2
00404bba: cmp.w    sb, #1
00404bbe: bne.w    #0x404a5e
00404bc2: ldr      r1, [pc, #0x1ec] ; =00424418 'Pixel rate is valid criteria, mode with lower pixel rate is preferred'
00404bc4: ldr      r0, [pc, #0x1e4] ; =00435300 .rdata:00435300
00404bc6: bl       #0x41f458
00404bca: mvn      r3, #0
00404bce: ldr.w    lr, [sp, #0xa8]
00404bd2: ldr      r7, [sp, #0x9c]
00404bd4: ldrd     r8, r4, [sp, #0x94]
00404bd8: ldr      r6, [r5]
00404bda: str      r3, [sp, #0xc]
00404bdc: b        #0x404a60
00404bde: ldr      r2, [sp, #0xc]
00404be0: adds     r3, r1, r5
00404be2: vldr     s0, [r3]
00404be6: vcmpe.f32 s18, s0
00404bea: vmrs     apsr_nzcv, fpscr
00404bee: blt      #0x404bfa
00404bf0: vcmpe.f32 s16, s0
00404bf4: vmrs     apsr_nzcv, fpscr
00404bf8: blo      #0x404c0a
00404bfa: vcmp.f32 s16, s0
00404bfe: vmrs     apsr_nzcv, fpscr
00404c02: bne      #0x404cca
00404c04: ldr      r3, [r1, #0x7c]
00404c06: cmp      r2, r3
00404c08: bls      #0x404cca
00404c0a: ldr      r1, [r1, #0x7c]
00404c0c: str.w    sl, [sp, #0x14]
00404c10: vmov.f32 s16, s0
00404c14: str      r1, [sp, #0xc]
00404c16: b        #0x404cca
00404c18: cmp      r2, r7
00404c1a: blt      #0x404cca
00404c1c: ldr.w    r3, [r1, #0x884]
00404c20: ldr      r5, [sp, #0xa0]
00404c22: cmp      r3, r5
00404c24: movw     r5, #0x8e8
00404c28: blt      #0x404cca
00404c2a: vmov     s0, r2
00404c2e: vmov     s1, r3
00404c32: vcvt.f32.s32 s0, s0
00404c36: vcvt.f32.s32 s1, s1
00404c3a: vdiv.f32 s2, s3, s0
00404c3e: vdiv.f32 s0, s4, s1
00404c42: vcmpe.f32 s2, s0
00404c46: vmrs     apsr_nzcv, fpscr
00404c4a: bgt      #0x404c50
00404c4c: vmov.f32 s2, s0
00404c50: vcmpe.f32 s2, s17
00404c54: vmrs     apsr_nzcv, fpscr
00404c58: blo      #0x404c6c
00404c5a: vcmp.f32 s2, s17
00404c5e: vmrs     apsr_nzcv, fpscr
00404c62: bne      #0x404cca
00404c64: ldr      r3, [r1, #0x7c]
00404c66: ldr      r2, [sp, #0xc]
00404c68: cmp      r2, r3
00404c6a: bls      #0x404cca
00404c6c: vcmp.f32 s19, #0
00404c70: vmrs     apsr_nzcv, fpscr
00404c74: bne      #0x404ca2
00404c76: vcmp.f32 s18, #0
00404c7a: vmrs     apsr_nzcv, fpscr
00404c7e: beq      #0x404c90
00404c80: adds     r3, r1, r5
00404c82: vldr     s0, [r3]
00404c86: vcmp.f32 s18, s0
00404c8a: vmrs     apsr_nzcv, fpscr
00404c8e: bne      #0x404ca2
00404c90: adds     r3, r1, r5
00404c92: str.w    sl, [sp, #0x10]
00404c96: vldr     s19, [r3]
00404c9a: ldr      r3, [r1, #0x7c]
00404c9c: vmov.f32 s17, s2
00404ca0: str      r3, [sp, #0xc]
00404ca2: adds     r3, r1, r5
00404ca4: vldr     s0, [r3]
00404ca8: vcmpe.f32 s18, s0
00404cac: vmrs     apsr_nzcv, fpscr
00404cb0: blt      #0x404cca
00404cb2: vcmpe.f32 s19, s0
00404cb6: vmrs     apsr_nzcv, fpscr
00404cba: bhs      #0x404cca
00404cbc: ldr      r3, [r1, #0x7c]
00404cbe: strd     r3, sl, [sp, #0xc]
00404cc2: vmov.f32 s17, s2
00404cc6: vmov.f32 s19, s0
00404cca: ldr      r3, [sp, #8]
00404ccc: ldr      r2, [sp, #0x18]
00404cce: movw     r1, #0x8a4
00404cd2: adds     r3, r3, #1
00404cd4: adds     r2, #0xc
00404cd6: str      r3, [sp, #8]
00404cd8: cmp      r3, r0
00404cda: ldr      r3, [pc, #0xcc] ; =0002b3b8 
00404cdc: str      r2, [sp, #0x18]
00404cde: blo.w    #0x404a8c
00404ce2: ldr      r3, [sp, #0x14]
00404ce4: cmp      r3, r0
00404ce6: bhs      #0x404cf0
00404ce8: ldr      r1, [sp, #0x1c]
00404cea: movs     r4, #0
00404cec: str      r3, [r1]
00404cee: b        #0x404d72
00404cf0: ldr      r2, [sp, #0x10]
00404cf2: cmp      r2, r0
00404cf4: bhs      #0x404d16
00404cf6: vldr     s0, [pc, #0xac]
00404cfa: ldr      r1, [sp, #0x1c]
00404cfc: ldr      r0, [pc, #0xa0] ; =00435500 .rdata:00435500
00404cfe: movs     r4, #0
00404d00: vmul.f32 s0, s17, s0
00404d04: str      r2, [r1]
00404d06: ldr      r1, [pc, #0x94] ; =00424460 'FindSensorMode: Upscaling sensor mode %d by %d/1000'
00404d08: vcvt.u32.f32 s0, s0
00404d0c: vmov     r3, s0
00404d10: bl       #0x41f458
00404d14: b        #0x404d72
00404d16: ldr      r3, [pc, #0x80] ; =004351d0 .rdata:004351d0
00404d18: ldr      r1, [pc, #0x78] ; =00424494 'FindSensorMode: Matching sensor mode not found'
00404d1a: add.w    r0, r3, #0xf0
00404d1e: bl       #0x41f458
00404d22: ldr      r2, [pc, #0x6c] ; =00460d50 .data:00460d50
00404d24: ldr      r3, [r2]
00404d26: cmp      r3, #5
00404d28: bls      #0x404d70
00404d2a: ldr      r3, [r2, #0xc]
00404d2c: tst.w    r3, #0x4000
00404d30: beq      #0x404d44
00404d32: ldrd     r3, r1, [r2, #0x10]
00404d36: and      r0, r1, #0x4000
00404d3a: cbnz     r3, #0x404d44
00404d3c: cmp      r0, r1
00404d3e: it       eq
00404d40: moveq    r3, #1
00404d42: beq      #0x404d46
00404d44: movs     r3, #0
00404d46: cbz      r3, #0x404d70
00404d48: ldr      r4, [pc, #0x40] ; =004244c8 'L"FindSensorMode: Matching sensor mode not found"'
00404d4a: mov      r0, r4
00404d4c: bl       #0x4220dc
00404d50: movs     r3, #0
00404d52: strd     r4, r3, [sp, #0x48]
00404d56: adds     r3, r0, #1
00404d58: lsls     r3, r3, #1
00404d5a: str      r3, [sp, #0x50]
00404d5c: movs     r3, #0
00404d5e: str      r3, [sp, #0x54]
00404d60: add      r3, sp, #0x28
00404d62: str      r3, [sp, #4]
00404d64: movs     r3, #3
00404d66: str      r3, [sp]
00404d68: ldr      r3, [pc, #0x1c] ; =0043d330 .rdata:0043d330
00404d6a: adds     r1, r3, #1
00404d6c: bl       #0x401000
00404d70: movs     r4, #1
00404d72: mov      r0, r4
