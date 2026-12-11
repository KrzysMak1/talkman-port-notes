00451b78: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00451b7c: add.w    fp, sp, #0x1c
00451b80: sub      sp, #0x54
00451b82: ldr.w    r8, [sp, #0x78]
00451b86: str      r1, [sp, #0x40]
00451b88: ldr      r1, [r1, #4]
00451b8a: mov      r7, r0
00451b8c: movw     r0, #0xa010
00451b90: movt     r0, #0x57 ; =0057a010 '### aCDCCData.dataPtr 0x%08x ###'
00451b94: ldr.w    r6, [r8, #4]
00451b98: ldr      r5, [r3, #4]
00451b9a: ldr      r4, [r2, #4]
00451b9c: mov      sb, r3
00451b9e: mov      sl, r2
00451ba0: bl       #0x442b80
00451ba4: movw     r0, #0xa034
00451ba8: movt     r0, #0x57 ; =0057a034 '### aNVMData.dataPtr 0x%08x ###'
00451bac: mov      r1, r4
00451bae: bl       #0x442b80
00451bb2: movw     r0, #0xa054
00451bb6: movt     r0, #0x57 ; =0057a054 '### aDFCData.dataPtr 0x%08x ###'
00451bba: mov      r1, r5
00451bbc: bl       #0x442b80
00451bc0: movw     r0, #0xa074
00451bc4: movt     r0, #0x57 ; =0057a074 '### aFlashNVMData.dataPtr 0x%08x ###'
00451bc8: mov      r1, r6
00451bca: bl       #0x442b80
00451bce: ldr.w    r3, [r8, #8]
00451bd2: ldr      r5, [sp, #0x40]
00451bd4: movw     r4, #0x8a84
00451bd8: movt     r4, #0x5e ; =005e8a84 .rdata:005e8a84
00451bdc: str      r3, [sp, #0x50]
00451bde: movw     r3, #0x8b14
00451be2: movt     r3, #0x5e ; =005e8b14 .rdata:005e8b14
00451be6: str      r4, [sp, #0x48]
00451be8: ldr.w    r4, [r8, #4]
00451bec: str      r3, [sp, #0x38]
00451bee: ldr.w    r3, [sb, #4]
00451bf2: add      r1, sp, #0x28
00451bf4: str      r4, [sp, #0x4c]
00451bf6: str      r3, [sp, #0x3c]
00451bf8: movw     r3, #0x8b00
00451bfc: movt     r3, #0x5e ; =005e8b00 .rdata:005e8b00
00451c00: str      r3, [sp, #0x30]
00451c02: ldr      r3, [r2, #4]
00451c04: add      r2, sp, #0x30
00451c06: str      r3, [sp, #0x34]
00451c08: movw     r3, #0x8b28
00451c0c: movt     r3, #0x5e ; =005e8b28 .rdata:005e8b28
00451c10: str      r3, [sp, #0x28]
00451c12: ldr      r3, [r5, #4]
00451c14: str      r3, [sp, #0x2c]
00451c16: ldr      r3, [sp, #0x8c]
00451c18: str      r3, [sp, #0x14]
00451c1a: ldr      r3, [sp, #0x88]
00451c1c: str      r3, [sp, #0x10]
00451c1e: ldr      r3, [sp, #0x84]
00451c20: str      r3, [sp, #0xc]
00451c22: ldr      r3, [sp, #0x80]
00451c24: str      r3, [sp, #8]
00451c26: ldr      r3, [sp, #0x7c]
00451c28: str      r3, [sp, #4]
00451c2a: add      r3, sp, #0x48
00451c2c: str      r3, [sp]
00451c2e: add      r3, sp, #0x38
00451c30: bl       #0x45313c
00451c34: cbnz     r0, #0x451c3c
00451c36: ldr.w    r4, [pc, #0x4c4] ; =fffffefa 
00451c3a: b        #0x4520d8
00451c3c: ldr      r6, [sp, #0x94]
00451c3e: ldr      r3, [r6, #4]
00451c40: str.w    r3, [r7, #0x328]
00451c44: ldrb     r3, [r6, #8]
00451c46: strb.w   r3, [r7, #0x32c]
00451c4a: ldrb     r3, [r6, #9]
00451c4c: strb.w   r3, [r7, #0x32d]
00451c50: ldr      r3, [r6, #0xc]
00451c52: str.w    r3, [r7, #0x330]
00451c56: ldr      r3, [r6, #0x10]
00451c58: str.w    r3, [r7, #0x334]
00451c5c: ldr      r3, [r6, #0x14]
00451c5e: str.w    r3, [r7, #0x338]
00451c62: ldr      r3, [r6, #0x18]
00451c64: str.w    r3, [r7, #0x33c]
00451c68: ldr      r3, [r6, #0x1c]
00451c6a: str.w    r3, [r7, #0x340]
00451c6e: ldr      r3, [r6, #0x20]
00451c70: str.w    r3, [r7, #0x344]
00451c74: ldr      r3, [r6, #0x24]
00451c76: str.w    r3, [r7, #0x348]
00451c7a: ldr      r4, [r5, #4]
00451c7c: str      r4, [sp, #0x38]
00451c7e: cbnz     r4, #0x451c86
00451c80: mvn      r4, #0x104
00451c84: b        #0x4520d8
00451c86: ldr      r1, [r4, #8]
00451c88: movs     r3, #0
00451c8a: add      r2, sp, #0x20
00451c8c: mov      r0, r4
00451c8e: str      r3, [sp, #0x20]
00451c90: str      r3, [sp, #0x40]
00451c92: str      r3, [sp, #0x28]
00451c94: str      r3, [sp, #0x30]
00451c96: bl       #0x446b4c
00451c9a: ldr      r3, [sp, #0x20]
00451c9c: str      r0, [sp, #0x24]
00451c9e: cbnz     r3, #0x451cbe
00451ca0: add      r2, sp, #0x20
00451ca2: movs     r1, #6
00451ca4: mov      r0, r4
00451ca6: bl       #0x446b4c
00451caa: ldr      r3, [sp, #0x20]
00451cac: str      r0, [sp, #0x24]
00451cae: cbnz     r3, #0x451cbe
00451cb0: add      r2, sp, #0x20
00451cb2: movw     r1, #0xfe9b
00451cb6: mov      r0, r4
00451cb8: bl       #0x446b4c
00451cbc: str      r0, [sp, #0x24]
00451cbe: add      r2, sp, #0x28
00451cc0: movs     r1, #0x21
00451cc2: mov      r0, r4
00451cc4: bl       #0x446b4c
00451cc8: mov      r4, r0
00451cca: ldr      r0, [sp, #0x38]
00451ccc: add      r2, sp, #0x30
00451cce: movw     r1, #0xfe9d
00451cd2: bl       #0x446b4c
00451cd6: ldr      r2, [sp, #0x24]
00451cd8: orr.w    r3, r0, r4
00451cdc: orrs.w   r4, r3, r2
00451ce0: bne.w    #0x4520d8
00451ce4: ldr.w    r3, [r8, #4]
00451ce8: ldr.w    r2, [sl, #4]
00451cec: ldr      r1, [sp, #0x28]
00451cee: ldr      r0, [sp, #0x20]
00451cf0: str      r3, [sp]
00451cf2: ldr.w    r3, [sb, #4]
00451cf6: bl       #0x482848
00451cfa: ldr      r3, [sp, #0x30]
00451cfc: str      r0, [r7, #8]
00451cfe: cbz      r3, #0x451d06
00451d00: ldr      r3, [r3, #0xc]
00451d02: str.w    r3, [r7, #0x320]
00451d06: cmp      r0, #0
00451d08: beq.w    #0x4520d4
00451d0c: ldr      r0, [sp, #0x38]
00451d0e: add      r2, sp, #0x40
00451d10: movw     r1, #0xfe9b
00451d14: bl       #0x446b4c
00451d18: ldr      r0, [sp, #0x40]
00451d1a: cbz      r0, #0x451d38
00451d1c: ldr.w    r3, [r8, #4]
00451d20: ldr.w    r2, [sl, #4]
00451d24: ldr      r1, [sp, #0x28]
00451d26: str      r3, [sp]
00451d28: ldr.w    r3, [sb, #4]
00451d2c: bl       #0x482848
00451d30: str      r0, [r7, #0xc]
00451d32: cmp      r0, #0
00451d34: beq.w    #0x4520d4
00451d38: ldr      r3, [r7, #8]
00451d3a: movw     r0, #0xe398
00451d3e: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451d42: adds     r1, r3, #4
00451d44: bl       #0x442b80
00451d48: ldrb.w   r0, [r3, #0x1f8]
00451d4c: bl       #0x495e10
00451d50: str      r0, [r7, #4]
00451d52: cmp      r0, #0
00451d54: beq.w    #0x4520d4
00451d58: ldr      r1, [sp, #0x8c]
00451d5a: ldr      r0, [sp, #0x7c]
00451d5c: mov      r2, r6
00451d5e: bl       #0x48e878
00451d62: str      r0, [r7, #0x14]
00451d64: cmp      r0, #0
00451d66: beq.w    #0x4520d4
00451d6a: bl       #0x490ab4
00451d6e: str      r0, [r7, #0x10]
00451d70: cmp      r0, #0
00451d72: beq.w    #0x4520d4
00451d76: ldr      r3, [r7, #8]
00451d78: movw     r0, #0xe398
00451d7c: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451d80: adds     r1, r3, #4
00451d82: bl       #0x442b80
00451d86: ldrh.w   r2, [r3, #0x328]
00451d8a: cmp      r2, #0
00451d8c: ble      #0x451d94
00451d8e: ldr      r3, [r7, #0x10]
00451d90: str.w    r2, [r3, #0x2f0]
00451d94: ldr      r3, [r7, #8]
00451d96: movw     r0, #0xe398
00451d9a: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451d9e: adds     r1, r3, #4
00451da0: bl       #0x442b80
00451da4: ldr.w    r2, [r3, #0x4f4]
00451da8: ldr      r3, [r7, #8]
00451daa: movw     r0, #0xe398
00451dae: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451db2: str      r2, [sp, #0x40]
00451db4: adds     r1, r3, #4
00451db6: bl       #0x442b80
00451dba: ldr      r4, [sp, #0x84]
00451dbc: ldr      r0, [sp, #0x7c]
00451dbe: str      r1, [sp, #4]
00451dc0: ldr      r1, [sp, #0x80]
00451dc2: mov      r3, r2
00451dc4: mov      r2, r4
00451dc6: str      r6, [sp]
00451dc8: bl       #0x48be38
00451dcc: str      r0, [r7, #0x18]
00451dce: cmp      r0, #0
00451dd0: beq.w    #0x4520d4
00451dd4: ldr      r3, [r7, #8]
00451dd6: movw     r0, #0xe398
00451dda: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451dde: adds     r1, r3, #4
00451de0: bl       #0x442b80
00451de4: ldr      r1, [r4, #0x1c]
00451de6: adds     r0, r3, #4
00451de8: bl       #0x488524
00451dec: str      r0, [r7, #0x20]
00451dee: cmp      r0, #0
00451df0: beq.w    #0x4520d4
00451df4: ldr      r4, [r7, #8]
00451df6: movw     r0, #0xe398
00451dfa: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451dfe: adds     r1, r4, #4
00451e00: bl       #0x442b80
00451e04: ldr      r3, [sp, #0x8c]
00451e06: add.w    r2, r4, #0x30c
00451e0a: add.w    r1, r4, #0x2f4
00451e0e: str      r3, [sp, #4]
00451e10: add.w    r3, r4, #0x500
00451e14: str      r3, [sp]
00451e16: add.w    r3, r4, #0x4f8
00451e1a: add.w    r0, r4, #0x9c
00451e1e: bl       #0x497048
00451e22: str      r0, [r7, #0x24]
00451e24: cmp      r0, #0
00451e26: beq.w    #0x4520d4
00451e2a: ldr      r4, [r7, #8]
00451e2c: movw     r0, #0xe398
00451e30: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451e34: adds     r1, r4, #4
00451e36: bl       #0x442b80
00451e3a: movw     r3, #0x2030
00451e3e: movt     r3, #0x5a ; =005a2030 .rdata:005a2030
00451e42: ldr      r2, [pc, #0x2b4] ; =7370694e 
00451e44: movs     r1, #0xdc
00451e46: ldr      r3, [r3]
00451e48: mov.w    r0, #0x200
00451e4c: blx      r3
00451e4e: cbz      r0, #0x451e7e
00451e50: ldr      r2, [sp, #0x88]
00451e52: add.w    r1, r4, #0x1f8
00451e56: bl       #0x48b200
00451e5a: mov      r4, r0
00451e5c: cbz      r4, #0x451e80
00451e5e: bl       #0x48b310
00451e62: cbz      r0, #0x451e80
00451e64: ldr      r3, [r4]
00451e66: movs     r1, #0
00451e68: mov      r0, r4
00451e6a: ldr      r3, [r3]
00451e6c: blx      r3
00451e6e: movw     r3, #0x2148
00451e72: movt     r3, #0x5a ; =005a2148 .rdata:005a2148
00451e76: ldr      r1, [pc, #0x280] ; =7370694e 
00451e78: mov      r0, r4
00451e7a: ldr      r3, [r3]
00451e7c: blx      r3
00451e7e: movs     r4, #0
00451e80: str      r4, [r7, #0x28]
00451e82: cmp      r4, #0
00451e84: beq.w    #0x4520d4
00451e88: ldr      r3, [r7, #8]
00451e8a: movw     r0, #0xe398
00451e8e: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451e92: adds     r1, r3, #4
00451e94: bl       #0x442b80
00451e98: add.w    r0, r3, #0x500
00451e9c: bl       #0x48bab8
00451ea0: str      r0, [r7, #0x2c]
00451ea2: cmp      r0, #0
00451ea4: beq.w    #0x4520d4
00451ea8: ldr      r4, [r7, #8]
00451eaa: ldr      r3, [r7, #0x24]
00451eac: movw     r0, #0xe398
00451eb0: movt     r0, #0x57 ; =0057e398 '### <<< Exit CTuning::GetTuningData(), return 0x%08x ###'
00451eb4: adds     r1, r4, #4
00451eb6: ldrsh.w  r3, [r3, #0x35c]
00451eba: bl       #0x442b80
00451ebe: ldr      r2, [sp, #0x40]
00451ec0: mov      r1, r3
00451ec2: adds     r0, r4, #4
00451ec4: bl       #0x48f844
00451ec8: str      r0, [r7, #0x30]
00451eca: cmp      r0, #0
00451ecc: beq.w    #0x4520d4
00451ed0: ldr      r3, [r7, #8]
00451ed2: movw     r0, #0xe398
