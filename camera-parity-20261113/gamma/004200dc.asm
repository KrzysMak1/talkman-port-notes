004200dc: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
004200e0: add.w        fp, sp, #0x18
004200e4: ldr          r4, [r0, #0x10]
004200e6: mov          r5, r3
004200e8: mov          r6, r2
004200ea: mov          r7, r1
004200ec: cbnz         r4, #0x4200f2
004200ee: ldr          r0, [pc, #0x34] ; 0xfffffefe
004200f0: b            #0x42011e
004200f2: movs         r3, #0
004200f4: strd         r3, r3, [sp]
004200f8: ldr          r3, [r4]
004200fa: add          r2, sp, #4
004200fc: mov          r1, sp
004200fe: ldr.w        r3, [r3, #0x684]
00420102: mov          r0, r4
00420104: blx          r3
00420106: cbz          r0, #0x42010e
00420108: mvn          r0, #0x106
0042010c: b            #0x42011e
0042010e: ldr          r3, [sp]
00420110: movs         r0, #0
00420112: str          r3, [r7]
00420114: ldr          r3, [sp, #4]
00420116: str          r3, [r6]
00420118: mov.w        r3, #0x10000
0042011c: str          r3, [r5]
0042011e: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
