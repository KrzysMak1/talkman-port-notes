00537a78: push.w   {r1, r2, r3, r4, r5, r6, r7, r8, fp, lr}
00537a7c: add.w    fp, sp, #0x20
00537a80: mov      r7, r0
00537a82: movs     r0, #0
00537a84: mov      r5, r3
00537a86: mov      r4, r1
00537a88: cbnz     r2, #0x537a96
00537a8a: cmp      r5, #0
00537a8c: beq      #0x537b52
00537a8e: mov.w    r2, #0x354
00537a92: str      r2, [r5]
00537a94: b        #0x537b52
00537a96: mov.w    r6, #0x354
00537a9a: cmp      r2, r6
00537a9c: it       lo
00537a9e: movlo    r0, #2
00537aa0: blo      #0x537b52
00537aa2: cbnz     r4, #0x537aa8
00537aa4: movs     r0, #0xe
00537aa6: b        #0x537b52
00537aa8: mov      r2, r6
00537aaa: movs     r1, #0
00537aac: mov      r0, r4
00537aae: bl       #0x401040
00537ab2: mov.w    r3, #0x20000
00537ab6: strd     r6, r3, [r4]
00537aba: cbz      r5, #0x537abe
00537abc: str      r6, [r5]
00537abe: mov.w    r8, #0
00537ac2: movs     r3, #8
00537ac4: strd     r8, r8, [r4, #0x30]
00537ac8: strd     r8, r3, [r4, #0x38]
00537acc: movs     r3, #1
00537ace: strd     r3, r8, [r4, #0x40]
00537ad2: mov.w    r3, #0x800
00537ad6: str      r3, [r4, #0x48]
00537ad8: ldr      r3, [r7, #4]
00537ada: mov      r1, sp
00537adc: mov      r0, r3
00537ade: ldr      r3, [r3]
00537ae0: ldr.w    r3, [r3, #0x6d4]
00537ae4: blx      r3
00537ae6: ldrh.w   r2, [sp]
00537aea: mov.w    r6, #0x304
00537aee: movs     r5, #1
00537af0: cmp      r2, r6
00537af2: bls      #0x537b02
00537af4: ldr      r0, [pc, #0x68] ; =005f0d38 .rdata:005f0d38
00537af6: ldr      r1, [pc, #0x60] ; =005929e8 'CCameraStatsProcessor::GetParsedLumiaInfoFrameStats isPdafDataAvailable = false'
00537af8: bl       #0x426700
00537afc: ldrh.w   r2, [sp]
00537b00: movs     r5, #0
00537b02: ldr      r1, [sp, #4]
00537b04: cbnz     r1, #0x537b16
00537b06: ldr      r0, [pc, #0x54] ; =005f0d48 .rdata:005f0d48
00537b08: ldr      r1, [pc, #0x4c] ; =005929e8 'CCameraStatsProcessor::GetParsedLumiaInfoFrameStats isPdafDataAvailable = false'
00537b0a: bl       #0x426700
00537b0e: ldr      r1, [sp, #4]
00537b10: ldrh.w   r2, [sp]
00537b14: movs     r5, #0
00537b16: cbz      r5, #0x537b20
00537b18: add.w    r0, r4, #0x50
00537b1c: bl       #0x4010e0
00537b20: movs     r3, #0
00537b22: strh.w   r3, [sp]
00537b26: str      r3, [sp, #4]
00537b28: ldr      r3, [r7, #4]
00537b2a: mov      r1, sp
00537b2c: mov      r0, r3
00537b2e: ldr      r3, [r3]
00537b30: ldr.w    r3, [r3, #0x6d8]
00537b34: blx      r3
00537b36: ldr      r2, [r4, #0x3c]
00537b38: ldr      r3, [r4, #0x30]
00537b3a: orrs     r3, r2
00537b3c: str      r3, [r4, #0x30]
00537b3e: ldr      r2, [r4, #0x48]
00537b40: ldr      r3, [r4, #0x34]
00537b42: orrs     r3, r2
00537b44: str      r3, [r4, #0x34]
00537b46: cbz      r5, #0x537b4c
00537b48: str      r6, [r4, #0x4c]
00537b4a: b        #0x537b52
00537b4c: str.w    r8, [r4, #0x4c]
00537b50: movs     r0, #0x23
00537b52: pop.w    {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
00537b56: trap     
00537b58: cmp      r1, #0xe8
00537b5a: lsls     r1, r3, #1
00537b5c: lsrs     r0, r1, #0x15
00537b5e: lsls     r7, r3, #1
00537b60: lsrs     r0, r7, #0x14
00537b62: lsls     r7, r3, #1
00537b64: push.w   {r3, r4, fp, lr}
00537b68: add.w    fp, sp, #8
00537b6c: mov      r4, r0
00537b6e: cbz      r4, #0x537b80
00537b70: ldr      r3, [r4]
00537b72: movs     r1, #0
00537b74: ldr      r3, [r3, #0x54]
00537b76: blx      r3
00537b78: mov      r1, r4
00537b7a: movs     r0, #0x42
00537b7c: bl       #0x426a8c
00537b80: pop.w    {r3, r4, fp, pc}
00537b84: push.w   {r2, r3, r4, r5, fp, lr}
00537b88: add.w    fp, sp, #0x10
00537b8c: ldr      r1, [pc, #0x70] ; =00592b44 'EspElfsPlugIn: DestroyInstance'
00537b8e: mov      r4, r0
00537b90: ldr      r0, [pc, #0x68] ; =005f0e78 .rdata:005f0e78
00537b92: bl       #0x426700
00537b96: ldr      r3, [r4, #8]
00537b98: cbz      r3, #0x537bd8
00537b9a: ldr      r0, [r3, #4]
00537b9c: movs     r5, #0
00537b9e: ldr      r3, [r0, #4]
00537ba0: cbz      r3, #0x537bba
00537ba2: ldr      r1, [pc, #0x54] ; =00222414 
00537ba4: movs     r3, #0
00537ba6: movs     r2, #0
00537ba8: str      r5, [sp, #4]
00537baa: str      r5, [sp]
00537bac: bl       #0x43db04
00537bb0: cbz      r0, #0x537bba
00537bb2: ldr      r1, [pc, #0x40] ; =00592a78 'EspElfsPlugIn::DestroyInstance: Failed to send camera power OFF notification to ESP driver'
00537bb4: ldr      r0, [pc, #0x38] ; =005f0e68 .rdata:005f0e68
00537bb6: bl       #0x426700
00537bba: ldr      r0, [r4, #8]
00537bbc: bl       #0x43dadc
00537bc0: ldr      r3, [r4, #8]
00537bc2: cbz      r3, #0x537bd6
00537bc4: mov      r0, r3
00537bc6: ldr      r3, [r3]
00537bc8: movs     r1, #0
00537bca: ldr      r3, [r3]
00537bcc: blx      r3
00537bce: ldr      r1, [r4, #8]
00537bd0: movs     r0, #0
00537bd2: bl       #0x426a8c
00537bd6: str      r5, [r4, #8]
00537bd8: ldr      r3, [r4]
00537bda: movs     r1, #0
00537bdc: mov      r0, r4
00537bde: ldr      r3, [r3, #0x54]
00537be0: blx      r3
00537be2: mov      r1, r4
00537be4: movs     r0, #0
00537be6: bl       #0x426a8c
00537bea: pop.w    {r2, r3, r4, r5, fp, pc}
00537bee: trap     
00537bf0: lsrs     r0, r5, #0x19
00537bf2: lsls     r7, r3, #1
00537bf4: cmp      r2, #0x78
00537bf6: lsls     r1, r3, #1
00537bf8: movs     r4, #0x14
00537bfa: movs     r2, r4
00537bfc: lsrs     r0, r7, #0x19
00537bfe: lsls     r7, r3, #1
00537c00: cmp      r3, #0x44
00537c02: lsls     r1, r3, #1
00537c04: push.w   {r4, fp, lr}
00537c08: add.w    fp, sp, #4
00537c0c: sub      sp, #0x14
00537c0e: mov      r4, r0
00537c10: movs     r0, #0
00537c12: movs     r1, #8
00537c14: bl       #0x426a24
00537c18: cbz      r0, #0x537c20
00537c1a: bl       #0x43d9b8
00537c1e: b        #0x537c22
00537c20: movs     r0, #0
00537c22: str      r0, [r4, #8]
00537c24: cbnz     r0, #0x537c32
00537c26: ldr      r1, [pc, #0x94] ; =00592ad8 'EspElfsPlugIn::Init(): Failed to create instance of ESP driver interface'
00537c28: ldr      r0, [pc, #0x8c] ; =005f0e08 .rdata:005f0e08
00537c2a: bl       #0x426700
00537c2e: movs     r4, #2
00537c30: b        #0x537c8c
00537c32: bl       #0x43da30
00537c36: cbz      r0, #0x537c3e
00537c38: ldr      r1, [pc, #0x78] ; =00592c04 'EspElfsPlugIn::Init(): Cannot open connection to ESP driver'
00537c3a: ldr      r0, [pc, #0x74] ; =005f0e48 .rdata:005f0e48
00537c3c: b        #0x537c42
00537c3e: ldr      r1, [pc, #0x6c] ; =00592c40 'EspElfsPlugIn::Init(): Connection to ESP driver opened'
00537c40: ldr      r0, [pc, #0x64] ; =005f0e38 .rdata:005f0e38
00537c42: bl       #0x426700
00537c46: ldr      r3, [r4, #8]
00537c48: ldr      r3, [r3, #4]
00537c4a: ldr      r3, [r3, #4]
00537c4c: cbz      r3, #0x537c8a
00537c4e: ldr      r1, [pc, #0x54] ; =00592b68 'EspElfsPlugIn::Init(): Sending poweron notification to ESP driver'
00537c50: ldr      r0, [pc, #0x4c] ; =005f0e28 .rdata:005f0e28
00537c52: bl       #0x426700
00537c56: ldr      r3, [r4, #4]
00537c58: add      r1, sp, #8
00537c5a: mov      r0, r3
00537c5c: ldr      r3, [r3]
00537c5e: ldr.w    r3, [r3, #0x7a4]
00537c62: blx      r3
00537c64: ldr      r3, [sp, #8]
00537c66: ldr      r1, [pc, #0x34] ; =00222434 
00537c68: add      r2, sp, #0xc
00537c6a: str      r3, [sp, #0xc]
00537c6c: movs     r3, #0
00537c6e: str      r3, [sp, #4]
00537c70: str      r3, [sp]
00537c72: ldr      r3, [r4, #8]
00537c74: ldr      r0, [r3, #4]
00537c76: movs     r3, #4
