0002a610: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0002a614: sub          sp, #0x24
0002a616: movw         r7, #0xdeec
0002a61a: mov          fp, r1
0002a61c: movt         r7, #0x1e
0002a620: ldr          r1, [pc, #0xe0]
0002a622: mov          sl, r2
0002a624: ldr          r2, [pc, #0xe0]
0002a626: ldr.w        r3, [fp, r7]
0002a62a: add          r1, pc
0002a62c: add          r2, pc
0002a62e: mov          sb, r0
0002a630: movs         r0, #2
0002a632: blx          #0x6e58
0002a636: ldr.w        r0, [fp, r7]
0002a63a: cmp          r0, #0
0002a63c: beq          #0x2a6e6
0002a63e: mov          r0, fp
0002a640: add.w        r8, fp, r7
0002a644: bl           #0x2ab8c
0002a648: movw         r0, #0xdef8
0002a64c: mov          r2, sb
0002a64e: movt         r0, #0x1e
0002a652: ldm          r2!, {r3, r4, r5, r6, r7}
0002a654: add          r0, fp
0002a656: stm          r0!, {r3, r4, r5, r6, r7}
0002a658: ldm          r2!, {r3, r4, r5, r6, r7}
0002a65a: stm          r0!, {r3, r4, r5, r6, r7}
0002a65c: ldm.w        r2, {r3, r4, r5, r6, r7}
0002a660: movw         r2, #0xdda8
0002a664: movt         r2, #0x1e
0002a668: stm          r0!, {r3, r4, r5, r6, r7}
0002a66a: movs         r0, #0
0002a66c: str.w        r0, [sb]
0002a670: movw         r0, #0xde10
0002a674: ldr          r5, [pc, #0x98]
0002a676: movt         r0, #0x1e
0002a67a: ldr          r1, [pc, #0x90]
0002a67c: ldr.w        r2, [fp, r2]
0002a680: add          r5, pc
0002a682: ldr.w        r3, [r8]
0002a686: ldr.w        r0, [fp, r0]
0002a68a: add          r1, pc
0002a68c: strd         r0, r2, [sp]
0002a690: movs         r0, #2
0002a692: mov          r2, r5
0002a694: blx          #0x6e58
0002a698: addw         r0, sl, #0xca4
0002a69c: add.w        r1, sl, #0xca0
0002a6a0: ldr.w        r2, [sl, #0xcc4]
0002a6a4: vldr         s2, [r0]
0002a6a8: addw         r0, sl, #0xca8
0002a6ac: vldr         s0, [r1]
0002a6b0: vldr         s4, [r0]
0002a6b4: vcvt.f64.f32 d16, s2
0002a6b8: ldr          r1, [pc, #0x58]
0002a6ba: ldr.w        r0, [sl, #0xcbc]
0002a6be: add          r1, pc
0002a6c0: strd         r0, r2, [sp, #0x18]
0002a6c4: movs         r0, #2
0002a6c6: mov          r2, r5
0002a6c8: vcvt.f64.f32 d18, s4
0002a6cc: vcvt.f64.f32 d17, s0
0002a6d0: vstr         d18, [sp, #0x10]
0002a6d4: vstr         d16, [sp, #8]
0002a6d8: vstr         d17, [sp]
0002a6dc: blx          #0x6e58
0002a6e0: add          sp, #0x24
0002a6e2: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0002a6e6: ldr          r1, [pc, #0x30]
0002a6e8: movw         r0, #0xb81
0002a6ec: ldr          r2, [pc, #0x2c]
0002a6ee: ldr          r3, [pc, #0x30]
0002a6f0: add          r1, pc
0002a6f2: add          r2, pc
0002a6f4: str          r0, [sp]
0002a6f6: add          r3, pc
0002a6f8: movs         r0, #6
0002a6fa: blx          #0x6d98
0002a6fe: add          sp, #0x24
0002a700: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0002a704: asrs         r5, r1, #0x19
0002a706: movs         r1, r0
0002a708: subs         r7, r1, r5
0002a70a: movs         r1, r0
0002a70c: subs         r1, r5, r4
0002a70e: movs         r1, r0
0002a710: subs         r3, r7, r3
0002a712: movs         r1, r0
0002a714: subs         r5, r3, r4
0002a716: movs         r1, r0
0002a718: strb         r4, [r1, r7]
0002a71a: movs         r0, r0
0002a71c: subs         r5, r2, r2
0002a71e: movs         r1, r0
0002a720: subs         r5, r0, r2
0002a722: movs         r1, r0