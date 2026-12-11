00005df8: movs       r3, #5
00005dfa: ldr        r6, [r6]
00005dfc: movs       r7, #0xe
00005dfe: str        r0, [r1, #8]
00005e00: str        r0, [sp, #8]
00005e02: ldr        r0, [r5, #0x3c]
00005e04: add.w      r5, sp, #0x1d40
00005e08: str        r6, [r1, #4]
00005e0a: adds       r5, #0x1c
00005e0c: str        r3, [r1, #0xc]
00005e0e: str        r2, [sp, #0x28]
00005e10: str        r2, [sp, #0x30]
00005e12: str        r7, [sp, #0x38]
00005e14: bl         #0x167e8 ; 
00005e18: ldr        r1, [r5]
00005e1a: ldr        r4, [r4]
00005e1c: cmp        r1, r4
00005e1e: beq        #0x5e24
00005e20: blx        #0x4ee4 ; 
00005e24: add.w      sp, sp, #0x1d60
00005e28: add        sp, #4
00005e2a: pop        {r4, r5, r6, r7, pc}
00005e2c: ldr        r4, [r2, #0x58]
00005e2e: movs       r3, r0
00005e30: ldr        r2, [r2, #0x58]
00005e32: movs       r3, r0
00005e34: ldr        r6, [r0, #0x58]
00005e36: movs       r3, r0
00005e38: subs       r1, #0x3e
00005e3a: movs       r3, r0
00005e3c: ldrh       r3, [r3, #0x36]
00005e3e: movs       r2, r0
00005e40: bmi        #0x5ec2
00005e42: movs       r2, r0
00005e44: push.w     {r4, r5, r6, r7, r8, sb, sl, lr}
00005e48: sub.w      sp, sp, #0x8400
00005e4c: ldr.w      sb, [pc, #0xc0]
00005e50: sub        sp, #0x60
00005e52: ldr        r0, [pc, #0xc0]
00005e54: add.w      r2, sp, #0x8400
00005e58: add        sb, pc
00005e5a: ldr.w      sb, [sb]
00005e5e: adds       r2, #0x5c
00005e60: add        r0, pc
00005e62: ldr.w      r3, [sb]
00005e66: str        r3, [r2]
00005e68: blx        #0x4ecc ; 
00005e6c: mov        r5, r0
00005e6e: cbnz       r0, #0x5e76
00005e70: mov.w      r0, #-1
00005e74: b          #0x5ef2
00005e76: ldr        r4, [r0, #0x44]
00005e78: movs       r1, #2
00005e7a: mov.w      r2, #0x10000
00005e7e: blx        r4
00005e80: ldr        r0, [r5, #0x40]
00005e82: cmp        r0, #0
00005e84: beq        #0x5e70
00005e86: ldr        r1, [r5, #0x28]
00005e88: ldr        r6, [r1]
00005e8a: cmp        r6, #0
00005e8c: beq        #0x5e70
00005e8e: ldr        r7, [r6, #0x48]
00005e90: mov        r1, r6
00005e92: movs       r2, #0
00005e94: mov.w      r0, #0x10000
00005e98: blx        r7
00005e9a: add        r7, sp, #0x60
00005e9c: mov.w      r8, #1
00005ea0: str.w      r8, [sp, #8]
00005ea4: add        r2, sp, #0x20
00005ea6: str        r2, [sp, #0x14]
00005ea8: mov.w      sl, #0x10000
00005eac: str        r8, [r7, #-0x60]
00005eb0: movs       r3, #5
00005eb2: str        r3, [sp, #0xc]
00005eb4: mov        r1, sp
00005eb6: ldr        r3, [r5, #0x40]
00005eb8: mov        r0, r5
00005eba: str.w      sl, [sp, #4]
00005ebe: str.w      r8, [sp, #0x24]
00005ec2: blx        r3
00005ec4: str        sl, [r7, #-0x5c]
00005ec8: movs       r0, #2
00005eca: str        r0, [r7, #-0x60]
00005ece: movs       r1, #0x19
00005ed0: str        r1, [r7, #-0x54]
00005ed4: mov        r0, r5
00005ed6: str        r8, [r7, #-0x58]
00005eda: mov        r1, sp
00005edc: ldr        r7, [r5, #0x40]
00005ede: blx        r7
00005ee0: ldr        r4, [r6, #0x4c]
00005ee2: mov        r0, sl
00005ee4: mov        r1, r6
00005ee6: movs       r2, #0
00005ee8: blx        r4
00005eea: mov        r0, r5
00005eec: blx        #0x4ed8 ; 
00005ef0: movs       r0, #0
00005ef2: add.w      r5, sp, #0x8400
00005ef6: adds       r5, #0x5c
00005ef8: ldr        r6, [r5]
00005efa: ldr.w      r2, [sb]
00005efe: cmp        r6, r2
00005f00: beq        #0x5f06
00005f02: blx        #0x4ee4 ; 
00005f06: add.w      sp, sp, #0x8400
00005f0a: add        sp, #0x60
00005f0c: pop.w      {r4, r5, r6, r7, r8, sb, sl, pc}
00005f10: ldr        r4, [r3, #0x4c]
00005f12: movs       r3, r0
00005f14: ldrh       r3, [r3, #0x32]
00005f16: movs       r2, r0
00005f18: ldr        r0, [pc, #0]
