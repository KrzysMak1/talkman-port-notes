100a399c: push.w       {r4, r5, fp, lr}
100a39a0: add.w        fp, sp, #8
100a39a4: mov          r5, r1
100a39a6: ldr          r3, [r5]
100a39a8: mov          r4, r0
100a39aa: movs         r2, #1
100a39ac: ldr          r3, [r3]
100a39ae: adds         r1, r4, #4
100a39b0: mov          r0, r5
100a39b2: blx          r3
100a39b4: ldr          r3, [r5]
100a39b6: movs         r2, #1
100a39b8: adds         r1, r4, #5
100a39ba: ldr          r3, [r3]
100a39bc: mov          r0, r5
100a39be: blx          r3
100a39c0: ldr          r3, [r5]
100a39c2: movs         r2, #1
100a39c4: adds         r1, r4, #6
100a39c6: ldr          r3, [r3]
100a39c8: mov          r0, r5
100a39ca: blx          r3
100a39cc: ldr          r3, [r5]
100a39ce: movs         r2, #1
100a39d0: adds         r1, r4, #7
100a39d2: ldr          r3, [r3]
100a39d4: mov          r0, r5
100a39d6: blx          r3
100a39d8: ldr          r3, [r5]
100a39da: movs         r2, #2
100a39dc: add.w        r1, r4, #8
100a39e0: ldr          r3, [r3]
100a39e2: mov          r0, r5
100a39e4: blx          r3
100a39e6: ldr          r3, [r5]
100a39e8: movs         r2, #2
100a39ea: add.w        r1, r4, #0xa
100a39ee: ldr          r3, [r3]
100a39f0: mov          r0, r5
100a39f2: blx          r3
100a39f4: ldr          r3, [r5]
100a39f6: movs         r2, #2
100a39f8: add.w        r1, r4, #0xc
100a39fc: ldr          r3, [r3]
100a39fe: mov          r0, r5
100a3a00: blx          r3
100a3a02: ldr          r3, [r5]
100a3a04: movs         r2, #2
100a3a06: add.w        r1, r4, #0xe
100a3a0a: ldr          r3, [r3]
100a3a0c: mov          r0, r5
100a3a0e: blx          r3
100a3a10: ldr          r3, [r5]
100a3a12: mov          r0, r5
100a3a14: ldr          r3, [r3, #0x10]
100a3a16: blx          r3
100a3a18: pop.w        {r4, r5, fp, pc}
