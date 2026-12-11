0049edf8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049edfc: add.w        fp, sp, #0x1c
0049ee00: sub          sp, #0x14
0049ee02: mov          r7, r1
0049ee04: ldrb         r5, [r7]
0049ee06: movs         r6, #0
0049ee08: str          r7, [sp, #0xc]
0049ee0a: cmp          r5, #0
0049ee0c: mov          r8, r0
0049ee0e: beq          #0x49eeea
0049ee10: ldr          r0, [r7, #0xc]
0049ee12: cmp          r0, #0
0049ee14: beq          #0x49eeea
0049ee16: ldrb         r3, [r7, #4]
0049ee18: cmp          r3, #0
0049ee1a: beq          #0x49eeea
0049ee1c: ldrb.w       lr, [r8, #5]
0049ee20: cmp.w        lr, #0
0049ee24: beq          #0x49eeea
0049ee26: movs         r4, #0
0049ee28: mov          sl, r6
0049ee2a: mov          sb, r6
0049ee2c: str          r6, [sp, #8]
0049ee2e: cbz          r5, #0x49ee66
0049ee30: mov          r1, r0
0049ee32: ldr          r2, [r1], #4
0049ee36: ldr          r3, [r2, #0x1c]
0049ee38: cbz          r3, #0x49ee4e
0049ee3a: ldr          r3, [r2, #0x20]
0049ee3c: cbz          r3, #0x49ee4e
0049ee3e: ldr          r3, [r2, #0x14]
0049ee40: cbz          r3, #0x49ee4e
0049ee42: ldr          r3, [r2, #0x18]
0049ee44: cbz          r3, #0x49ee4e
0049ee46: ldrh         r3, [r2]
0049ee48: cbz          r3, #0x49ee4e
0049ee4a: ldrh         r3, [r2, #2]
0049ee4c: cbnz         r3, #0x49ee56
0049ee4e: adds         r4, r4, #1
0049ee50: cmp          r4, r5
0049ee52: blt          #0x49ee32
0049ee54: b            #0x49ee66
0049ee56: ldr.w        r3, [r0, r4, lsl #2]
0049ee5a: ldrh.w       sb, [r3, #2]
0049ee5e: ldrh.w       sl, [r3]
0049ee62: str.w        sb, [sp, #8]
0049ee66: mul          r3, sb, sl
0049ee6a: lsls         r5, r3, #2
0049ee6c: mul          r3, lr, r5
0049ee70: lsls         r1, r3, #2
0049ee72: beq          #0x49eee6
0049ee74: movw         r3, #0x2030
0049ee78: movt         r3, #0x5a
0049ee7c: ldr          r2, [pc, #0x74]
0049ee7e: mov.w        r0, #0x200
0049ee82: ldr          r3, [r3]
0049ee84: blx          r3
0049ee86: mov          r4, r0
0049ee88: cbz          r4, #0x49eee6
0049ee8a: ldrb.w       r3, [r8, #5]
0049ee8e: movs         r0, #0
0049ee90: cbz          r3, #0x49eec2
0049ee92: ldr          r7, [sp, #8]
0049ee94: mov          sb, r0
0049ee96: mul          r2, r0, r5
0049ee9a: mov          r3, r7
0049ee9c: add.w        r1, r4, r2, lsl #2
0049eea0: mov          r2, sl
0049eea2: str          r1, [sp]
0049eea4: mov          r1, r0
0049eea6: mov          r0, r8
0049eea8: bl           #0x49ef70
0049eeac: ldrb.w       r2, [r8, #5]
0049eeb0: add.w        r3, sb, #1
0049eeb4: orrs         r6, r0
0049eeb6: uxtb         r0, r3
0049eeb8: mov          sb, r0
0049eeba: cmp          r0, r2
0049eebc: blo          #0x49ee96
0049eebe: ldr          r7, [sp, #0xc]
0049eec0: cbnz         r6, #0x49eece
0049eec2: mov          r2, r7
0049eec4: mov          r1, r4
0049eec6: mov          r0, r8
0049eec8: bl           #0x49eef8
0049eecc: mov          r6, r0
0049eece: movw         r3, #0x2148
0049eed2: movt         r3, #0x5a
0049eed6: ldr          r1, [pc, #0x1c]
0049eed8: mov          r0, r4
0049eeda: ldr          r3, [r3]
0049eedc: blx          r3
0049eede: mov          r0, r6
0049eee0: add          sp, #0x14
0049eee2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049eee6: mvn          r6, #0x102
0049eeea: mov          r0, r6
0049eeec: add          sp, #0x14
0049eeee: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
