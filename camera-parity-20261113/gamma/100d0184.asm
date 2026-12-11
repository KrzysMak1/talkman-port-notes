100d0184: push.w       {r4, r5, r6, r7, r8, fp, lr}
100d0188: add.w        fp, sp, #0x14
100d018c: bl           #0x10036108
100d0190: sub          sp, #0x28
100d0192: mov          r6, r0
100d0194: ldr          r5, [r6, #0x54]
100d0196: mov          r7, r3
100d0198: mov          r8, r2
100d019a: mov          lr, r1
100d019c: cbz          r5, #0x100d0218
100d019e: ldrb.w       r4, [r5, #0x3e9]
100d01a2: cbz          r4, #0x100d0218
100d01a4: ldrb.w       r4, [r5, #0x3ea]
100d01a8: cbz          r4, #0x100d0218
100d01aa: ldr.w        r4, [r5, #0x3ec]
100d01ae: cbz          r4, #0x100d0218
100d01b0: ldr.w        r4, [r5, #0x3f0]
100d01b4: cbz          r4, #0x100d0218
100d01b6: ldr.w        r3, [r5, #0x3f4]
100d01ba: cbz          r3, #0x100d0218
100d01bc: movs         r3, #0x28
100d01be: strb         r3, [r7]
100d01c0: ldr          r2, [r6, #0x54]
100d01c2: movs         r0, #0
100d01c4: ldrb.w       r3, [r2, #0x3e9]
100d01c8: cbz          r3, #0x100d020e
100d01ca: ldrb.w       r1, [r2, #0x3ea]
100d01ce: cbz          r1, #0x100d020e
100d01d0: ldr.w        r4, [r2, #0x3ec]
100d01d4: cbz          r4, #0x100d020e
100d01d6: ldr.w        r5, [r2, #0x3f0]
100d01da: cbz          r5, #0x100d020e
100d01dc: ldr.w        r2, [r2, #0x3f4]
100d01e0: cbz          r2, #0x100d020e
100d01e2: cmp.w        lr, #0
100d01e6: beq          #0x100d020c
100d01e8: str          r1, [sp]
100d01ea: mov.w        r1, #0x3e8
100d01ee: mul          r1, r8, r1
100d01f2: mov          r0, lr
100d01f4: sub.w        r1, r1, #0x1f4
100d01f8: str          r7, [sp, #0xc]
100d01fa: str          r5, [sp, #8]
100d01fc: str          r4, [sp, #4]
100d01fe: bl           #0x100ecdfc
100d0202: add          sp, #0x28
100d0204: bl           #0x10036120
100d0208: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100d020c: ldr          r0, [pc, #0x98] ; 0xfffffefa
100d020e: add          sp, #0x28
100d0210: bl           #0x10036120
100d0214: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100d0218: movs         r3, #0
100d021a: strb.w       r3, [sp, #0x10]
100d021e: str.w        r3, [sp, #0x11]
100d0222: str.w        r3, [sp, #0x15]
100d0226: str.w        r3, [sp, #0x19]
100d022a: str.w        r3, [sp, #0x1d]
100d022e: strh.w       r3, [sp, #0x21]
100d0232: strb.w       r3, [sp, #0x23]
100d0236: movw         r3, #0x60d4
100d023a: movt         r3, #0x1024
100d023e: movw         r2, #0x7694
100d0242: movt         r2, #0x102d
100d0246: movs         r1, #0x14
100d0248: ldr          r3, [r3]
100d024a: add          r0, sp, #0x10
100d024c: blx          r3
100d024e: ldr          r3, [r6, #4]
100d0250: mvn          r5, #0x106
100d0254: cbz          r3, #0x100d029a
100d0256: mov          r0, r3
100d0258: ldr          r3, [r3]
100d025a: ldr          r3, [r3, #4]
100d025c: blx          r3
100d025e: cbz          r0, #0x100d029a
100d0260: ldr          r3, [r6, #4]
100d0262: mov          r0, r3
100d0264: ldr          r3, [r3]
100d0266: ldr          r3, [r3, #4]
100d0268: blx          r3
100d026a: ldr          r4, [r0, #4]
100d026c: cbz          r4, #0x100d029a
100d026e: add          r3, sp, #0x10
100d0270: mov          r0, r4
100d0272: ldr          r4, [r4]
100d0274: str          r3, [sp, #8]
100d0276: movw         r3, #0x9630
100d027a: movt         r3, #0x102d
100d027e: movw         r2, #0x9460
100d0282: movt         r2, #0x102d
100d0286: movw         r1, #0x76e8
100d028a: movt         r1, #0x102d
100d028e: ldr          r4, [r4, #0xc]
100d0290: str          r3, [sp]
100d0292: movw         r3, #0x419
100d0296: str          r5, [sp, #4]
100d0298: blx          r4
100d029a: mov          r0, r5
100d029c: add          sp, #0x28
100d029e: bl           #0x10036120
100d02a2: pop.w        {r4, r5, r6, r7, r8, fp, pc}
