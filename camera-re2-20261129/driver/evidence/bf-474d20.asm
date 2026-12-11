00474d20: bne      #0x474d34
00474d22: ldr      r4, [r6, #4]
00474d24: cmp      r4, #1
00474d26: bne      #0x474d34
00474d28: bics     r3, r2
00474d2a: str      r3, [r5, #4]
00474d2c: movs     r0, #0
00474d2e: add      sp, #0x1c
00474d30: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00474d34: ldr.w    sb, [r6, #0x58]
00474d38: cmp.w    sb, #0
00474d3c: beq      #0x474d2c
00474d3e: ldr      r2, [pc, #0x14c] ; =10500018 
00474d40: ldr      r1, [pc, #0x144] ; =10400009 
00474d42: movs     r3, #0x24
00474d44: mov      r0, r5
00474d46: bl       #0x46bcb4
00474d4a: mov      sl, r0
00474d4c: cbnz     r0, #0x474d58
00474d4e: mvn      r0, #0x106
00474d52: add      sp, #0x1c
00474d54: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00474d58: ldr      r2, [pc, #0x128] ; =1050001a 
00474d5a: ldr      r1, [pc, #0x124] ; =1040000b 
00474d5c: movs     r3, #0x24
00474d5e: mov      r0, r5
00474d60: bl       #0x46bcb4
00474d64: str      r0, [sp, #8]
00474d66: cmp      r0, #0
00474d68: beq      #0x474d4e
00474d6a: ldr      r1, [pc, #0x110] ; =1040000a 
00474d6c: ldr      r2, [pc, #0x108] ; =10500003 
00474d6e: movs     r3, #0x16
00474d70: mov      r0, r5
00474d72: bl       #0x46bcb4
00474d76: mov      r4, r0
00474d78: cmp      r4, #0
00474d7a: beq      #0x474d4e
00474d7c: ldr      r1, [pc, #0xf4] ; =1040000c 
00474d7e: movs     r3, #0x16
00474d80: mov      r0, r5
00474d82: bl       #0x46bcb4
00474d86: str      r0, [sp, #0xc]
00474d88: cmp      r0, #0
00474d8a: beq      #0x474d4e
00474d8c: ldr      r3, [r6, #0x3c]
00474d8e: ldrh.w   r2, [r6, #0x5c]
00474d92: addw     r1, sb, #0xb58
00474d96: str      r3, [sp, #0x10]
00474d98: ldr      r3, [r6, #0x40]
00474d9a: mov      r0, sl
00474d9c: str      r3, [sp, #0x14]
00474d9e: ldrh.w   r3, [r6, #0x44]
00474da2: strh.w   r3, [sp, #0x18]
00474da6: ldrh.w   r3, [sp, #0x14]
00474daa: str      r3, [sp, #4]
00474dac: ldrh.w   r3, [sp, #0x12]
00474db0: str      r3, [sp]
00474db2: ldrh.w   r3, [r6, #0x5e]
00474db6: bl       #0x474b1c
00474dba: ldr.w    r3, [sl]
00474dbe: ldr      r2, [sp, #8]
00474dc0: vldr     s0, [pc, #0xac]
00474dc4: str      r3, [r2]
00474dc6: ldr.w    r3, [sl, #4]
00474dca: str      r3, [r2, #4]
00474dcc: ldr.w    r3, [sl, #8]
00474dd0: str      r3, [r2, #8]
00474dd2: ldr.w    r3, [sl, #0xc]
00474dd6: str      r3, [r2, #0xc]
00474dd8: ldr.w    r3, [sl, #0x10]
00474ddc: str      r3, [r2, #0x10]
00474dde: ldr.w    r3, [sl, #0x14]
00474de2: str      r3, [r2, #0x14]
00474de4: ldr.w    r3, [sl, #0x18]
00474de8: str      r3, [r2, #0x18]
00474dea: ldr.w    r3, [sl, #0x1c]
00474dee: vstr     s0, [r2, #0x20]
00474df2: str      r3, [r2, #0x1c]
00474df4: movs     r3, #1
00474df6: strb     r3, [r4, #3]
00474df8: movs     r3, #2
00474dfa: strb     r3, [r4, #4]
00474dfc: movs     r3, #3
00474dfe: strb     r3, [r4, #5]
00474e00: movs     r3, #5
00474e02: strb     r3, [r4, #6]
00474e04: movs     r3, #8
00474e06: strb     r3, [r4, #7]
00474e08: mvn      r3, #7
00474e0c: strb     r3, [r4, #0xe]
00474e0e: mvn      r3, #4
00474e12: strb     r3, [r4, #0xf]
00474e14: mvn      r3, #2
00474e18: strb     r3, [r4, #0x10]
00474e1a: mvn      r3, #1
00474e1e: movs     r2, #0
00474e20: strb     r3, [r4, #0x11]
00474e22: mvns     r3, r2
00474e24: strb     r3, [r4, #0x12]
00474e26: strb     r2, [r4]
00474e28: strb     r2, [r4, #1]
00474e2a: strb     r2, [r4, #2]
00474e2c: ldr      r3, [r4]
00474e2e: strb     r2, [r4, #8]
00474e30: strb     r2, [r4, #9]
00474e32: strb     r2, [r4, #0xa]
00474e34: strb     r2, [r4, #0xb]
00474e36: strb     r2, [r4, #0xc]
00474e38: strb     r2, [r4, #0xd]
00474e3a: strb     r2, [r4, #0x13]
00474e3c: strb     r2, [r4, #0x14]
00474e3e: strb     r2, [r4, #0x15]
00474e40: ldr      r2, [sp, #0xc]
00474e42: cmp      r0, #0
00474e44: str      r3, [r2]
00474e46: ldr      r3, [r4, #4]
00474e48: str      r3, [r2, #4]
00474e4a: ldr      r3, [r4, #8]
00474e4c: str      r3, [r2, #8]
00474e4e: ldr      r3, [r4, #0xc]
00474e50: str      r3, [r2, #0xc]
00474e52: ldr      r3, [r4, #0x10]
00474e54: str      r3, [r2, #0x10]
00474e56: ldrh     r3, [r4, #0x14]
00474e58: strh     r3, [r2, #0x14]
00474e5a: bge      #0x474e68
00474e5c: ldr      r3, [r7]
00474e5e: mov      r2, r8
00474e60: mov      r1, r5
00474e62: ldr      r3, [r3, #0x10]
00474e64: mov      r0, r7
00474e66: blx      r3
00474e68: movs     r0, #0
00474e6a: add      sp, #0x1c
00474e6c: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00474e70: movs     r0, r0
00474e72: subs     r7, #0x80
00474e74: movs     r4, r1
00474e76: asrs     r0, r0, #1
00474e78: movs     r3, r0
00474e7a: asrs     r0, r2, #1
00474e7c: movs     r2, r1
00474e7e: asrs     r0, r0, #1
00474e80: movs     r3, r1
00474e82: asrs     r0, r0, #1
00474e84: movs     r2, r3
00474e86: asrs     r0, r2, #1
00474e88: movs     r1, r1
00474e8a: asrs     r0, r0, #1
00474e8c: movs     r0, r3
00474e8e: asrs     r0, r2, #1
00474e90: push.w   {fp, lr}
00474e94: mov      fp, sp
00474e96: movs     r3, #0
00474e98: strd     r3, r3, [r1]
00474e9c: ldr      r3, [pc, #0x2c] ; =10400029 
00474e9e: str      r3, [r1, #8]
