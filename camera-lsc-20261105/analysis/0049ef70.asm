0049ef70: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049ef74: add.w        fp, sp, #0x1c
0049ef78: sub          sp, #0x34
0049ef7a: ldrb         r5, [r0, #1]
0049ef7c: ldrb         r4, [r0, #5]
0049ef7e: ldrb.w       sl, [r0]
0049ef82: ldrb         r7, [r0, #2]
0049ef84: strd         r2, r5, [sp, #0x24]
0049ef88: cmp          r1, r4
0049ef8a: str          r3, [sp, #0x20]
0049ef8c: mov.w        r8, #0
0049ef90: ble          #0x49ef9c
0049ef92: mvn          r0, #0x104
0049ef96: add          sp, #0x34
0049ef98: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049ef9c: ldr          r3, [r0, #0xc]
0049ef9e: ldr.w        r6, [r3, r1, lsl #2]
0049efa2: cbz          r6, #0x49f024
0049efa4: adds         r2, r5, #2
0049efa6: add.w        r3, sl, #2
0049efaa: mul          r3, r2, r3
0049efae: lsls         r1, r3, #2
0049efb0: beq          #0x49f024
0049efb2: movw         r3, #0x2030
0049efb6: movt         r3, #0x5a
0049efba: ldr          r2, [pc, #0x74] ; literal 0x7370694e
0049efbc: mov.w        r0, #0x200
0049efc0: ldr          r3, [r3]
0049efc2: blx          r3
0049efc4: mov          sb, r0
0049efc6: cbz          r0, #0x49f024
0049efc8: cbz          r7, #0x49f00c
0049efca: ldrd         r0, r8, [sp, #0x24]
0049efce: ldr          r1, [sp, #0x20]
0049efd0: ldr          r4, [sp, #0x58]
0049efd2: mul          r3, sl, r8
0049efd6: str          r3, [sp, #0x28]
0049efd8: mul          r3, r1, r0
0049efdc: ldr          r5, [sp, #0x28]
0049efde: str          r3, [sp, #0x2c]
0049efe0: mov          r2, sl
0049efe2: str.w        sb, [sp, #0x1c]
0049efe6: str          r4, [sp, #0x18]
0049efe8: str          r1, [sp, #0x14]
0049efea: str          r0, [sp, #0x10]
0049efec: str          r6, [sp, #8]
0049efee: str.w        r8, [sp, #4]
0049eff2: bl           #0x49f034
0049eff6: ldr          r3, [sp, #0x2c]
0049eff8: ldrd         r1, r0, [sp, #0x20]
0049effc: add.w        r6, r6, r5, lsl #2
0049f000: add.w        r4, r4, r3, lsl #2
0049f004: subs         r7, r7, #1
0049f006: bne          #0x49efe0
0049f008: mov.w        r8, #0
0049f00c: movw         r3, #0x2148
0049f010: movt         r3, #0x5a
0049f014: ldr          r1, [pc, #0x18] ; literal 0x7370694e
0049f016: mov          r0, sb
0049f018: ldr          r3, [r3]
0049f01a: blx          r3
0049f01c: mov          r0, r8
0049f01e: add          sp, #0x34
0049f020: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049f024: mvn          r8, #0x102
0049f028: mov          r0, r8
0049f02a: add          sp, #0x34
0049f02c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
