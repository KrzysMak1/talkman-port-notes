004b5724: push.w       {fp, lr}
004b5728: mov          fp, sp
004b572a: movs         r3, #0
004b572c: cmp          r1, #0x14
004b572e: bgt          #0x4b5774
004b5730: beq          #0x4b576a
004b5732: cmp          r1, #0xb
004b5734: bgt          #0x4b575c
004b5736: beq          #0x4b5752
004b5738: cbz          r1, #0x4b5748
004b573a: cmp          r1, #0xa
004b573c: bne          #0x4b5780
004b573e: movs         r2, #1
004b5740: str          r2, [r0]
004b5742: mov          r0, r3
004b5744: pop.w        {fp, pc}
004b5748: movs         r2, #0
004b574a: str          r2, [r0]
004b574c: mov          r0, r3
004b574e: pop.w        {fp, pc}
004b5752: movs         r2, #2
004b5754: str          r2, [r0]
004b5756: mov          r0, r3
004b5758: pop.w        {fp, pc}
004b575c: cmp          r1, #0x13
004b575e: bne          #0x4b5780
004b5760: movs         r2, #6
004b5762: str          r2, [r0]
004b5764: mov          r0, r3
004b5766: pop.w        {fp, pc}
004b576a: movs         r2, #4
004b576c: str          r2, [r0]
004b576e: mov          r0, r3
004b5770: pop.w        {fp, pc}
004b5774: cmp          r1, #0x1e
004b5776: beq          #0x4b5796
004b5778: cmp          r1, #0x28
004b577a: beq          #0x4b578c
004b577c: cmp          r1, #0x5a
004b577e: beq          #0x4b5796
004b5780: movs         r3, #7
004b5782: str          r3, [r0]
004b5784: ldr          r3, [pc, #0x18] ; literal 0xfffffefa
004b5786: mov          r0, r3
004b5788: pop.w        {fp, pc}
004b578c: movs         r2, #3
004b578e: str          r2, [r0]
004b5790: mov          r0, r3
004b5792: pop.w        {fp, pc}
004b5796: movs         r2, #5
004b5798: str          r2, [r0]
004b579a: mov          r0, r3
004b579c: pop.w        {fp, pc}
