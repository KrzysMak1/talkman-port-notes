00479664: push.w       {fp, lr}
00479668: mov          fp, sp
0047966a: movw         r3, #0x2030
0047966e: movt         r3, #0x5a
00479672: ldr          r2, [pc, #0x24] ; literal 0x7370694e
00479674: movs         r1, #8
00479676: ldr          r3, [r3]
00479678: mov.w        r0, #0x200
0047967c: blx          r3
0047967e: cbz          r0, #0x479692
00479680: movs         r3, #0
00479682: str          r3, [r0, #4]
00479684: movw         r3, #0x9df0
00479688: movt         r3, #0x5e
0047968c: str          r3, [r0]
0047968e: pop.w        {fp, pc}
00479692: movs         r0, #0
00479694: pop.w        {fp, pc}
