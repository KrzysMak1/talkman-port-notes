0045b718: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0045b71c: add.w        fp, sp, #0x18
0045b720: mov          r7, r1
0045b722: movs         r6, #0
0045b724: mov          r4, r0
0045b726: cbnz         r7, #0x45b72e
0045b728: ldr          r0, [pc, #0x88]
0045b72a: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0045b72e: movs         r3, #4
0045b730: str          r3, [r4, #4]
0045b732: ldrd         r3, r2, [r7, #0xc]
0045b736: mul          r3, r2, r3
0045b73a: lsl.w        sb, r3, #2
0045b73e: add.w        r3, sb, #0xb
0045b742: lsl.w        r8, r3, #2
0045b746: ldr          r3, [r4, #8]
0045b748: cmp          r8, r3
0045b74a: beq          #0x45b758
0045b74c: mov          r1, r8
0045b74e: mov          r0, r4
0045b750: bl           #0x46bb50
0045b754: mov          r6, r0
0045b756: cbnz         r6, #0x45b7a8
0045b758: ldrd         r3, r5, [r4, #0xc]
0045b75c: movs         r2, #0x2c
0045b75e: mov          r1, r7
0045b760: adds         r3, r3, #1
0045b762: mov          r0, r5
0045b764: strd         r8, r3, [r4, #8]
0045b768: bl           #0x4010e0
0045b76c: ldr          r1, [r7, #0x2c]
0045b76e: add.w        r0, r5, #0x2c
0045b772: mov          r2, sb
0045b774: bl           #0x4010e0
0045b778: ldr          r1, [r7, #0x30]
0045b77a: add.w        r4, sb, #0x2c
0045b77e: adds         r0, r5, r4
0045b780: mov          r2, sb
0045b782: bl           #0x4010e0
0045b786: ldr          r1, [r7, #0x34]
0045b788: add          r4, sb
0045b78a: adds         r0, r5, r4
0045b78c: mov          r2, sb
0045b78e: bl           #0x4010e0
0045b792: ldr          r1, [r7, #0x38]
0045b794: add          r4, sb
0045b796: adds         r0, r5, r4
0045b798: mov          r2, sb
0045b79a: bl           #0x4010e0
0045b79e: add.w        r3, r4, sb
0045b7a2: cmp          r3, r8
0045b7a4: beq          #0x45b7a8
0045b7a6: ldr          r6, [pc, #8]
0045b7a8: mov          r0, r6
0045b7aa: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
