00534e0c: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00534e10: add.w        fp, sp, #0x18
00534e14: mov          r8, r1
00534e16: ldr          r1, [pc, #0xe8]
00534e18: mov          r4, r0
00534e1a: ldr          r0, [pc, #0xe0]
00534e1c: bl           #0x426700
00534e20: ldr          r3, [r4]
00534e22: mov          r1, r8
00534e24: mov          r0, r4
00534e26: ldr.w        r3, [r3, #0xc0]
00534e2a: blx          r3
00534e2c: mov          r5, r0
00534e2e: cmp          r5, #0
00534e30: bne          #0x534eec
00534e32: movw         r7, #0x7656
00534e36: ldrb         r3, [r4, r7]
00534e38: adds         r6, r7, #1
00534e3a: cbnz         r3, #0x534e44
00534e3c: ldrb         r3, [r4, r6]
00534e3e: cbnz         r3, #0x534e44
00534e40: movs         r3, #0
00534e42: b            #0x534e46
00534e44: movs         r3, #1
00534e46: mov.w        sb, #0
00534e4a: cbz          r3, #0x534e9e
00534e4c: ldr          r3, [r4]
00534e4e: mov          r1, r8
00534e50: mov          r0, r4
00534e52: ldr.w        r3, [r3, #0xbc]
00534e56: blx          r3
00534e58: mov          r5, r0
00534e5a: cmp          r5, #0
00534e5c: bne          #0x534eec
00534e5e: ldr          r3, [r4]
00534e60: mov          r0, r4
00534e62: ldr.w        r3, [r3, #0xb4]
00534e66: blx          r3
00534e68: mov          r5, r0
00534e6a: cbnz         r5, #0x534eec
00534e6c: ldr          r3, [r4]
00534e6e: mov          r0, r4
00534e70: ldr.w        r3, [r3, #0xd8]
00534e74: blx          r3
00534e76: mov          r5, r0
00534e78: cbnz         r5, #0x534eec
00534e7a: movs         r1, #0
00534e7c: mov          r0, r4
00534e7e: bl           #0x534f04
00534e82: movw         r3, #0x6f20
00534e86: adds         r1, r4, r3
00534e88: movw         r3, #0x6f1c
00534e8c: adds         r0, r4, r3
00534e8e: bl           #0x53f708
00534e92: mov          r5, r0
00534e94: cbnz         r5, #0x534eec
00534e96: strb.w       sb, [r4, r7]
00534e9a: strb.w       sb, [r4, r6]
00534e9e: movw         r6, #0x7658
00534ea2: ldrb         r3, [r4, r6]
00534ea4: cbz          r3, #0x534eec
00534ea6: ldr          r3, [r4]
00534ea8: mov          r0, r4
00534eaa: ldr.w        r3, [r3, #0xc8]
00534eae: blx          r3
00534eb0: movw         r1, #0x45a0
00534eb4: ldrh         r2, [r4, r1]
00534eb6: movw         r3, #0x768c
00534eba: strh         r2, [r4, r3]
00534ebc: movw         r3, #0x37cc
00534ec0: strh         r2, [r4, r3]
00534ec2: ldrh         r3, [r4, r1]
00534ec4: cbz          r3, #0x534eec
00534ec6: movw         r3, #0x5374
00534eca: ldrh         r3, [r4, r3]
00534ecc: cbz          r3, #0x534eec
00534ece: movw         r3, #0x6148
00534ed2: adds         r2, r4, r1
00534ed4: adds         r0, r4, r3
00534ed6: movw         r3, #0xdd4
00534eda: mov          r1, r3
00534edc: bl           #0x55ae54
00534ee0: ldr          r1, [pc, #0x14]
00534ee2: ldr          r0, [pc, #0x10]
00534ee4: strb.w       sb, [r4, r6]
00534ee8: bl           #0x426700
00534eec: mov          r0, r5
00534eee: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
