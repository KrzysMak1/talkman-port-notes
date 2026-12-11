0043b198: push.w       {fp, lr}
0043b19c: mov          fp, sp
0043b19e: ldr          r3, [pc, #0x18] ; 0x228ec
0043b1a0: mov          r2, r0
0043b1a2: movs         r0, #0
0043b1a4: ldr          r3, [r2, r3]
0043b1a6: cbnz         r3, #0x43b1ac
0043b1a8: movs         r0, #0xd
0043b1aa: b            #0x43b1b4
0043b1ac: movw         r3, #0x6edc
0043b1b0: add          r3, r2
0043b1b2: str          r3, [r1]
0043b1b4: pop.w        {fp, pc}
