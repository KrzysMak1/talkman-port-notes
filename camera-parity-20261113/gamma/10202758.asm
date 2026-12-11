10202758: push.w       {r4, r5, fp, lr}
1020275c: add.w        fp, sp, #8
10202760: ldr          r4, [r3, #0x48]
10202762: mov          r0, r1
10202764: cbnz         r4, #0x1020276c
10202766: ldr          r0, [pc, #0x54] ; 0xfffffefa
10202768: pop.w        {r4, r5, fp, pc}
1020276c: ldr          r2, [pc, #0x48] ; 0x1050000e
1020276e: ldr          r1, [pc, #0x44] ; 0x1040001a
10202770: mov.w        r3, #0xc00
10202774: bl           #0x101ecd84
10202778: cbnz         r0, #0x10202782
1020277a: mvn          r0, #0x106
1020277e: pop.w        {r4, r5, fp, pc}
10202782: movs         r1, #0
10202784: movs         r5, #0
10202786: add.w        r3, r4, r1, lsl #1
1020278a: ldrh.w       r3, [r3, #0x21e]
1020278e: lsrs         r2, r3, #4
10202790: add.w        r3, r0, r1, lsl #1
10202794: strh.w       r2, [r3, #0x400]
10202798: strh.w       r2, [r3, #0x800]
1020279c: adds         r3, r5, #1
1020279e: strh.w       r2, [r0, r1, lsl #1]
102027a2: uxth         r1, r3
102027a4: mov          r5, r1
102027a6: cmp.w        r1, #0x100
102027aa: blo          #0x10202786
102027ac: movs         r0, #0
102027ae: pop.w        {r4, r5, fp, pc}
