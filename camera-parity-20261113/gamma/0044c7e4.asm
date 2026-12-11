0044c7e4: push.w       {r4, r5, fp, lr}
0044c7e8: add.w        fp, sp, #8
0044c7ec: mov          r4, r0
0044c7ee: ldr          r3, [r4, #4]
0044c7f0: mov          r5, r1
0044c7f2: mov          r0, r3
0044c7f4: ldr          r3, [r3]
0044c7f6: ldr          r3, [r3, #0xc]
0044c7f8: blx          r3
0044c7fa: ldr          r3, [r4, #0x1c]
0044c7fc: cmp          r3, r0
0044c7fe: beq          #0x44c860
0044c800: ldr          r3, [r4]
0044c802: mov.w        r1, #0x3e8
0044c806: mov          r0, r4
0044c808: ldr          r3, [r3, #0x14]
0044c80a: blx          r3
0044c80c: cbz          r0, #0x44c812
0044c80e: pop.w        {r4, r5, fp, pc}
0044c812: mov          r0, r4
0044c814: bl           #0x44cf4c
0044c818: cmp          r0, #0
0044c81a: bne          #0x44c80e
0044c81c: ldr          r3, [r4, #4]
0044c81e: mov          r0, r3
0044c820: ldr          r3, [r3]
0044c822: ldr          r3, [r3, #0xc]
0044c824: blx          r3
0044c826: mov          r1, r0
0044c828: add.w        r0, r4, #0x20
0044c82c: bl           #0x44c2bc
0044c830: cmp          r0, #0
0044c832: bne          #0x44c80e
0044c834: ldr          r3, [r4]
0044c836: add.w        r1, r4, #0x20
0044c83a: mov          r0, r4
0044c83c: ldr          r3, [r3, #0x18]
0044c83e: blx          r3
0044c840: cmp          r0, #0
0044c842: bne          #0x44c80e
0044c844: ldr          r3, [r4]
0044c846: mov.w        r1, #0x3e8
0044c84a: mov          r0, r4
0044c84c: ldr          r3, [r3, #0x10]
0044c84e: blx          r3
0044c850: cmp          r0, #0
0044c852: bne          #0x44c80e
0044c854: ldr          r3, [r4, #4]
0044c856: mov          r0, r3
0044c858: ldr          r3, [r3]
0044c85a: ldr          r3, [r3, #0xc]
0044c85c: blx          r3
0044c85e: str          r0, [r4, #0x1c]
0044c860: ldr          r3, [r4, #0x20]
0044c862: movs         r0, #0
0044c864: str          r3, [r5]
0044c866: ldr          r3, [r4, #0x24]
0044c868: str          r3, [r5, #4]
0044c86a: pop.w        {r4, r5, fp, pc}
