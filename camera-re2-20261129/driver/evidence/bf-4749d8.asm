004749d8: push.w   {r3, r4, r5, r6, r7, r8, fp, lr}
004749dc: add.w    fp, sp, #0x18
004749e0: mov      r4, r1
004749e2: ldr      r3, [r4, #4]
004749e4: mov.w    r8, #1
004749e8: ldr      r2, [pc, #0x12c] ; =10500018 
004749ea: ldr      r1, [pc, #0x128] ; =10400009 
004749ec: orr.w    r3, r3, r8
004749f0: str      r3, [r4, #4]
004749f2: movs     r3, #0x24
004749f4: mov      r0, r4
004749f6: bl       #0x46bcb4
004749fa: mov      r7, r0
004749fc: cbnz     r7, #0x474a06
004749fe: mvn      r0, #0x106
00474a02: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
00474a06: ldr      r2, [pc, #0x108] ; =1050001a 
00474a08: ldr      r1, [pc, #0x100] ; =1040000b 
00474a0a: movs     r3, #0x24
00474a0c: mov      r0, r4
00474a0e: bl       #0x46bcb4
00474a12: mov      r6, r0
00474a14: cmp      r6, #0
00474a16: beq      #0x4749fe
00474a18: ldr      r1, [pc, #0xec] ; =1040000a 
00474a1a: ldr      r2, [pc, #0xe8] ; =10500003 
00474a1c: movs     r3, #0x16
00474a1e: mov      r0, r4
00474a20: bl       #0x46bcb4
00474a24: mov      r5, r0
00474a26: cmp      r5, #0
00474a28: beq      #0x4749fe
00474a2a: ldr      r1, [pc, #0xd4] ; =1040000c 
00474a2c: movs     r3, #0x16
00474a2e: mov      r0, r4
00474a30: bl       #0x46bcb4
00474a34: cmp      r0, #0
00474a36: beq      #0x4749fe
00474a38: vldr     s0, [pc, #0xc0]
00474a3c: movs     r2, #0x12
00474a3e: strh     r2, [r7, #0x20]
00474a40: mov.w    r3, #0x280
00474a44: vstr     s0, [r7, #0x10]
00474a48: vstr     s0, [r7, #0x14]
00474a4c: vldr     s0, [pc, #0xa8]
00474a50: movs     r2, #0xe
00474a52: strd     r3, r3, [r7]
00474a56: strd     r3, r3, [r7, #8]
00474a5a: vstr     s0, [r7, #0x18]
00474a5e: vstr     s0, [r7, #0x1c]
00474a62: strh     r2, [r7, #0x22]
00474a64: str      r3, [r6]
00474a66: ldr      r3, [r7, #4]
00474a68: vldr     s0, [pc, #0x88]
00474a6c: movs     r2, #0
00474a6e: str      r3, [r6, #4]
00474a70: ldr      r3, [r7, #8]
00474a72: str      r3, [r6, #8]
00474a74: ldr      r3, [r7, #0xc]
00474a76: str      r3, [r6, #0xc]
00474a78: ldr      r3, [r7, #0x10]
00474a7a: str      r3, [r6, #0x10]
00474a7c: ldr      r3, [r7, #0x14]
00474a7e: str      r3, [r6, #0x14]
00474a80: ldr      r3, [r7, #0x18]
00474a82: str      r3, [r6, #0x18]
00474a84: ldr      r3, [r7, #0x1c]
00474a86: vstr     s0, [r6, #0x20]
00474a8a: str      r3, [r6, #0x1c]
00474a8c: movs     r3, #2
00474a8e: strb     r3, [r5, #4]
00474a90: movs     r3, #3
00474a92: strb     r3, [r5, #5]
00474a94: movs     r3, #5
00474a96: strb     r3, [r5, #6]
00474a98: movs     r3, #8
00474a9a: strb     r3, [r5, #7]
00474a9c: mvn      r3, #7
00474aa0: strb     r3, [r5, #0xe]
00474aa2: mvn      r3, #4
00474aa6: strb     r3, [r5, #0xf]
00474aa8: mvn      r3, #2
00474aac: strb     r3, [r5, #0x10]
00474aae: mvn      r3, #1
00474ab2: strb     r3, [r5, #0x11]
00474ab4: mvns     r3, r2
00474ab6: strb     r3, [r5, #0x12]
00474ab8: strb     r2, [r5]
00474aba: strb     r2, [r5, #1]
00474abc: strb     r2, [r5, #2]
00474abe: strb.w   r8, [r5, #3]
00474ac2: ldr      r3, [r5]
00474ac4: strb     r2, [r5, #8]
00474ac6: strb     r2, [r5, #9]
00474ac8: strb     r2, [r5, #0xa]
00474aca: strb     r2, [r5, #0xb]
00474acc: strb     r2, [r5, #0xc]
00474ace: strb     r2, [r5, #0xd]
00474ad0: strb     r2, [r5, #0x13]
00474ad2: strb     r2, [r5, #0x14]
00474ad4: strb     r2, [r5, #0x15]
00474ad6: str      r3, [r0]
00474ad8: ldr      r3, [r5, #4]
00474ada: str      r3, [r0, #4]
00474adc: ldr      r3, [r5, #8]
00474ade: str      r3, [r0, #8]
00474ae0: ldr      r3, [r5, #0xc]
00474ae2: str      r3, [r0, #0xc]
00474ae4: ldr      r3, [r5, #0x10]
00474ae6: str      r3, [r0, #0x10]
00474ae8: ldrh     r3, [r5, #0x14]
00474aea: strh     r3, [r0, #0x14]
00474aec: movs     r0, #0
00474aee: pop.w    {r3, r4, r5, r6, r7, r8, fp, pc}
00474af2: trap     
00474af4: movs     r0, r0
00474af6: subs     r7, #0x80
00474af8: adds     r3, #0x33
00474afa: subs     r7, #0x73
00474afc: ldm      r4!, {r0, r2, r3, r6, r7}
00474afe: subs     r5, #0x4c
00474b00: movs     r4, r1
00474b02: asrs     r0, r0, #1
00474b04: movs     r3, r0
00474b06: asrs     r0, r2, #1
00474b08: movs     r2, r1
00474b0a: asrs     r0, r0, #1
00474b0c: movs     r3, r1
00474b0e: asrs     r0, r0, #1
00474b10: movs     r2, r3
00474b12: asrs     r0, r2, #1
00474b14: movs     r1, r1
00474b16: asrs     r0, r0, #1
00474b18: movs     r0, r3
00474b1a: asrs     r0, r2, #1
00474b1c: push.w   {r4, r5, r6, r7, fp, lr}
00474b20: add.w    fp, sp, #0x10
00474b24: vldr     s1, [r1, #4]
00474b28: mov      r4, r3
00474b2a: mov      r6, r2
00474b2c: vcmpe.f32 s1, #0
00474b30: vmrs     apsr_nzcv, fpscr
00474b34: blo.w    #0x474cee
00474b38: vldr     s0, [pc, #0x1c0]
00474b3c: vcmpe.f32 s1, s0
00474b40: vmrs     apsr_nzcv, fpscr
00474b44: bgt.w    #0x474cee
00474b48: vldr     s1, [r1, #8]
00474b4c: vcmpe.f32 s1, #0
00474b50: vmrs     apsr_nzcv, fpscr
00474b54: blo.w    #0x474cee
