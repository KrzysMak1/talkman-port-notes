0051b5d0: push.w   {r4, r5, r6, r7, r8, sb, fp, lr}
0051b5d4: add.w    fp, sp, #0x18
0051b5d8: sub      sp, #0x20
0051b5da: mov      r6, r0
0051b5dc: ldr      r4, [r6, #4]
0051b5de: add      r3, sp, #0x18
0051b5e0: str      r3, [sp, #0x14]
0051b5e2: add.w    r3, r4, #0x9c
0051b5e6: vldr     s0, [pc, #0xa0]
0051b5ea: str      r3, [sp, #0x10]
0051b5ec: add.w    r3, r4, #0x3d
0051b5f0: str      r3, [sp, #0xc]
0051b5f2: add.w    r3, r4, #0x3c
0051b5f6: str      r3, [sp, #8]
0051b5f8: mov      r8, r1
0051b5fa: vstr     s0, [sp, #0x18]
0051b5fe: str      r1, [sp]
0051b600: ldr      r1, [r4, #0x7c]
0051b602: add.w    r3, r4, #0xc
0051b606: add.w    r0, r4, #0x84
0051b60a: ldr.w    r4, [r4, #0x84]
0051b60e: str      r3, [sp, #4]
0051b610: movs     r3, #0
0051b612: ldr      r4, [r4, #4]
0051b614: mov      r7, r2
0051b616: blx      r4
0051b618: ldr      r3, [r6, #4]
0051b61a: mov      r5, r0
0051b61c: mov.w    sb, #1
0051b620: strb.w   sb, [r3, #4]
0051b624: cbnz     r5, #0x51b66a
0051b626: ldr      r4, [r6, #4]
0051b628: ldr      r3, [pc, #0x58] ; =00021104 
0051b62a: ldr      r1, [r4, #0x7c]
0051b62c: ldr      r2, [r1, #0x20]
0051b62e: ldrb     r3, [r2, r3]
0051b630: cbz      r3, #0x51b66a
0051b632: add      r3, sp, #0x18
0051b634: str      r3, [sp, #0x14]
0051b636: add.w    r3, r4, #0x9c
0051b63a: str      r3, [sp, #0x10]
0051b63c: add.w    r3, r4, #0x79
0051b640: str      r3, [sp, #0xc]
0051b642: add.w    r3, r4, #0x78
0051b646: str      r3, [sp, #8]
0051b648: add.w    r3, r4, #0x48
0051b64c: add.w    r0, r4, #0x84
0051b650: ldr.w    r4, [r4, #0x84]
0051b654: str      r3, [sp, #4]
0051b656: movs     r3, #1
0051b658: ldr      r4, [r4, #4]
0051b65a: mov      r2, r7
0051b65c: str.w    r8, [sp]
0051b660: blx      r4
0051b662: ldr      r3, [r6, #4]
0051b664: mov      r5, r0
0051b666: strb.w   sb, [r3, #0x40]
0051b66a: ldr      r1, [pc, #0x14] ; =0058b0d0 'Bayer Focus stats updated values.'
0051b66c: ldr      r0, [pc, #0xc] ; =005ee8c8 .rdata:005ee8c8
0051b66e: bl       #0x426700
0051b672: mov      r0, r5
0051b674: add      sp, #0x20
0051b676: pop.w    {r4, r5, r6, r7, r8, sb, fp, pc}
0051b67a: trap     
