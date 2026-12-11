0046ea84: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0046ea88: add.w        fp, sp, #0x1c
0046ea8c: sub          sp, #0x1c
0046ea8e: ldr          r2, [r1, #4]
0046ea90: mov          r0, r3
0046ea92: mov          sl, r1
0046ea94: orr          r2, r2, #2
0046ea98: str          r2, [r1, #4]
0046ea9a: ldr          r3, [r0, #0x1c]
0046ea9c: cbnz         r3, #0x46eaa6
0046ea9e: ldr          r0, [pc, #0x128] ; literal 0xfffffefa
0046eaa0: add          sp, #0x1c
0046eaa2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046eaa6: ldr.w        r8, [r3, #4]
0046eaaa: cmp.w        r8, #0
0046eaae: beq          #0x46ea9e
0046eab0: movs         r3, #0
0046eab2: strh.w       r3, [sp, #0x10]
0046eab6: strh.w       r3, [sp, #0x12]
0046eaba: strh.w       r3, [sp, #0x14]
0046eabe: strh.w       r3, [sp, #0x16]
0046eac2: ldrb.w       r3, [r0, #0x20]
0046eac6: ldr          r2, [r0, #0x14]
0046eac8: mov.w        sb, #0
0046eacc: cbz          r3, #0x46eb1a
0046eace: ldr          r3, [r0, #0x10]
0046ead0: movs         r1, #0
0046ead2: strb.w       r1, [sp, #0x10]
0046ead6: mul          r3, r2, r3
0046eada: add.w        r2, r3, #0x80
0046eade: ldr          r3, [r0, #0x18]
0046eae0: mul          r3, r2, r3
0046eae4: lsls         r3, r3, #0x10
0046eae6: adds.w       r0, r3, #0x8000
0046eaea: beq          #0x46eb04
0046eaec: add          r3, sp, #0x10
0046eaee: ldr.w        r2, [r8, #0x358]
0046eaf2: ldrb.w       r1, [r8, #0x354]
0046eaf6: str          r3, [sp]
0046eaf8: ldr.w        r3, [r8, #0x364]
0046eafc: bl           #0x44a030
0046eb00: ldrb.w       r1, [sp, #0x10]
0046eb04: ldrb.w       r3, [r8, #0x360]
0046eb08: rsb.w        r3, r3, #0xa
0046eb0c: lsl.w        r3, r1, r3
0046eb10: uxth         r4, r3
0046eb12: mov          r5, r4
0046eb14: mov          r6, r4
0046eb16: mov          r7, r4
0046eb18: b            #0x46eb4a
0046eb1a: add.w        r3, sp, #0x16
0046eb1e: str          r3, [sp, #0xc]
0046eb20: add          r3, sp, #0x14
0046eb22: str          r3, [sp, #8]
0046eb24: add          r3, sp, #0x10
0046eb26: str          r3, [sp, #4]
0046eb28: ldr          r1, [r0, #0x10]
0046eb2a: add.w        r3, sp, #0x12
0046eb2e: str          r3, [sp]
0046eb30: mov          r3, r8
0046eb32: bl           #0x44a4fc
0046eb36: mov          sb, r0
0046eb38: cbnz         r0, #0x46ebb6
0046eb3a: ldrh.w       r4, [sp, #0x10]
0046eb3e: ldrh.w       r5, [sp, #0x12]
0046eb42: ldrh.w       r6, [sp, #0x14]
0046eb46: ldrh.w       r7, [sp, #0x16]
0046eb4a: ldr          r2, [pc, #0x78] ; literal 0x10500007
0046eb4c: ldr          r1, [pc, #0x70] ; literal 0x1040000f
0046eb4e: movs         r3, #8
0046eb50: mov          r0, sl
0046eb52: bl           #0x46bcb4
0046eb56: cbnz         r0, #0x46eb62
0046eb58: mvn          r0, #0x106
0046eb5c: add          sp, #0x1c
0046eb5e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046eb62: ldrb.w       r2, [r8, #0x56]
0046eb66: cmp          r2, #3
0046eb68: bhi          #0x46ebb2
0046eb6a: tbb          [pc, r2]
0046eb6e: lsrs         r2, r0, #8
0046eb70: subs         r2, r2, r0
0046eb72: strh         r4, [r0, #6]
0046eb74: strh         r5, [r0, #4]
0046eb76: strh         r6, [r0, #2]
0046eb78: strh         r7, [r0]
0046eb7a: mov          r0, sb
0046eb7c: add          sp, #0x1c
0046eb7e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046eb82: strh         r5, [r0, #6]
0046eb84: strh         r4, [r0, #4]
0046eb86: strh         r7, [r0, #2]
0046eb88: strh         r6, [r0]
0046eb8a: mov          r0, sb
0046eb8c: add          sp, #0x1c
0046eb8e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046eb92: strh         r6, [r0, #6]
0046eb94: strh         r7, [r0, #4]
0046eb96: strh         r4, [r0, #2]
0046eb98: strh         r5, [r0]
0046eb9a: mov          r0, sb
0046eb9c: add          sp, #0x1c
0046eb9e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046eba2: strh         r7, [r0, #6]
0046eba4: strh         r6, [r0, #4]
0046eba6: strh         r5, [r0, #2]
0046eba8: strh         r4, [r0]
0046ebaa: mov          r0, sb
0046ebac: add          sp, #0x1c
0046ebae: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0046ebb2: mvn          sb, #0x104
0046ebb6: mov          r0, sb
0046ebb8: add          sp, #0x1c
0046ebba: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
