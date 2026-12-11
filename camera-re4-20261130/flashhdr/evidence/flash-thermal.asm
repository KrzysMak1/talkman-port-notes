00406c48: movs     r0, #0
00406c4a: strb     r3, [r6]
00406c4c: strb.w   r3, [sp]
00406c50: bl       #0x406c9c
00406c54: ldrd     r5, r7, [r6, #8]
00406c58: movs     r4, #1
00406c5a: ldr      r1, [pc, #0x18] ; =00433b10 'Current flash heatload : %d'
00406c5c: ldr      r0, [pc, #0x10] ; =00437e40 .rdata:00437e40
00406c5e: mov      r3, r7
00406c60: mov      r2, r5
00406c62: bl       #0x403930
00406c66: mov      r0, r4
00406c68: add      sp, #0x14
00406c6a: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00406c6e: trap     
00406c70: ldrb     r0, [r0, #0x19]
00406c72: lsls     r3, r0, #1
00406c74: subs     r3, #0x10
00406c76: lsls     r3, r0, #1
00406c78: ldrb     r0, [r2, #0x1d]
00406c7a: lsls     r3, r0, #1
00406c7c: subs     r2, #0xdc
00406c7e: lsls     r3, r0, #1
00406c80: movs     r4, #0
00406c82: lsls     r4, r6, #3
00406c84: ldrb     r0, [r6, #0x1b]
00406c86: lsls     r3, r0, #1
00406c88: subs     r2, #0xac
00406c8a: lsls     r3, r0, #1
00406c8c: asrs     r0, r0, #8
00406c8e: lsls     r2, r7, #1
00406c90: ldrb     r0, [r6, #0x14]
00406c92: lsls     r3, r0, #1
00406c94: subs     r2, #0x74
00406c96: lsls     r3, r0, #1
00406c98: bx       ip
00406c9a: lsls     r4, r0, #1
00406c9c: push.w   {r3, r4, fp, lr}
00406ca0: add.w    fp, sp, #8
00406ca4: mov      r4, r2
00406ca6: cbnz     r4, #0x406cb2
00406ca8: ldr.w    r1, [pc, #0x408] ; =00433b2c 'Camflashdrv: camflashdrv_storage: data is NULL'
00406cac: ldr.w    r0, [pc, #0x400] ; =00437f80 .rdata:00437f80
00406cb0: b        #0x407098
00406cb2: subs     r2, r1, #1
00406cb4: cmp      r2, #0x2a
00406cb6: bhi.w    #0x407094
00406cba: tbh      [pc, r2, lsl #1]
00406cbe: lsls     r1, r4, #1
00406cc0: lsls     r0, r5, #1
00406cc2: lsls     r6, r5, #1
00406cc4: lsls     r4, r6, #1
00406cc6: lsls     r2, r7, #1
00406cc8: lsls     r0, r0, #2
00406cca: lsls     r6, r0, #2
00406ccc: lsls     r2, r2, #2
00406cce: lsls     r6, r3, #2
00406cd0: lsls     r2, r5, #2
00406cd2: lsls     r6, r6, #2
00406cd4: lsls     r2, r0, #3
00406cd6: lsls     r6, r1, #3
00406cd8: lsls     r2, r3, #3
00406cda: lsls     r6, r4, #3
00406cdc: lsls     r2, r6, #3
00406cde: lsls     r6, r7, #3
00406ce0: lsls     r2, r1, #4
00406ce2: lsls     r6, r2, #4
00406ce4: lsls     r2, r4, #4
00406ce6: lsls     r6, r5, #4
00406ce8: lsls     r2, r7, #4
00406cea: lsls     r6, r0, #5
00406cec: lsls     r2, r2, #5
00406cee: lsls     r6, r3, #5
00406cf0: lsls     r2, r5, #5
00406cf2: lsls     r7, r6, #5
00406cf4: lsls     r4, r0, #6
00406cf6: lsls     r1, r2, #6
00406cf8: lsls     r6, r3, #6
00406cfa: lsls     r1, r5, #6
00406cfc: lsls     r5, r6, #6
00406cfe: lsls     r1, r0, #7
00406d00: lsls     r7, r0, #7
00406d02: lsls     r5, r1, #7
00406d04: lsls     r3, r2, #7
00406d06: lsls     r1, r3, #7
00406d08: lsls     r7, r3, #7
00406d0a: lsls     r5, r4, #7
00406d0c: movs     r3, r5
00406d0e: movs     r7, r6
00406d10: lsls     r0, r0, #1
00406d12: lsls     r7, r1, #1
00406d14: cmp      r0, #1
00406d16: bne      #0x406d1e
00406d18: ldr      r3, [pc, #0x390] ; =00444761 .data:00444761
00406d1a: ldrb     r3, [r3]
00406d1c: b        #0x406d8a
00406d1e: cmp      r0, #0
00406d20: bne.w    #0x40709c
00406d24: ldr      r2, [pc, #0x384] ; =00444761 .data:00444761
00406d26: ldrb     r3, [r4]
00406d28: strb     r3, [r2]
00406d2a: b        #0x40709c
00406d2c: cmp      r0, #2
00406d2e: bne.w    #0x40709c
00406d32: ldr      r0, [pc, #0x374] ; =00444a38 .data:00444a38
00406d34: movs     r2, #0x2a
00406d36: movs     r1, #0
00406d38: bl       #0x401f44
00406d3c: b        #0x40709c
00406d3e: cmp      r0, #2
00406d40: bne.w    #0x40709c
00406d44: ldr      r3, [pc, #0x360] ; =00444a38 .data:00444a38
00406d46: movs     r2, #0
00406d48: strb     r2, [r3, #0x1b]
00406d4a: strb     r2, [r3, #0x1c]
00406d4c: strb     r2, [r3, #0x1d]
00406d4e: strb     r2, [r3, #0x1e]
00406d50: strb     r2, [r3, #0x1f]
00406d52: strb.w   r2, [r3, #0x20]
00406d56: strb.w   r2, [r3, #0x21]
00406d5a: b        #0x40709c
00406d5c: cmp      r0, #0
00406d5e: bne.w    #0x40709c
00406d62: ldr      r3, [pc, #0x344] ; =00444a38 .data:00444a38
00406d64: movs     r2, #5
00406d66: strh     r2, [r3]
00406d68: movs     r2, #1
00406d6a: strb     r2, [r3, #2]
00406d6c: movs     r2, #5
00406d6e: strb     r2, [r3, #3]
00406d70: movs     r2, #4
00406d72: strb     r2, [r3, #4]
00406d74: movs     r2, #0x30
00406d76: strb     r2, [r3, #5]
00406d78: movs     r2, #0
00406d7a: strb     r2, [r3, #6]
00406d7c: strb     r2, [r3, #7]
00406d7e: b        #0x40709c
00406d80: cmp      r0, #1
00406d82: bne.w    #0x40709c
00406d86: ldr      r3, [pc, #0x320] ; =00444a38 .data:00444a38
00406d88: ldrb     r3, [r3, #2]
00406d8a: strb     r3, [r4]
00406d8c: b        #0x40709c
00406d8e: cmp      r0, #1
00406d90: bne.w    #0x40709c
00406d94: ldr      r3, [pc, #0x310] ; =00444a38 .data:00444a38
00406d96: ldrb     r3, [r3, #3]
00406d98: b        #0x406d8a
00406d9a: cmp      r0, #1
00406d9c: bne.w    #0x40709c
00406da0: ldr      r3, [pc, #0x304] ; =00444a38 .data:00444a38
00406da2: ldrb     r3, [r3, #4]
00406da4: b        #0x406d8a
00406da6: cmp      r0, #1
00406da8: bne.w    #0x40709c
00406dac: ldr      r3, [pc, #0x2f8] ; =00444a38 .data:00444a38
00406dae: ldrb     r3, [r3, #5]
00406db0: b        #0x406d8a
00406db2: cmp      r0, #1
00406db4: bne.w    #0x40709c
00406db8: ldr      r3, [pc, #0x2ec] ; =00444a38 .data:00444a38
00406dba: ldrb     r3, [r3, #6]
00406dbc: b        #0x406d8a
00406dbe: cmp      r0, #1
00406dc0: bne.w    #0x40709c
00406dc4: ldr      r3, [pc, #0x2e0] ; =00444a38 .data:00444a38
00406dc6: ldrb     r3, [r3, #7]
00406dc8: b        #0x406d8a
00406dca: cmp      r0, #1
00406dcc: bne      #0x406dd4
00406dce: ldr      r3, [pc, #0x2d8] ; =00444a38 .data:00444a38
00406dd0: ldrb     r3, [r3, #8]
00406dd2: b        #0x406d8a
00406dd4: cmp      r0, #0
00406dd6: bne.w    #0x40709c
00406dda: ldr      r2, [pc, #0x2cc] ; =00444a38 .data:00444a38
00406ddc: ldrb     r3, [r4]
00406dde: strb     r3, [r2, #8]
00406de0: b        #0x40709c
00406de2: cmp      r0, #1
00406de4: bne      #0x406dec
00406de6: ldr      r3, [pc, #0x2c0] ; =00444a38 .data:00444a38
00406de8: ldrb     r3, [r3, #9]
00406dea: b        #0x406d8a
00406dec: cmp      r0, #0
00406dee: bne.w    #0x40709c
00406df2: ldr      r2, [pc, #0x2b4] ; =00444a38 .data:00444a38
00406df4: ldrb     r3, [r4]
00406df6: strb     r3, [r2, #9]
