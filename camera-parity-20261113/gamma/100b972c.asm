100b972c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100b9730: add.w        fp, sp, #0x1c
100b9734: bl           #0x10036108
100b9738: sub          sp, #0x30
100b973a: mov          r5, r0
100b973c: ldr          r3, [r5, #0xc]
100b973e: mov          r6, r1
100b9740: mov          r0, r3
100b9742: ldr          r3, [r3]
100b9744: ldr          r3, [r3, #4]
100b9746: blx          r3
100b9748: movw         r3, #0x7930
100b974c: movt         r3, #0x102d
100b9750: cbz          r0, #0x100b9764
100b9752: ldr          r1, [r0, #0x14]
100b9754: cbz          r1, #0x100b9764
100b9756: ldr          r4, [r1]
100b9758: ldr          r2, [r6]
100b975a: str          r3, [sp]
100b975c: ldr          r4, [r4, #0x28]
100b975e: ldr          r3, [r6, #4]
100b9760: mov          r0, r1
100b9762: blx          r4
100b9764: ldr          r3, [r5, #8]
100b9766: cmp          r3, #0
100b9768: beq.w        #0x100b9a7e
100b976c: ldr          r3, [r5, #0x18]
100b976e: cmp          r3, #0
100b9770: beq.w        #0x100b9a7e
100b9774: movs         r2, #0
100b9776: str          r2, [sp, #0x10]
100b9778: add.w        r0, r3, #0x14
100b977c: ldr          r3, [r3, #0x14]
100b977e: add          r2, sp, #0x10
100b9780: mov          r1, r6
100b9782: ldr          r3, [r3, #0xc]
100b9784: blx          r3
100b9786: cmp          r0, #0
100b9788: beq.w        #0x100b99f0
100b978c: ldr          r1, [sp, #0x10]
100b978e: cmp          r1, #0
100b9790: beq.w        #0x100b99f0
100b9794: ldr          r3, [r6, #0xc]
100b9796: movw         sl, #0x793c
100b979a: movt         sl, #0x102d
100b979e: mov.w        sb, #1
100b97a2: cmp          r3, #0
100b97a4: mov.w        r8, #0
100b97a8: beq          #0x100b9832
100b97aa: mov          r7, r6
100b97ac: cmp.w        sb, #1
100b97b0: bne          #0x100b9830
100b97b2: ldr          r3, [r7, #0x10]
100b97b4: cmp          r3, #4
100b97b6: beq          #0x100b9824
100b97b8: ldr          r3, [r5, #0xc]
100b97ba: mov.w        sb, #0
100b97be: cbz          r3, #0x100b9824
100b97c0: mov          r0, r3
100b97c2: ldr          r3, [r3]
100b97c4: ldr          r3, [r3, #4]
100b97c6: blx          r3
100b97c8: cbz          r0, #0x100b97f8
100b97ca: ldr          r3, [r5, #0xc]
100b97cc: mov          r0, r3
100b97ce: ldr          r3, [r3]
100b97d0: ldr          r3, [r3, #4]
100b97d2: blx          r3
100b97d4: ldr          r4, [r0, #4]
100b97d6: cbz          r4, #0x100b97f8
100b97d8: mov          r0, r4
100b97da: ldr          r4, [r4]
100b97dc: movw         r2, #0x76d0
100b97e0: movt         r2, #0x102d
100b97e4: movw         r1, #0x7950
100b97e8: movt         r1, #0x102d
100b97ec: ldr          r4, [r4, #0xc]
100b97ee: movw         r3, #0x275
100b97f2: str.w        sl, [sp]
100b97f6: blx          r4
100b97f8: ldr          r3, [r5, #0xc]
100b97fa: cbz          r3, #0x100b9824
100b97fc: mov          r0, r3
100b97fe: ldr          r3, [r3]
100b9800: ldr          r3, [r3, #4]
100b9802: blx          r3
100b9804: cbz          r0, #0x100b9824
100b9806: ldr          r3, [r5, #0xc]
100b9808: mov          r0, r3
100b980a: ldr          r3, [r3]
100b980c: ldr          r3, [r3, #4]
100b980e: blx          r3
100b9810: ldr          r3, [r0, #4]
100b9812: cbz          r3, #0x100b9824
100b9814: mov          r0, r3
100b9816: ldr          r3, [r3]
100b9818: movw         r1, #0x7960
100b981c: movt         r1, #0x102d
100b9820: ldr          r3, [r3, #0xc]
100b9822: blx          r3
100b9824: ldr          r3, [r6, #0xc]
100b9826: add.w        r8, r8, #1
100b982a: adds         r7, #0x84
100b982c: cmp          r8, r3
100b982e: blo          #0x100b97ac
100b9830: ldr          r1, [sp, #0x10]
100b9832: ldr          r3, [r5, #8]
100b9834: mov          r0, r3
100b9836: ldr          r3, [r3]
100b9838: ldr          r3, [r3, #0x28]
100b983a: blx          r3
100b983c: mov          r7, r0
100b983e: cbz          r7, #0x100b98b2
100b9840: movs         r3, #0
100b9842: add          r1, sp, #0x18
100b9844: strb.w       r3, [sp, #0x18]
100b9848: str.w        r3, [sp, #0x19]
100b984c: str.w        r3, [sp, #0x1d]
100b9850: str.w        r3, [sp, #0x21]
100b9854: str.w        r3, [sp, #0x25]
100b9858: strh.w       r3, [sp, #0x29]
100b985c: strb.w       r3, [sp, #0x2b]
100b9860: bl           #0x100b7898
100b9864: ldr          r3, [r5, #0xc]
100b9866: cbz          r3, #0x100b98a6
100b9868: mov          r0, r3
100b986a: ldr          r3, [r3]
100b986c: ldr          r3, [r3, #4]
100b986e: blx          r3
100b9870: cbz          r0, #0x100b98a6
100b9872: ldr          r3, [r5, #0xc]
100b9874: mov          r0, r3
100b9876: ldr          r3, [r3]
100b9878: ldr          r3, [r3, #4]
100b987a: blx          r3
100b987c: ldr          r4, [r0, #4]
100b987e: cbz          r4, #0x100b98a6
100b9880: mov          r0, r4
100b9882: ldr          r4, [r4]
100b9884: movw         r2, #0x76d0
100b9888: movt         r2, #0x102d
100b988c: movw         r1, #0x76e8
100b9890: movt         r1, #0x102d
100b9894: ldr          r4, [r4, #0xc]
100b9896: add          r3, sp, #0x18
100b9898: str          r3, [sp, #8]
100b989a: movw         r3, #0x27d
100b989e: str          r7, [sp, #4]
100b98a0: str.w        sl, [sp]
100b98a4: blx          r4
100b98a6: mov          r0, r7
100b98a8: add          sp, #0x30
100b98aa: bl           #0x10036120
100b98ae: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b98b2: ldr          r3, [sp, #0x10]
100b98b4: cbz          r3, #0x100b98d0
100b98b6: mov          r0, r3
100b98b8: ldr          r3, [r3]
100b98ba: movs         r1, #0
100b98bc: ldr          r3, [r3]
100b98be: blx          r3
100b98c0: ldr          r0, [sp, #0x10]
100b98c2: cbz          r0, #0x100b98d0
100b98c4: movw         r3, #0x6010
100b98c8: movt         r3, #0x1024
100b98cc: ldr          r3, [r3]
100b98ce: blx          r3
100b98d0: ldr          r0, [r5, #0x18]
100b98d2: movs         r3, #0
100b98d4: mov          r1, r6
100b98d6: str          r3, [sp, #0x10]
100b98d8: bl           #0x100bae70
100b98dc: ldr          r3, [r5, #0x10]
100b98de: cbz          r3, #0x100b98fa
100b98e0: mov          r0, r3
100b98e2: ldr          r3, [r3]
100b98e4: movs         r1, #0
100b98e6: ldr          r3, [r3]
100b98e8: blx          r3
100b98ea: ldr          r0, [r5, #0x10]
100b98ec: cbz          r0, #0x100b98fa
100b98ee: movw         r3, #0x6010
100b98f2: movt         r3, #0x1024
100b98f6: ldr          r3, [r3]
100b98f8: blx          r3
100b98fa: movs         r3, #0
100b98fc: str          r3, [r5, #0x10]
100b98fe: ldr          r3, [r5, #8]
100b9900: mov          r0, r3
100b9902: ldr          r3, [r3]
100b9904: ldr          r3, [r3, #0x38]
100b9906: blx          r3
100b9908: mov          r3, r0
100b990a: cmp          r3, #0
100b990c: beq          #0x100b9990
100b990e: ldr          r3, [r3]
100b9910: ldr          r3, [r3, #4]
100b9912: blx          r3
100b9914: mov          r7, r0
100b9916: cbz          r7, #0x100b9990
100b9918: movs         r3, #0
100b991a: add          r1, sp, #0x18
100b991c: strb.w       r3, [sp, #0x18]
100b9920: str.w        r3, [sp, #0x19]
100b9924: str.w        r3, [sp, #0x1d]
100b9928: str.w        r3, [sp, #0x21]
100b992c: str.w        r3, [sp, #0x25]
100b9930: strh.w       r3, [sp, #0x29]
100b9934: strb.w       r3, [sp, #0x2b]
100b9938: bl           #0x100b7898
100b993c: ldr          r3, [r5, #0xc]
100b993e: cmp          r3, #0
100b9940: beq          #0x100b98a6
100b9942: mov          r0, r3
100b9944: ldr          r3, [r3]
100b9946: ldr          r3, [r3, #4]
100b9948: blx          r3
100b994a: cmp          r0, #0
100b994c: beq          #0x100b98a6
100b994e: ldr          r3, [r5, #0xc]
100b9950: mov          r0, r3
100b9952: ldr          r3, [r3]
100b9954: ldr          r3, [r3, #4]
100b9956: blx          r3
100b9958: ldr          r4, [r0, #4]
100b995a: cmp          r4, #0
100b995c: beq          #0x100b98a6
100b995e: mov          r0, r4
100b9960: ldr          r4, [r4]
100b9962: movw         r2, #0x76d0
100b9966: movt         r2, #0x102d
100b996a: movw         r1, #0x76e8
100b996e: movt         r1, #0x102d
100b9972: ldr          r4, [r4, #0xc]
100b9974: add          r3, sp, #0x18
100b9976: str          r3, [sp, #8]
100b9978: movw         r3, #0x28b
100b997c: str          r7, [sp, #4]
100b997e: str.w        sl, [sp]
100b9982: blx          r4
100b9984: mov          r0, r7
100b9986: add          sp, #0x30
100b9988: bl           #0x10036120
100b998c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b9990: ldr          r3, [r5, #0xc]
100b9992: mov          r0, r3
100b9994: ldr          r3, [r3]
100b9996: ldr          r3, [r3, #4]
100b9998: blx          r3
100b999a: cbz          r0, #0x100b99b6
100b999c: ldr          r1, [r0, #0x14]
100b999e: cbz          r1, #0x100b99b6
100b99a0: movw         r3, #0x7930
100b99a4: movt         r3, #0x102d
100b99a8: mov          r0, r1
100b99aa: ldr          r1, [r1]
100b99ac: ldr          r2, [r6]
100b99ae: str          r3, [sp]
100b99b0: ldr          r3, [r6, #4]
100b99b2: ldr          r1, [r1, #0x2c]
100b99b4: blx          r1
100b99b6: ldr          r3, [r5, #0xc]
100b99b8: mov          r0, r3
100b99ba: ldr          r3, [r3]
100b99bc: ldr          r3, [r3, #4]
100b99be: blx          r3
100b99c0: mov          r4, r0
100b99c2: cbz          r4, #0x100b99e4
100b99c4: ldr          r1, [r4, #0x14]
100b99c6: cbz          r1, #0x100b99d4
100b99c8: mov          r0, r1
100b99ca: ldr          r1, [r1]
100b99cc: ldrd         r2, r3, [r6]
100b99d0: ldr          r1, [r1, #0x24]
100b99d2: blx          r1
100b99d4: ldr          r1, [r4, #8]
100b99d6: cbz          r1, #0x100b99e4
100b99d8: mov          r0, r1
100b99da: ldr          r1, [r1]
100b99dc: ldrd         r2, r3, [r6]
100b99e0: ldr          r1, [r1, #0x10]
100b99e2: blx          r1
100b99e4: movs         r0, #0
100b99e6: add          sp, #0x30
100b99e8: bl           #0x10036120
100b99ec: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b99f0: movs         r3, #0
100b99f2: strb.w       r3, [sp, #0x18]
100b99f6: str.w        r3, [sp, #0x19]
100b99fa: str.w        r3, [sp, #0x1d]
100b99fe: str.w        r3, [sp, #0x21]
100b9a02: str.w        r3, [sp, #0x25]
100b9a06: strh.w       r3, [sp, #0x29]
100b9a0a: strb.w       r3, [sp, #0x2b]
100b9a0e: movw         r3, #0x60d4
100b9a12: movt         r3, #0x1024
100b9a16: movw         r2, #0x7694
100b9a1a: movt         r2, #0x102d
100b9a1e: movs         r1, #0x14
100b9a20: ldr          r3, [r3]
100b9a22: add          r0, sp, #0x18
100b9a24: blx          r3
100b9a26: ldr          r3, [r5, #0xc]
100b9a28: mvn          r6, #0x106
100b9a2c: cbz          r3, #0x100b9a72
100b9a2e: mov          r0, r3
100b9a30: ldr          r3, [r3]
100b9a32: ldr          r3, [r3, #4]
100b9a34: blx          r3
100b9a36: cbz          r0, #0x100b9a72
100b9a38: ldr          r3, [r5, #0xc]
100b9a3a: mov          r0, r3
100b9a3c: ldr          r3, [r3]
100b9a3e: ldr          r3, [r3, #4]
100b9a40: blx          r3
100b9a42: ldr          r4, [r0, #4]
100b9a44: cbz          r4, #0x100b9a72
100b9a46: add          r3, sp, #0x18
100b9a48: mov          r0, r4
100b9a4a: ldr          r4, [r4]
100b9a4c: str          r3, [sp, #8]
100b9a4e: movw         r3, #0x793c
100b9a52: movt         r3, #0x102d
100b9a56: movw         r2, #0x76d0
100b9a5a: movt         r2, #0x102d
100b9a5e: movw         r1, #0x76e8
100b9a62: movt         r1, #0x102d
100b9a66: ldr          r4, [r4, #0xc]
100b9a68: str          r3, [sp]
100b9a6a: movw         r3, #0x26a
100b9a6e: str          r6, [sp, #4]
100b9a70: blx          r4
100b9a72: mov          r0, r6
100b9a74: add          sp, #0x30
100b9a76: bl           #0x10036120
100b9a7a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b9a7e: movs         r3, #0
100b9a80: strb.w       r3, [sp, #0x18]
100b9a84: str.w        r3, [sp, #0x19]
100b9a88: str.w        r3, [sp, #0x1d]
100b9a8c: str.w        r3, [sp, #0x21]
100b9a90: str.w        r3, [sp, #0x25]
100b9a94: strh.w       r3, [sp, #0x29]
100b9a98: strb.w       r3, [sp, #0x2b]
100b9a9c: movw         r3, #0x60d4
100b9aa0: movt         r3, #0x1024
100b9aa4: movw         r2, #0x7650
100b9aa8: movt         r2, #0x102d
100b9aac: movs         r1, #0x14
100b9aae: ldr          r3, [r3]
100b9ab0: add          r0, sp, #0x18
100b9ab2: blx          r3
100b9ab4: ldr          r3, [r5, #0xc]
100b9ab6: ldr          r6, [pc, #0x54] ; 0xfffffefe
100b9ab8: cbz          r3, #0x100b9afe
100b9aba: mov          r0, r3
100b9abc: ldr          r3, [r3]
100b9abe: ldr          r3, [r3, #4]
100b9ac0: blx          r3
100b9ac2: cbz          r0, #0x100b9afe
100b9ac4: ldr          r3, [r5, #0xc]
100b9ac6: mov          r0, r3
100b9ac8: ldr          r3, [r3]
100b9aca: ldr          r3, [r3, #4]
100b9acc: blx          r3
100b9ace: ldr          r4, [r0, #4]
100b9ad0: cbz          r4, #0x100b9afe
100b9ad2: add          r3, sp, #0x18
100b9ad4: mov          r0, r4
100b9ad6: ldr          r4, [r4]
100b9ad8: str          r3, [sp, #8]
100b9ada: movw         r3, #0x793c
100b9ade: movt         r3, #0x102d
100b9ae2: movw         r2, #0x76d0
100b9ae6: movt         r2, #0x102d
100b9aea: movw         r1, #0x76e8
100b9aee: movt         r1, #0x102d
100b9af2: ldr          r4, [r4, #0xc]
100b9af4: str          r3, [sp]
100b9af6: movw         r3, #0x263
100b9afa: str          r6, [sp, #4]
100b9afc: blx          r4
100b9afe: mov          r0, r6
100b9b00: add          sp, #0x30
100b9b02: bl           #0x10036120
100b9b06: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
