101fe13c: push.w       {r4, r5, r6, r7, fp, lr}
101fe140: add.w        fp, sp, #0x10
101fe144: ldr          r5, [r3, #0x48]
101fe146: mov          r0, r1
101fe148: cbnz         r5, #0x101fe150
101fe14a: ldr          r0, [pc, #0x5c] ; 0xfffffefa
101fe14c: pop.w        {r4, r5, r6, r7, fp, pc}
101fe150: ldr          r2, [pc, #0x50] ; 0x1050000e
101fe152: ldr          r1, [pc, #0x4c] ; 0x1040001a
101fe154: mov.w        r3, #0xc00
101fe158: bl           #0x101ecd84
101fe15c: mov          r6, r0
101fe15e: cbnz         r6, #0x101fe168
101fe160: mvn          r0, #0x106
101fe164: pop.w        {r4, r5, r6, r7, fp, pc}
101fe168: movs         r4, #0
101fe16a: movs         r7, #0
101fe16c: lsls         r3, r4, #2
101fe16e: add.w        r2, r3, r3, asr #8
101fe172: add.w        r1, r5, r2, lsl #1
101fe176: ldrh.w       r0, [r1, #0x21e]
101fe17a: add.w        r2, r6, r4, lsl #1
101fe17e: lsrs         r3, r0, #4
101fe180: uxtb         r1, r3
101fe182: adds         r3, r7, #1
101fe184: strh.w       r1, [r6, r4, lsl #1]
101fe188: uxth         r4, r3
101fe18a: mov          r7, r4
101fe18c: cmp          r4, #0x40
101fe18e: strh.w       r1, [r2, #0x400]
101fe192: strh.w       r1, [r2, #0x800]
101fe196: blo          #0x101fe16c
101fe198: movs         r0, #0
101fe19a: pop.w        {r4, r5, r6, r7, fp, pc}
