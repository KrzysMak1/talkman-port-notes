0043c27c: push.w       {r3, r4, fp, lr}
0043c280: add.w        fp, sp, #8
0043c284: mov          r3, r1
0043c286: mov          r4, r0
0043c288: cbz          r3, #0x43c298
0043c28a: mov          r0, r3
0043c28c: ldr          r3, [r3]
0043c28e: mov          r1, sp
0043c290: ldr.w        r3, [r3, #0x3fc]
0043c294: blx          r3
0043c296: b            #0x43c29a
0043c298: movs         r0, #0x1d
0043c29a: cbnz         r0, #0x43c2aa
0043c29c: ldr          r3, [sp]
0043c29e: cbz          r3, #0x43c2aa
0043c2a0: mov          r0, r3
0043c2a2: ldr          r3, [r3]
0043c2a4: mov          r1, r4
0043c2a6: ldr          r3, [r3, #4]
0043c2a8: blx          r3
0043c2aa: pop.w        {r3, r4, fp, pc}
