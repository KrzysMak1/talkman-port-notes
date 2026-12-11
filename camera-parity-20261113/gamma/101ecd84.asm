101ecd84: push.w       {r4, r5, r6, r7, fp, lr}
101ecd88: add.w        fp, sp, #0x10
101ecd8c: ldr          r7, [r0]
101ecd8e: movs         r6, #0
101ecd90: cbz          r7, #0x101ecdb4
101ecd92: add.w        r5, r0, #8
101ecd96: ldr          r4, [r5], #0xc
101ecd9a: cmp          r4, r1
101ecd9c: bne          #0x101ecdae
101ecd9e: ldr          r4, [r5, #-0x8]
101ecda2: cmp          r4, r2
101ecda4: bne          #0x101ecdae
101ecda6: ldr          r4, [r5, #-0x4]
101ecdaa: cmp          r4, r3
101ecdac: beq          #0x101ecdba
101ecdae: adds         r6, r6, #1
101ecdb0: cmp          r6, r7
101ecdb2: blo          #0x101ecd96
101ecdb4: movs         r0, #0
101ecdb6: pop.w        {r4, r5, r6, r7, fp, pc}
101ecdba: add.w        r3, r6, #0x20
101ecdbe: ldr.w        r0, [r0, r3, lsl #2]
101ecdc2: pop.w        {r4, r5, r6, r7, fp, pc}
