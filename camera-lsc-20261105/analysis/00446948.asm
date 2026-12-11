00446948: push.w       {r3, r4, r5, r6, fp, lr}
0044694c: add.w        fp, sp, #0x10
00446950: mov          r6, r3
00446952: mov          r4, r2
00446954: mov          r5, r1
00446956: cmp.w        r1, #0x100
0044695a: bhs          #0x446962
0044695c: ldr          r0, [pc, #0x24] ; literal 0xfffffefa
0044695e: pop.w        {r3, r4, r5, r6, fp, pc}
00446962: ldr          r3, [r0, #4]
00446964: cbnz         r3, #0x44696c
00446966: ldr          r0, [pc, #0x20] ; literal 0xfffffefe
00446968: pop.w        {r3, r4, r5, r6, fp, pc}
0044696c: cbz          r4, #0x44697c
0044696e: mov          r2, r6
00446970: mov          r1, r4
00446972: mov          r0, r5
00446974: bl           #0x45950c
00446978: pop.w        {r3, r4, r5, r6, fp, pc}
0044697c: ldr          r0, [pc, #4] ; literal 0xfffffefa
0044697e: pop.w        {r3, r4, r5, r6, fp, pc}
