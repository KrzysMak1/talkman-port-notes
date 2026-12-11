00449cdc: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00449ce0: add.w        fp, sp, #0x1c
00449ce4: sub          sp, #0x54
00449ce6: ldr.w        lr, [r0, #4]
00449cea: strd         r0, r3, [sp, #0x18]
00449cee: strd         r2, r1, [sp, #0x20]
00449cf2: ldrb.w       r4, [lr, #0x4e4]
00449cf6: ldr.w        sl, [sp, #0x78]
00449cfa: ldr          r3, [sp, #0x7c]
00449cfc: movs         r1, #0
00449cfe: movs         r7, #0
00449d00: movs         r6, #0
00449d02: cmp          r4, #1
00449d04: mov          r8, r2
00449d06: strd         r1, r1, [sl]
00449d0a: strd         r1, r1, [r3]
00449d0e: bls          #0x449d44
00449d10: ldr.w        r5, [lr, #0x4e8]
00449d14: cmp          r4, #0
00449d16: beq.w        #0x449ea4
00449d1a: cmp          r5, #0
00449d1c: beq.w        #0x449ea4
00449d20: cmp          r4, #0
00449d22: beq.w        #0x449e9e
00449d26: sxtb         r2, r2
00449d28: ldrsb        r3, [r6, r5]
00449d2a: cmp          r2, r3
00449d2c: ble          #0x449d34
00449d2e: adds         r6, r6, #1
00449d30: cmp          r6, r4
00449d32: blo          #0x449d28
00449d34: cmp          r6, #0
00449d36: beq.w        #0x449e9e
00449d3a: cmp          r6, r4
00449d3c: bne.w        #0x449e9a
00449d40: subs         r6, r4, #1
00449d42: mov          r7, r6
00449d44: ldr.w        r3, [lr, #0x4ec]
00449d48: add.w        r2, r7, r7, lsl #2
00449d4c: add.w        r8, r6, r6, lsl #2
00449d50: add.w        r1, r3, r2, lsl #2
00449d54: add.w        sb, r3, r8, lsl #2
00449d58: ldr          r3, [sp, #0x1c]
00449d5a: cbz          r3, #0x449d8a
00449d5c: ldr.w        r3, [lr, #0x4f0]
00449d60: add.w        r5, r3, r2, lsl #2
00449d64: ldm.w        r5, {r0, r2, r3, r4}
00449d68: stm.w        r1, {r0, r2, r3, r4}
00449d6c: ldr          r3, [r5, #0x10]
00449d6e: str          r3, [r1, #0x10]
00449d70: ldr          r3, [sp, #0x18]
00449d72: ldr          r3, [r3, #4]
00449d74: ldr.w        r3, [r3, #0x4f0]
00449d78: add.w        r5, r3, r8, lsl #2
00449d7c: ldm.w        r5, {r0, r2, r3, r4}
00449d80: stm.w        sb, {r0, r2, r3, r4}
00449d84: ldr          r3, [r5, #0x10]
00449d86: str.w        r3, [sb, #0x10]
00449d8a: add          r0, sp, #0x40
00449d8c: movs         r2, #0x14
00449d8e: bl           #0x4010e0
00449d92: add          r0, sp, #0x28
00449d94: movs         r2, #0x14
00449d96: mov          r1, sb
00449d98: bl           #0x4010e0
00449d9c: ldr          r2, [sp, #0x18]
00449d9e: ldr          r3, [r2, #4]
00449da0: ldr.w        r3, [r3, #0x4e8]
00449da4: ldrsb        r5, [r3, r7]
00449da6: ldrsb        r4, [r3, r6]
00449da8: ldrd         r7, r3, [sp, #0x24]
00449dac: ldr          r6, [sp, #0x20]
00449dae: str          r4, [sp, #0xc]
00449db0: asrs         r1, r3, #0x1f
00449db2: umull        r2, r3, r3, r7
00449db6: str          r6, [sp, #0x10]
00449db8: str          r5, [sp, #8]
00449dba: mla          r0, r1, r7, r3
00449dbe: lsls         r3, r0, #0x1c
00449dc0: orr.w        r1, r3, r2, lsr #4
00449dc4: ldr          r2, [sp, #0x2c]
00449dc6: asrs         r3, r2, #0x1f
00449dc8: adds         r2, r2, r1
00449dca: adc.w        r3, r3, r0, asr #4
00449dce: str          r3, [sp, #4]
00449dd0: ldr          r3, [sp, #0x40]
00449dd2: str          r2, [sp]
00449dd4: asrs         r1, r3, #0x1f
00449dd6: umull        r2, r3, r3, r7
00449dda: mla          r0, r1, r7, r3
00449dde: lsls         r3, r0, #0x1c
00449de0: orr.w        r1, r3, r2, lsr #4
00449de4: ldr          r2, [sp, #0x44]
00449de6: asrs         r3, r2, #0x1f
00449de8: adds         r2, r2, r1
00449dea: adc.w        r3, r3, r0, asr #4
00449dee: bl           #0x44b2fc
00449df2: ldr          r3, [sp, #0x30]
00449df4: strd         r0, r1, [sl]
00449df8: str          r4, [sp, #0xc]
00449dfa: asrs         r1, r3, #0x1f
00449dfc: umull        r2, r3, r3, r7
00449e00: str          r6, [sp, #0x10]
00449e02: str          r5, [sp, #8]
00449e04: mla          r1, r1, r7, r3
00449e08: lsls         r3, r1, #0x16
00449e0a: orr.w        r3, r3, r2, lsr #10
00449e0e: umull        r2, r3, r3, r7
00449e12: asrs         r1, r1, #0xa
00449e14: mla          r4, r1, r7, r3
00449e18: lsls         r3, r4, #0x19
00449e1a: orr.w        r0, r3, r2, lsr #7
00449e1e: ldr          r3, [sp, #0x34]
00449e20: asrs         r1, r3, #0x1f
00449e22: umull        r2, r3, r3, r7
00449e26: mla          r1, r1, r7, r3
00449e2a: lsls         r3, r1, #0x19
00449e2c: orr.w        r3, r3, r2, lsr #7
00449e30: asrs         r2, r1, #7
00449e32: adds         r3, r3, r0
00449e34: adc.w        r1, r2, r4, asr #7
00449e38: ldr          r2, [sp, #0x38]
00449e3a: adds         r3, r3, r2
00449e3c: str          r3, [sp]
00449e3e: ldr          r3, [sp, #0x48]
00449e40: adc.w        r2, r1, r2, asr #31
00449e44: str          r2, [sp, #4]
00449e46: asrs         r1, r3, #0x1f
00449e48: umull        r2, r3, r3, r7
00449e4c: mla          r1, r1, r7, r3
00449e50: lsls         r3, r1, #0x16
00449e52: orr.w        r3, r3, r2, lsr #10
00449e56: umull        r2, r3, r3, r7
00449e5a: asrs         r1, r1, #0xa
00449e5c: mla          r4, r1, r7, r3
00449e60: lsls         r3, r4, #0x19
00449e62: orr.w        r0, r3, r2, lsr #7
00449e66: ldr          r3, [sp, #0x4c]
00449e68: asrs         r1, r3, #0x1f
00449e6a: umull        r2, r3, r3, r7
00449e6e: mla          r1, r1, r7, r3
00449e72: lsls         r3, r1, #0x19
00449e74: orr.w        r3, r3, r2, lsr #7
00449e78: asrs         r2, r1, #7
00449e7a: adds         r1, r0, r3
00449e7c: ldr          r3, [sp, #0x50]
00449e7e: adc.w        r0, r2, r4, asr #7
00449e82: adds         r2, r1, r3
00449e84: adc.w        r3, r0, r3, asr #31
00449e88: bl           #0x44b2fc
00449e8c: ldr          r3, [sp, #0x7c]
00449e8e: strd         r0, r1, [r3]
00449e92: movs         r0, #0
00449e94: add          sp, #0x54
00449e96: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00449e9a: subs         r7, r6, #1
00449e9c: b            #0x449d44
00449e9e: movs         r6, #0
00449ea0: movs         r7, #0
00449ea2: b            #0x449d44
00449ea4: ldr          r0, [pc, #4] ; literal 0xfffffefa
00449ea6: add          sp, #0x54
00449ea8: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
