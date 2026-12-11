0043b2c0: push.w       {fp, lr}
0043b2c4: mov          fp, sp
0043b2c6: ldr          r3, [pc, #0x18] ; 0x228e8
0043b2c8: mov          r2, r0
0043b2ca: movs         r0, #0
0043b2cc: ldr          r3, [r2, r3]
0043b2ce: cbnz         r3, #0x43b2d4
0043b2d0: movs         r0, #0xd
0043b2d2: b            #0x43b2da
0043b2d4: add.w        r3, r2, #0x20
0043b2d8: str          r3, [r1]
0043b2da: pop.w        {fp, pc}
