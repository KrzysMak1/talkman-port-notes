00479728: push.w       {fp, lr}
0047972c: mov          fp, sp
0047972e: movw         r3, #0x2030
00479732: movt         r3, #0x5a
00479736: ldr          r2, [pc, #0x24] ; literal 0x7370694e
00479738: movs         r1, #8
0047973a: ldr          r3, [r3]
0047973c: mov.w        r0, #0x200
00479740: blx          r3
00479742: cbz          r0, #0x479756
00479744: movs         r3, #0
00479746: str          r3, [r0, #4]
00479748: movw         r3, #0x9e0c
0047974c: movt         r3, #0x5e
00479750: str          r3, [r0]
00479752: pop.w        {fp, pc}
00479756: movs         r0, #0
00479758: pop.w        {fp, pc}
