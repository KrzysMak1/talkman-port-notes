0049c6d0: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049c6d4: add.w        fp, sp, #0x1c
0049c6d8: sub          sp, #0x44
0049c6da: mov          r6, r0
0049c6dc: ldr          r4, [r6, #0x10]
0049c6de: mov          r7, r3
0049c6e0: str          r2, [sp, #0x18]
0049c6e2: mov          r8, r1
0049c6e4: cbnz         r4, #0x49c6ee
0049c6e6: ldr          r0, [pc, #0x268] ; literal 0xfffffefe
0049c6e8: add          sp, #0x44
0049c6ea: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049c6ee: ldr          r3, [r6, #4]
0049c6f0: mov          r0, r3
0049c6f2: ldr          r3, [r3]
0049c6f4: ldr          r3, [r3, #8]
0049c6f6: blx          r3
0049c6f8: mov          r4, r0
0049c6fa: ldr          r4, [r4]
0049c6fc: movs         r3, #0
0049c6fe: movs         r2, #0
0049c700: ldr          r4, [r4, #0x2c]
0049c702: movs         r1, #0
0049c704: str          r3, [sp, #4]
0049c706: str          r3, [sp]
0049c708: blx          r4
0049c70a: ldr          r3, [r6, #4]
0049c70c: ldrd         sl, r4, [r6, #0x1c]
0049c710: ldr.w        sb, [r6, #0x18]
0049c714: mov          r0, r3
0049c716: ldr          r3, [r3]
0049c718: str          r4, [sp, #0x14]
0049c71a: ldr          r3, [r3, #8]
0049c71c: blx          r3
0049c71e: mov          r3, r0
0049c720: ldr          r3, [r3]
0049c722: ldr          r3, [r3, #8]
0049c724: blx          r3
0049c726: cbnz         r0, #0x49c754
0049c728: ldr          r3, [r6, #4]
0049c72a: mov          r0, r3
0049c72c: ldr          r3, [r3]
0049c72e: ldr          r3, [r3, #8]
0049c730: blx          r3
0049c732: mov          r3, r0
0049c734: ldr          r3, [r3]
0049c736: ldr          r3, [r3, #0x18]
0049c738: blx          r3
0049c73a: cbnz         r0, #0x49c754
0049c73c: ldr          r3, [r6, #4]
0049c73e: mov          r0, r3
0049c740: ldr          r3, [r3]
0049c742: ldr          r3, [r3, #8]
0049c744: blx          r3
0049c746: mov          r3, r0
0049c748: ldr          r3, [r3]
0049c74a: ldr          r3, [r3, #0x20]
0049c74c: blx          r3
0049c74e: cbnz         r0, #0x49c754
0049c750: movs         r3, #0
0049c752: b            #0x49c756
0049c754: movs         r3, #1
0049c756: movs         r5, #0
0049c758: cbz          r3, #0x49c7d4
0049c75a: ldr          r0, [r6, #0x14]
0049c75c: add          r3, sp, #0x30
0049c75e: movs         r2, #0
0049c760: mov          r1, r6
0049c762: strd         r8, r7, [sp, #0x30]
0049c766: strd         sb, r4, [sp, #0x38]
0049c76a: str.w        sl, [sp, #0x40]
0049c76e: bl           #0x4d2ce0
0049c772: cbnz         r0, #0x49c7d4
0049c774: ldr          r3, [r6, #0x10]
0049c776: mov          r0, r3
0049c778: ldr          r3, [r3]
0049c77a: ldr          r3, [r3, #0x1c]
0049c77c: blx          r3
0049c77e: cbz          r0, #0x49c7d4
0049c780: movs         r3, #0
0049c782: str          r3, [sp, #8]
0049c784: ldr          r3, [r6, #4]
0049c786: movs         r5, #1
0049c788: mov          r0, r3
0049c78a: ldr          r3, [r3]
0049c78c: ldr          r3, [r3, #8]
0049c78e: blx          r3
0049c790: mov          r3, r0
0049c792: ldr          r3, [r3]
0049c794: add          r1, sp, #8
0049c796: ldr          r3, [r3, #0x48]
0049c798: blx          r3
0049c79a: mov          r4, r0
0049c79c: cbz          r4, #0x49c7c8
0049c79e: movw         r3, #0xfd40
0049c7a2: movt         r3, #0x57
0049c7a6: movw         r2, #0xfdac
0049c7aa: movt         r2, #0x57
0049c7ae: mvn          r1, #0
0049c7b2: str          r3, [sp]
0049c7b4: movw         r3, #0x107
0049c7b8: movs         r0, #0
0049c7ba: str          r4, [sp, #4]
0049c7bc: bl           #0x456f28
0049c7c0: mov          r0, r4
0049c7c2: add          sp, #0x44
0049c7c4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049c7c8: ldr          r1, [sp, #8]
0049c7ca: add.w        r0, r6, #0x24
0049c7ce: movs         r2, #0xec
0049c7d0: bl           #0x4010e0
0049c7d4: ldr          r3, [r6, #4]
0049c7d6: mov          r0, r3
0049c7d8: ldr          r3, [r3]
0049c7da: ldr          r3, [r3, #8]
0049c7dc: blx          r3
0049c7de: mov          r3, r0
0049c7e0: ldr          r3, [r3]
0049c7e2: ldr          r3, [r3, #8]
0049c7e4: blx          r3
0049c7e6: cmp          r0, #0
0049c7e8: beq          #0x49c8b4
0049c7ea: cmp          r5, #0
0049c7ec: bne          #0x49c8b6
0049c7ee: movs         r3, #0
0049c7f0: str          r3, [sp, #8]
0049c7f2: ldr          r3, [r6, #4]
0049c7f4: mov          r0, r3
0049c7f6: ldr          r3, [r3]
0049c7f8: ldr          r3, [r3, #8]
0049c7fa: blx          r3
0049c7fc: mov          r3, r0
0049c7fe: ldr          r3, [r3]
0049c800: add          r1, sp, #8
0049c802: ldr          r3, [r3, #0x48]
0049c804: blx          r3
0049c806: mov          r4, r0
0049c808: cbnz         r4, #0x49c88a
0049c80a: ldr          r1, [sp, #8]
0049c80c: add.w        r0, r6, #0x24
0049c810: movs         r2, #0xec
0049c812: bl           #0x4010e0
0049c816: ldrd         r3, r2, [r6, #0x24]
0049c81a: cmp          r2, r3
0049c81c: bne          #0x49c85c
0049c81e: ldr          r3, [r6, #0x10]
0049c820: add.w        r1, r6, #0x24
0049c824: mov          r0, r3
0049c826: ldr          r3, [r3]
0049c828: ldr          r3, [r3, #0xc]
0049c82a: blx          r3
0049c82c: mov          r4, r0
0049c82e: cmp          r4, #0
0049c830: beq          #0x49c8b6
0049c832: movw         r3, #0xfdc8
0049c836: movt         r3, #0x57
0049c83a: movw         r2, #0xfdac
0049c83e: movt         r2, #0x57
0049c842: mvn          r1, #0
0049c846: str          r3, [sp]
0049c848: movw         r3, #0x123
0049c84c: movs         r0, #0
0049c84e: str          r4, [sp, #4]
0049c850: bl           #0x456f28
0049c854: mov          r0, r4
0049c856: add          sp, #0x44
0049c858: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049c85c: movw         r3, #0xfe20
0049c860: movt         r3, #0x57
0049c864: movw         r2, #0xfdac
0049c868: movt         r2, #0x57
0049c86c: mvn          r4, #0x104
0049c870: str          r3, [sp]
0049c872: movw         r3, #0x12b
0049c876: mvn          r1, #0
0049c87a: movs         r0, #0
0049c87c: str          r4, [sp, #4]
0049c87e: bl           #0x456f28
0049c882: mov          r0, r4
0049c884: add          sp, #0x44
0049c886: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049c88a: movw         r3, #0xfd40
0049c88e: movt         r3, #0x57
0049c892: movw         r2, #0xfdac
0049c896: movt         r2, #0x57
0049c89a: mvn          r1, #0
0049c89e: str          r3, [sp]
0049c8a0: mov.w        r3, #0x132
0049c8a4: movs         r0, #0
0049c8a6: str          r4, [sp, #4]
0049c8a8: bl           #0x456f28
0049c8ac: mov          r0, r4
0049c8ae: add          sp, #0x44
0049c8b0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049c8b4: cbz          r5, #0x49c908
0049c8b6: ldr          r4, [r6, #0x10]
0049c8b8: movs         r3, #0
0049c8ba: strd         r3, r3, [sp, #0xc]
0049c8be: mov          r0, r4
0049c8c0: str          r3, [sp, #8]
0049c8c2: ldr          r4, [r4]
0049c8c4: add          r3, sp, #8
0049c8c6: add          r2, sp, #0xc
0049c8c8: ldr          r4, [r4, #0x20]
0049c8ca: add          r1, sp, #0x10
0049c8cc: blx          r4
0049c8ce: cbnz         r0, #0x49c908
0049c8d0: ldr          r3, [r6, #0x30]
0049c8d2: cmp          r3, #1
0049c8d4: beq          #0x49c8e2
0049c8d6: cmp          r3, #2
0049c8d8: beq          #0x49c8de
0049c8da: movs         r7, #2
0049c8dc: b            #0x49c8e4
0049c8de: movs         r7, #4
0049c8e0: b            #0x49c8e4
0049c8e2: movs         r7, #3
0049c8e4: cbz          r5, #0x49c8e8
0049c8e6: movs         r7, #1
0049c8e8: ldr          r4, [r6, #4]
0049c8ea: mov          r0, r4
0049c8ec: ldr          r4, [r4]
0049c8ee: ldr          r4, [r4, #8]
0049c8f0: blx          r4
0049c8f2: ldr.w        r4, [r6, #0xfc]
0049c8f6: mov          r5, r0
0049c8f8: ldrd         r3, r2, [sp, #8]
0049c8fc: str          r4, [sp]
0049c8fe: ldr          r4, [r5]
0049c900: ldr          r1, [sp, #0x10]
0049c902: str          r7, [sp, #4]
0049c904: ldr          r4, [r4, #0x2c]
0049c906: blx          r4
0049c908: ldr          r4, [r6, #0x10]
0049c90a: add.w        r0, r6, #0x24
0049c90e: str          r0, [sp]
0049c910: mov          r0, r4
0049c912: ldr          r4, [r4]
0049c914: ldr          r2, [sp, #0x14]
0049c916: mov          r3, sl
0049c918: ldr          r4, [r4, #0x10]
0049c91a: mov          r1, sb
0049c91c: blx          r4
0049c91e: ldr          r3, [sp, #0x18]
0049c920: strd         r8, r3, [sp, #0x20]
0049c924: ldr          r3, [sp, #0x68]
0049c926: str          r3, [sp, #0x28]
0049c928: ldr          r3, [r6, #4]
0049c92a: mov          r0, r3
0049c92c: ldr          r3, [r3]
0049c92e: ldr          r3, [r3, #8]
0049c930: blx          r3
0049c932: mov          r3, r0
0049c934: ldr          r3, [r3]
0049c936: ldr          r3, [r3, #8]
0049c938: blx          r3
0049c93a: strb.w       r0, [sp, #0x2c]
0049c93e: ldr          r0, [r6, #0x14]
0049c940: add          r3, sp, #0x20
0049c942: movs         r2, #1
0049c944: mov          r1, r6
0049c946: bl           #0x4d2ce0
0049c94a: add          sp, #0x44
0049c94c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
