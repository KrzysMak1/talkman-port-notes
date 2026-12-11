004a98f0: push.w   {r4, r5, r6, r7, r8, fp, lr}
004a98f4: add.w    fp, sp, #0x14
004a98f8: sub      sp, #0x1c
004a98fa: mov      r6, r0
004a98fc: ldr      r5, [r6, #0x34]
004a98fe: movs     r4, #0
004a9900: cmp      r5, #0
004a9902: beq.w    #0x4a9ae4
004a9906: movw     r3, #0xab38
004a990a: movt     r3, #0x4b ; =004bab38 PAGE:004bab38
004a990e: movw     r1, #0xa602
004a9912: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a9916: strb.w   r4, [r0, #0x1f0]
004a991a: movs     r2, #0
004a991c: movs     r0, #3
004a991e: mov      r8, r4
004a9920: bl       #0x42b974
004a9924: ldrd     r2, r3, [r5, #0x168]
004a9928: orrs     r3, r2
004a992a: bne      #0x4a9954
004a992c: ldr.w    r3, [r6, #0x1d0]
004a9930: mov      r0, r6
004a9932: cbz      r3, #0x4a9940
004a9934: bl       #0x4a9e78
004a9938: mov      r0, r4
004a993a: add      sp, #0x1c
004a993c: pop.w    {r4, r5, r6, r7, r8, fp, pc}
004a9940: ldr      r3, [r6]
004a9942: ldr.w    r1, [r5, #0x84]
004a9946: ldr.w    r3, [r3, #0x80]
004a994a: blx      r3
004a994c: mov      r0, r4
004a994e: add      sp, #0x1c
004a9950: pop.w    {r4, r5, r6, r7, r8, fp, pc}
004a9954: addw     r0, r6, #0x958
004a9958: bl       #0x4286b8
004a995c: movw     r1, #0xa602
004a9960: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a9964: cmp      r0, #1
004a9966: bne.w    #0x4a9a74
004a996a: movw     r3, #0xabb0
004a996e: movt     r3, #0x4b ; =004babb0 PAGE:004babb0
004a9972: movs     r2, #0
004a9974: movs     r0, #3
004a9976: bl       #0x42b974
004a997a: addw     r0, r6, #0x754
004a997e: bl       #0x402300
004a9982: cbz      r0, #0x4a9992
004a9984: ldr.w    r3, [r6, #0x754]
004a9988: addw     r0, r6, #0x754
004a998c: ldr      r3, [r3, #4]
004a998e: blx      r3
004a9990: b        #0x4a999a
004a9992: addw     r0, r6, #0x958
004a9996: bl       #0x42980c
004a999a: mov      r4, r0
004a999c: cmp      r4, #0
004a999e: blt.w    #0x4a9ae4
004a99a2: movs     r3, #0
004a99a4: str      r3, [sp, #0x10]
004a99a6: ldr      r3, [r6, #0xc]
004a99a8: add      r1, sp, #0x10
004a99aa: add.w    r0, r3, #0x34
004a99ae: ldr      r3, [r3, #0x34]
004a99b0: ldr      r3, [r3, #0x78]
004a99b2: blx      r3
004a99b4: ldr      r3, [sp, #0x10]
004a99b6: cbnz     r3, #0x4a99d6
004a99b8: movw     r3, #0xac18
004a99bc: movt     r3, #0x4b ; =004bac18 PAGE:004bac18
004a99c0: movw     r1, #0xa602
004a99c4: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a99c8: movs     r2, #0
004a99ca: movs     r0, #0
004a99cc: bl       #0x42b974
004a99d0: ldr.w    r3, [r5, #0x84]
004a99d4: str      r3, [sp, #0x10]
004a99d6: str      r3, [sp, #4]
004a99d8: ldr.w    r3, [r5, #0x80]
004a99dc: movw     r1, #0xa602
004a99e0: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a99e4: movs     r2, #0
004a99e6: str      r3, [sp]
004a99e8: movw     r3, #0xac90
004a99ec: movt     r3, #0x4b ; =004bac90 PAGE:004bac90
004a99f0: movs     r0, #3
004a99f2: bl       #0x42b974
004a99f6: add.w    r0, r6, #0x778
004a99fa: bl       #0x427f00
004a99fe: cmp      r0, #1
004a9a00: bne      #0x4a9a0c
004a9a02: add.w    r0, r6, #0x778
004a9a06: bl       #0x428060
004a9a0a: cbz      r0, #0x4a9a14
004a9a0c: ldr      r0, [r6, #0x34]
004a9a0e: bl       #0x4b3044
004a9a12: cbz      r0, #0x4a9a48
004a9a14: ldr      r3, [r6]
004a9a16: ldr      r1, [sp, #0x10]
004a9a18: mov      r0, r6
004a9a1a: ldr.w    r3, [r3, #0x80]
004a9a1e: blx      r3
004a9a20: mov      r4, r0
004a9a22: cmp      r4, #0
004a9a24: bge      #0x4a9ae4
004a9a26: movw     r3, #0xad00
004a9a2a: movt     r3, #0x4b ; =004bad00 PAGE:004bad00
004a9a2e: movw     r1, #0xa602
004a9a32: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a9a36: movs     r2, #0
004a9a38: movs     r0, #0
004a9a3a: str      r4, [sp]
004a9a3c: bl       #0x42b974
004a9a40: mov      r0, r4
004a9a42: add      sp, #0x1c
004a9a44: pop.w    {r4, r5, r6, r7, r8, fp, pc}
004a9a48: add.w    r0, r6, #0x778
004a9a4c: bl       #0x428060
004a9a50: movw     r3, #0xad50
004a9a54: movt     r3, #0x4b ; =004bad50 '{CCaptureFilter::StartStillAfterFlashCompleted} *** ERROR *** : Multipass is in invalid state (%u)! ==> STATUS_INVALID_D'
004a9a58: movw     r1, #0xa602
004a9a5c: movt     r1, #0x4b ; =004ba602 PAGE:004ba602
004a9a60: str      r0, [sp]
004a9a62: movs     r2, #0
004a9a64: movs     r0, #0
004a9a66: bl       #0x42b974
004a9a6a: ldr      r4, [pc, #0x80] ; =c0000184 
004a9a6c: mov      r0, r4
004a9a6e: add      sp, #0x1c
004a9a70: pop.w    {r4, r5, r6, r7, r8, fp, pc}
004a9a74: movw     r3, #0xadd8
004a9a78: movt     r3, #0x4b ; =004badd8 PAGE:004badd8
004a9a7c: movs     r2, #0
004a9a7e: movs     r0, #3
004a9a80: bl       #0x42b974
004a9a84: add      r0, sp, #0x10
004a9a86: mvn      r7, #1
004a9a8a: bl       #0x42c364
004a9a8e: ldr.w    r1, [r6, #0x90]
004a9a92: ldr      r3, [r1, #4]
004a9a94: cbz      r3, #0x4a9a9a
004a9a96: ldr      r2, [r3, #0x20]
004a9a98: b        #0x4a9a9c
004a9a9a: movs     r2, #0
004a9a9c: ldr      r3, [r1, #4]
004a9a9e: cbnz     r3, #0x4a9aa4
004a9aa0: movs     r3, #0
004a9aa2: b        #0x4a9aa6
004a9aa4: ldr      r3, [r3, #4]
004a9aa6: cbz      r2, #0x4a9aae
004a9aa8: cbz      r3, #0x4a9aae
004a9aaa: mul      r7, r3, r2
