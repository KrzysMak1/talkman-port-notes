00448a8c: push.w       {r4, r5, r6, r7, r8, fp, lr}
00448a90: add.w        fp, sp, #0x14
00448a94: sub          sp, #0x14
00448a96: mov          r7, r0
00448a98: ldr          r3, [r7, #0x1c]
00448a9a: cmp          r3, #0
00448a9c: beq.w        #0x448df8
00448aa0: ldr          r3, [r7, #0x14]
00448aa2: cmp          r3, #0
00448aa4: beq.w        #0x448df8
00448aa8: ldr.w        r3, [r0, #0x348]
00448aac: movw         r1, #0x8078
00448ab0: movt         r1, #0x57
00448ab4: add          r2, sp, #0x10
00448ab6: mov          r0, r3
00448ab8: ldr          r3, [r3]
00448aba: ldr          r3, [r3, #0x14]
00448abc: blx          r3
00448abe: cmp          r0, #0
00448ac0: bne.w        #0x448df2
00448ac4: ldr          r3, [r7, #0x1c]
00448ac6: ldr          r6, [sp, #0x10]
00448ac8: movw         r1, #0x91d0
00448acc: movt         r1, #0x57
00448ad0: ldr.w        r2, [r3, #0x170]
00448ad4: ldr          r3, [r6]
00448ad6: mov          r0, r6
00448ad8: ldr          r3, [r3, #0xc]
00448ada: blx          r3
00448adc: ldr          r3, [r7, #0x1c]
00448ade: movw         r1, #0x91e0
00448ae2: movt         r1, #0x57
00448ae6: mov          r0, r6
00448ae8: ldrb.w       r2, [r3, #0x174]
00448aec: ldr          r3, [r6]
00448aee: ldr          r3, [r3, #0x14]
00448af0: blx          r3
00448af2: ldr          r3, [r7, #0x14]
00448af4: ldr          r3, [r3, #4]
00448af6: ldr          r3, [r3, #0x10]
00448af8: mov          r0, r3
00448afa: ldr          r3, [r3]
00448afc: ldr          r3, [r3, #0x14]
00448afe: blx          r3
00448b00: ldr          r3, [r6]
00448b02: mov          r5, r0
00448b04: ldr          r2, [r5]
00448b06: ldr          r3, [r3, #0x1c]
00448b08: movw         r1, #0x91f4
00448b0c: movt         r1, #0x57
00448b10: mov          r0, r6
00448b12: blx          r3
00448b14: ldr          r3, [r6]
00448b16: ldrb         r2, [r5, #4]
00448b18: movw         r1, #0x9210
00448b1c: movt         r1, #0x57
00448b20: ldr          r3, [r3, #0x14]
00448b22: mov          r0, r6
00448b24: blx          r3
00448b26: ldr          r4, [r6]
00448b28: ldrb         r3, [r5, #4]
00448b2a: ldr          r2, [r5, #8]
00448b2c: ldr          r4, [r4, #0x50]
00448b2e: movw         r1, #0x9224
00448b32: movt         r1, #0x57
00448b36: mov.w        r8, #0
00448b3a: mov          r0, r6
00448b3c: str.w        r8, [sp, #0xc]
00448b40: str.w        r8, [sp, #8]
00448b44: str.w        r8, [sp, #4]
00448b48: str.w        r8, [sp]
00448b4c: blx          r4
00448b4e: ldr          r4, [r6]
00448b50: ldrb         r3, [r5, #4]
00448b52: ldr          r2, [r5, #0xc]
00448b54: ldr          r4, [r4, #0x54]
00448b56: movw         r1, #0x9230
00448b5a: movt         r1, #0x57
00448b5e: mov          r0, r6
00448b60: str.w        r8, [sp, #0xc]
00448b64: str.w        r8, [sp, #8]
00448b68: str.w        r8, [sp, #4]
00448b6c: str.w        r8, [sp]
00448b70: blx          r4
00448b72: ldr          r4, [r6]
00448b74: ldrb         r3, [r5, #4]
00448b76: ldr          r2, [r5, #0x10]
00448b78: ldr          r4, [r4, #0x50]
00448b7a: movw         r1, #0x923c
00448b7e: movt         r1, #0x57
00448b82: mov          r0, r6
00448b84: str.w        r8, [sp, #0xc]
00448b88: str.w        r8, [sp, #8]
00448b8c: str.w        r8, [sp, #4]
00448b90: str.w        r8, [sp]
00448b94: blx          r4
00448b96: ldr          r4, [r6]
00448b98: ldrb         r3, [r5, #4]
00448b9a: ldr          r2, [r5, #0x14]
00448b9c: ldr          r4, [r4, #0x54]
00448b9e: movw         r1, #0x9248
00448ba2: movt         r1, #0x57
00448ba6: mov          r0, r6
00448ba8: str.w        r8, [sp, #0xc]
00448bac: str.w        r8, [sp, #8]
00448bb0: str.w        r8, [sp, #4]
00448bb4: str.w        r8, [sp]
00448bb8: blx          r4
00448bba: str.w        r8, [sp, #0xc]
00448bbe: ldr          r4, [r6]
00448bc0: ldrb         r3, [r5, #4]
00448bc2: ldr          r2, [r5, #0x18]
00448bc4: ldr          r4, [r4, #0x50]
00448bc6: movw         r1, #0x9254
00448bca: movt         r1, #0x57
00448bce: mov          r0, r6
00448bd0: str.w        r8, [sp, #8]
00448bd4: str.w        r8, [sp, #4]
00448bd8: str.w        r8, [sp]
00448bdc: blx          r4
00448bde: ldr          r4, [r6]
00448be0: ldrb         r3, [r5, #4]
00448be2: ldr          r2, [r5, #0x1c]
00448be4: ldr          r4, [r4, #0x54]
00448be6: movw         r1, #0x9260
00448bea: movt         r1, #0x57
00448bee: mov          r0, r6
00448bf0: str.w        r8, [sp, #0xc]
00448bf4: str.w        r8, [sp, #8]
00448bf8: str.w        r8, [sp, #4]
00448bfc: str.w        r8, [sp]
00448c00: blx          r4
00448c02: ldr          r4, [r6]
00448c04: ldrb         r3, [r5, #4]
00448c06: ldr          r2, [r5, #0x20]
00448c08: ldr          r4, [r4, #0x50]
00448c0a: movw         r1, #0x926c
00448c0e: movt         r1, #0x57
00448c12: mov          r0, r6
00448c14: str.w        r8, [sp, #0xc]
00448c18: str.w        r8, [sp, #8]
00448c1c: str.w        r8, [sp, #4]
00448c20: str.w        r8, [sp]
00448c24: blx          r4
00448c26: ldr          r4, [r6]
00448c28: ldrb         r3, [r5, #4]
00448c2a: ldr          r2, [r5, #0x24]
00448c2c: ldr          r4, [r4, #0x54]
00448c2e: movw         r1, #0x9278
00448c32: movt         r1, #0x57
00448c36: mov          r0, r6
00448c38: str.w        r8, [sp, #0xc]
00448c3c: str.w        r8, [sp, #8]
00448c40: str.w        r8, [sp, #4]
00448c44: str.w        r8, [sp]
00448c48: blx          r4
00448c4a: ldr          r4, [r6]
00448c4c: ldrb         r3, [r5, #4]
00448c4e: ldr          r2, [r5, #0x28]
00448c50: ldr          r4, [r4, #0x50]
00448c52: movw         r1, #0x9284
00448c56: movt         r1, #0x57
00448c5a: mov          r0, r6
00448c5c: str.w        r8, [sp, #0xc]
00448c60: str.w        r8, [sp, #8]
00448c64: str.w        r8, [sp, #4]
00448c68: str.w        r8, [sp]
00448c6c: blx          r4
00448c6e: ldr          r4, [r6]
00448c70: ldrb         r3, [r5, #4]
00448c72: ldr          r2, [r5, #0x2c]
00448c74: ldr          r4, [r4, #0x54]
00448c76: movw         r1, #0x9290
00448c7a: movt         r1, #0x57
00448c7e: mov          r0, r6
00448c80: str.w        r8, [sp, #0xc]
00448c84: str.w        r8, [sp, #8]
00448c88: str.w        r8, [sp, #4]
00448c8c: str.w        r8, [sp]
00448c90: blx          r4
00448c92: ldr          r2, [r7, #0xc]
00448c94: movw         r3, #0x18fc
00448c98: movw         r1, #0x929c
00448c9c: movt         r1, #0x57
00448ca0: ldr          r2, [r2, r3]
00448ca2: ldr          r3, [r6]
00448ca4: mov          r0, r6
00448ca6: ldr          r3, [r3, #0x1c]
00448ca8: blx          r3
00448caa: ldr          r3, [r7, #0xc]
00448cac: movw         r1, #0x92a8
00448cb0: movt         r1, #0x57
00448cb4: mov          r0, r6
00448cb6: add.w        r3, r3, #0x1900
00448cba: ldr          r2, [r3]
00448cbc: ldr          r3, [r6]
00448cbe: ldr          r3, [r3, #0x1c]
00448cc0: blx          r3
00448cc2: ldr          r2, [r7, #0xc]
00448cc4: movw         r3, #0x1904
00448cc8: movw         r1, #0x92b4
00448ccc: movt         r1, #0x57
00448cd0: ldr          r2, [r2, r3]
00448cd2: ldr          r3, [r6]
00448cd4: mov          r0, r6
00448cd6: ldr          r3, [r3, #0xc]
00448cd8: blx          r3
00448cda: ldr          r2, [r7, #0xc]
00448cdc: movw         r3, #0x190d
00448ce0: movw         r1, #0x92c0
00448ce4: movt         r1, #0x57
00448ce8: ldrb         r2, [r2, r3]
00448cea: ldr          r3, [r6]
00448cec: mov          r0, r6
00448cee: ldr          r3, [r3]
00448cf0: blx          r3
00448cf2: ldr          r2, [r7, #0xc]
00448cf4: movw         r3, #0x190e
00448cf8: movw         r1, #0x92d4
00448cfc: movt         r1, #0x57
00448d00: ldrb         r2, [r2, r3]
00448d02: ldr          r3, [r6]
00448d04: mov          r0, r6
00448d06: ldr          r3, [r3]
00448d08: blx          r3
00448d0a: ldr          r2, [r7, #0xc]
00448d0c: movw         r3, #0x1914
00448d10: movw         r1, #0x92e4
00448d14: movt         r1, #0x57
00448d18: add          r3, r2
00448d1a: mov          r0, r6
00448d1c: vldr         s0, [r3]
00448d20: ldr          r3, [r6]
00448d22: ldr          r3, [r3, #0x24]
00448d24: blx          r3
00448d26: ldr          r2, [r7, #0xc]
00448d28: movw         r3, #0x1918
00448d2c: movw         r1, #0x92fc
00448d30: movt         r1, #0x57
00448d34: add          r3, r2
00448d36: mov          r0, r6
00448d38: vldr         s0, [r3]
00448d3c: ldr          r3, [r6]
00448d3e: ldr          r3, [r3, #0x24]
00448d40: blx          r3
00448d42: ldr          r2, [r7, #0xc]
00448d44: movw         r3, #0x191c
00448d48: movw         r1, #0x9314
00448d4c: movt         r1, #0x57
00448d50: add          r3, r2
00448d52: mov          r0, r6
00448d54: vldr         s0, [r3]
00448d58: ldr          r3, [r6]
00448d5a: ldr          r3, [r3, #0x24]
00448d5c: blx          r3
00448d5e: ldr          r3, [r7, #0xc]
00448d60: movw         r1, #0x9330
00448d64: movt         r1, #0x57
00448d68: mov          r0, r6
00448d6a: add.w        r3, r3, #0x1920
00448d6e: vldr         s0, [r3]
00448d72: ldr          r3, [r6]
00448d74: ldr          r3, [r3, #0x24]
00448d76: blx          r3
00448d78: ldr          r2, [r7, #0xc]
00448d7a: movw         r3, #0x1924
00448d7e: movw         r1, #0x934c
00448d82: movt         r1, #0x57
00448d86: ldr          r2, [r2, r3]
00448d88: ldr          r3, [r6]
00448d8a: mov          r0, r6
00448d8c: ldr          r3, [r3, #0x1c]
00448d8e: blx          r3
00448d90: ldr          r2, [r7, #0xc]
00448d92: movw         r3, #0x1928
00448d96: movw         r1, #0x936c
00448d9a: movt         r1, #0x57
00448d9e: ldr          r2, [r2, r3]
00448da0: ldr          r3, [r6]
00448da2: mov          r0, r6
00448da4: ldr          r3, [r3, #0x1c]
00448da6: blx          r3
00448da8: ldr          r2, [r7, #0xc]
00448daa: movw         r3, #0x192c
00448dae: movw         r1, #0x938c
00448db2: movt         r1, #0x57
00448db6: ldr          r2, [r2, r3]
00448db8: ldr          r3, [r6]
00448dba: mov          r0, r6
00448dbc: ldr          r3, [r3, #0x1c]
00448dbe: blx          r3
00448dc0: ldr          r2, [r7, #0xc]
00448dc2: movw         r3, #0x1950
00448dc6: movw         r1, #0x93a8
00448dca: movt         r1, #0x57
00448dce: ldr          r2, [r2, r3]
00448dd0: ldr          r3, [r6]
00448dd2: mov          r0, r6
00448dd4: ldr          r3, [r3, #0xc]
00448dd6: blx          r3
00448dd8: ldr          r2, [r7, #0xc]
00448dda: movw         r3, #0x1954
00448dde: movw         r1, #0x93bc
00448de2: movt         r1, #0x57
00448de6: ldr          r2, [r2, r3]
00448de8: ldr          r3, [r6]
00448dea: mov          r0, r6
00448dec: ldr          r3, [r3, #0xc]
00448dee: blx          r3
00448df0: movs         r0, #0
00448df2: add          sp, #0x14
00448df4: pop.w        {r4, r5, r6, r7, r8, fp, pc}
00448df8: ldr          r0, [pc, #4] ; literal 0xfffffefe
00448dfa: add          sp, #0x14
00448dfc: pop.w        {r4, r5, r6, r7, r8, fp, pc}
