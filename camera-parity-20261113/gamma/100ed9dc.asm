100ed9dc: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100ed9e0: add.w        fp, sp, #0x1c
100ed9e4: sub          sp, #0x1c
100ed9e6: ldr          r4, [r0, #4]
100ed9e8: strd         r2, r3, [sp, #0x10]
100ed9ec: mov          lr, r2
100ed9ee: cmp          r4, #0
100ed9f0: mov          sl, r1
100ed9f2: mov          r8, r0
100ed9f4: beq.w        #0x100edafa
100ed9f8: ldrb.w       r1, [r4, #0x4e4]
100ed9fc: cmp          r1, #0
100ed9fe: beq          #0x100edafa
100eda00: ldr.w        r2, [r4, #0x4e8]
100eda04: cmp          r2, #0
100eda06: beq          #0x100edafa
100eda08: ldr.w        r7, [r4, #0x4ec]
100eda0c: cmp          r7, #0
100eda0e: beq          #0x100edafa
100eda10: ldr.w        r4, [r4, #0x4f0]
100eda14: cmp          r4, #0
100eda16: beq          #0x100edafa
100eda18: movs         r5, #0
100eda1a: movs         r6, #0
100eda1c: cmp          r1, #1
100eda1e: bls          #0x100eda3c
100eda20: movs         r3, #0
100eda22: strd         r3, r3, [sp, #8]
100eda26: add          r3, sp, #0xc
100eda28: str          r3, [sp]
100eda2a: add          r3, sp, #8
100eda2c: sxtb.w       r0, lr
100eda30: bl           #0x100ee694
100eda34: cmp          r0, #0
100eda36: bne          #0x100edaf4
100eda38: ldrd         r5, r6, [sp, #8]
100eda3c: add.w        r3, r5, r5, lsl #2
100eda40: add.w        lr, r6, r6, lsl #2
100eda44: add.w        sb, r7, r3, lsl #2
100eda48: add.w        r7, r7, lr, lsl #2
100eda4c: cmp.w        sl, #0
100eda50: beq          #0x100eda7c
100eda52: add.w        r4, r4, r3, lsl #2
100eda56: ldm.w        r4, {r0, r1, r2, r3}
100eda5a: stm.w        sb, {r0, r1, r2, r3}
100eda5e: ldr          r3, [r4, #0x10]
100eda60: str.w        r3, [sb, #0x10]
100eda64: ldr.w        r3, [r8, #4]
100eda68: ldr.w        r3, [r3, #0x4f0]
100eda6c: add.w        r4, r3, lr, lsl #2
100eda70: ldm.w        r4, {r0, r1, r2, r3}
100eda74: stm.w        r7, {r0, r1, r2, r3}
100eda78: ldr          r3, [r4, #0x10]
100eda7a: str          r3, [r7, #0x10]
100eda7c: ldr.w        r3, [r8, #4]
100eda80: ldr          r2, [r7]
100eda82: ldr.w        r1, [sb]
100eda86: ldr.w        r3, [r3, #0x4e8]
100eda8a: ldrsb        r5, [r3, r5]
100eda8c: ldrsb        r4, [r3, r6]
100eda8e: ldr          r6, [sp, #0x10]
100eda90: mov          r3, r5
100eda92: str          r4, [sp]
100eda94: str          r6, [sp, #4]
100eda96: bl           #0x100ee824
100eda9a: ldr.w        r8, [sp, #0x14]
100eda9e: mov          r3, r5
100edaa0: str          r6, [sp, #4]
100edaa2: str.w        r0, [r8]
100edaa6: ldr          r2, [r7, #4]
100edaa8: ldr.w        r1, [sb, #4]
100edaac: str          r4, [sp]
100edaae: bl           #0x100ee824
100edab2: str.w        r0, [r8, #4]
100edab6: ldr          r2, [r7, #8]
100edab8: ldr.w        r1, [sb, #8]
100edabc: mov          r3, r5
100edabe: str          r6, [sp, #4]
100edac0: str          r4, [sp]
100edac2: bl           #0x100ee824
100edac6: str.w        r0, [r8, #8]
100edaca: ldr          r2, [r7, #0xc]
100edacc: ldr.w        r1, [sb, #0xc]
100edad0: mov          r3, r5
100edad2: str          r6, [sp, #4]
100edad4: str          r4, [sp]
100edad6: bl           #0x100ee824
100edada: str.w        r0, [r8, #0xc]
100edade: ldr          r2, [r7, #0x10]
100edae0: ldr.w        r1, [sb, #0x10]
100edae4: mov          r3, r5
100edae6: str          r6, [sp, #4]
100edae8: str          r4, [sp]
100edaea: bl           #0x100ee824
100edaee: str.w        r0, [r8, #0x10]
100edaf2: movs         r0, #0
100edaf4: add          sp, #0x1c
100edaf6: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100edafa: mvn          r0, #0x106
100edafe: add          sp, #0x1c
100edb00: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
