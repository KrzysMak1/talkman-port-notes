0052d7a4: push.w       {r4, r5, r6, r7, r8, fp, lr}
0052d7a8: add.w        fp, sp, #0x14
0052d7ac: sub          sp, #0x1c
0052d7ae: mov          r6, r1
0052d7b0: movs         r5, #0
0052d7b2: mov          r7, r0
0052d7b4: cbnz         r6, #0x52d7ba
0052d7b6: movs         r5, #0x14
0052d7b8: b            #0x52d87e
0052d7ba: ldr.w        r8, [pc, #0xec]
0052d7be: ldrb.w       r3, [r8]
0052d7c2: cbz          r3, #0x52d7e6
0052d7c4: ldr          r4, [r6]
0052d7c6: ldrb.w       r3, [r8, #0x128]
0052d7ca: ldr          r1, [pc, #0xbc]
0052d7cc: ldr          r4, [r4, #4]
0052d7ce: movs         r2, #1
0052d7d0: mov          r0, r6
0052d7d2: blx          r4
0052d7d4: ldr          r3, [r6]
0052d7d6: ldr          r1, [pc, #0xb0]
0052d7d8: movs         r2, #1
0052d7da: ldr          r3, [r3, #0xc]
0052d7dc: mov          r0, r6
0052d7de: blx          r3
0052d7e0: add.w        r1, r8, #0x12c
0052d7e4: b            #0x52d874
0052d7e6: ldr          r4, [r7]
0052d7e8: movs         r3, #0
0052d7ea: strd         r3, r3, [sp, #0x10]
0052d7ee: str          r3, [sp, #0x18]
0052d7f0: ldr          r4, [r4]
0052d7f2: mov          r3, r2
0052d7f4: ldr          r2, [pc, #0xac]
0052d7f6: add          r1, sp, #0x10
0052d7f8: mov          r0, r7
0052d7fa: blx          r4
0052d7fc: cbnz         r0, #0x52d87e
0052d7fe: ldr          r3, [r7]
0052d800: add          r1, sp, #0x10
0052d802: mov          r0, r7
0052d804: ldr          r3, [r3, #4]
0052d806: blx          r3
0052d808: ldr          r4, [r6]
0052d80a: ldr          r1, [pc, #0x7c]
0052d80c: mov          r8, r0
0052d80e: ldr          r4, [r4, #4]
0052d810: mov          r3, r0
0052d812: movs         r2, #1
0052d814: mov          r0, r6
0052d816: blx          r4
0052d818: mov          r5, r0
0052d81a: cbnz         r5, #0x52d87e
0052d81c: cmp.w        r8, #0
0052d820: beq          #0x52d87e
0052d822: ldr          r3, [r7]
0052d824: add          r1, sp, #0x10
0052d826: mov          r0, r7
0052d828: ldr          r3, [r3, #8]
0052d82a: blx          r3
0052d82c: ldr          r1, [pc, #0x70]
0052d82e: mov          r4, r0
0052d830: ldr          r0, [pc, #0x68]
0052d832: mov          r2, r4
0052d834: bl           #0x426700
0052d838: cbz          r4, #0x52d87e
0052d83a: movs         r3, #0
0052d83c: str          r3, [sp, #8]
0052d83e: add          r3, sp, #8
0052d840: ldr          r4, [r7]
0052d842: str          r3, [sp, #4]
0052d844: movw         r3, #0xdd4
0052d848: ldr          r2, [pc, #0x4c]
0052d84a: ldr          r4, [r4, #0xc]
0052d84c: str          r3, [sp]
0052d84e: ldr          r3, [pc, #0x44]
0052d850: add          r1, sp, #0x10
0052d852: mov          r0, r7
0052d854: blx          r4
0052d856: cbz          r0, #0x52d864
0052d858: ldr          r1, [pc, #0x34]
0052d85a: ldr          r0, [pc, #0x30]
0052d85c: bl           #0x426700
0052d860: movs         r5, #1
0052d862: b            #0x52d87e
0052d864: ldr          r3, [r6]
0052d866: ldr          r1, [pc, #0x20]
0052d868: ldr          r4, [sp, #8]
0052d86a: ldr          r3, [r3, #0xc]
0052d86c: movs         r2, #1
0052d86e: mov          r0, r6
0052d870: blx          r3
0052d872: mov          r1, r4
0052d874: ldr          r3, [r6]
0052d876: mov          r0, r6
0052d878: ldr          r3, [r3, #0x14]
0052d87a: blx          r3
0052d87c: mov          r5, r0
0052d87e: mov          r0, r5
0052d880: add          sp, #0x1c
0052d882: pop.w        {r4, r5, r6, r7, r8, fp, pc}
