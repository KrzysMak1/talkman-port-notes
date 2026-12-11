0052c6e4: push.w       {r4, r5, r6, r7, r8, fp, lr}
0052c6e8: add.w        fp, sp, #0x14
0052c6ec: sub          sp, #0x14
0052c6ee: ldr          r7, [r0, #4]
0052c6f0: movs         r3, #0
0052c6f2: str          r3, [sp, #8]
0052c6f4: movw         r3, #0x1610
0052c6f8: movs         r2, #1
0052c6fa: strb         r2, [r7, r3]
0052c6fc: adds         r3, r3, #4
0052c6fe: movs         r2, #6
0052c700: ldr.w        r1, [r7, #0xd90]
0052c704: str          r2, [r7, r3]
0052c706: movs         r3, #0
0052c708: mov          r8, r0
0052c70a: add          r0, sp, #8
0052c70c: str.w        r3, [r7, #0xd98]
0052c710: str.w        r3, [r7, #0xe48]
0052c714: bl           #0x43c27c
0052c718: mov          r6, r0
0052c71a: cbnz         r6, #0x52c774
0052c71c: ldr          r3, [sp, #8]
0052c71e: cbz          r3, #0x52c774
0052c720: movs         r2, #0
0052c722: str          r2, [sp, #0xc]
0052c724: mov          r0, r3
0052c726: ldr          r3, [r3]
0052c728: add          r1, sp, #0xc
0052c72a: ldr          r3, [r3, #4]
0052c72c: blx          r3
0052c72e: mov          r6, r0
0052c730: cbnz         r6, #0x52c774
0052c732: ldr          r3, [sp, #8]
0052c734: cbz          r3, #0x52c774
0052c736: movw         r3, #0x3598
0052c73a: add          r3, r7
0052c73c: ldr          r1, [sp, #0xc]
0052c73e: str          r3, [sp]
0052c740: movw         r3, #0x2f98
0052c744: movw         r5, #0x2998
0052c748: add          r3, r7
0052c74a: adds         r2, r7, r5
0052c74c: mov          r0, r7
0052c74e: bl           #0x52c3d8
0052c752: movw         r4, #0x2398
0052c756: mov.w        r3, #0x600
0052c75a: mov          r6, r0
0052c75c: mov.w        r1, r3
0052c760: adds         r0, r7, r4
0052c762: adds         r2, r7, r5
0052c764: bl           #0x55ae54
0052c768: ldr.w        r3, [r8]
0052c76c: adds         r1, r7, r4
0052c76e: mov          r0, r8
0052c770: ldr          r3, [r3, #0xc]
0052c772: blx          r3
0052c774: mov          r0, r6
0052c776: add          sp, #0x14
0052c778: pop.w        {r4, r5, r6, r7, r8, fp, pc}
