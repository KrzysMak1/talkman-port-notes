100ce068: push.w       {r3, r4, r5, r6, fp, lr}
100ce06c: add.w        fp, sp, #0x10
100ce070: ldr          r6, [sp, #0x18]
100ce072: mov          r5, r3
100ce074: mov          r4, r2
100ce076: cbnz         r6, #0x100ce07e
100ce078: ldr          r0, [pc, #0x34] ; 0xfffffefa
100ce07a: pop.w        {r3, r4, r5, r6, fp, pc}
100ce07e: movs         r2, #0
100ce080: cbz          r4, #0x100ce090
100ce082: ldrh         r3, [r5], #2
100ce086: cmp          r1, r3
100ce088: bls          #0x100ce0a0
100ce08a: adds         r2, r2, #1
100ce08c: cmp          r2, r4
100ce08e: blo          #0x100ce082
100ce090: add.w        r3, r6, r4, lsl #1
100ce094: ldrh         r3, [r3, #-0x2]
100ce098: strh         r3, [r0]
100ce09a: movs         r0, #0
100ce09c: pop.w        {r3, r4, r5, r6, fp, pc}
100ce0a0: cmp          r2, r4
100ce0a2: bhs          #0x100ce090
100ce0a4: ldrh.w       r3, [r6, r2, lsl #1]
100ce0a8: strh         r3, [r0]
100ce0aa: movs         r0, #0
100ce0ac: pop.w        {r3, r4, r5, r6, fp, pc}
