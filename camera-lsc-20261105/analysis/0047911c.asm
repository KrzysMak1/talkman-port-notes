0047911c: push.w       {fp, lr}
00479120: mov          fp, sp
00479122: movw         r3, #0x2030
00479126: movt         r3, #0x5a
0047912a: ldr          r2, [pc, #0x24] ; literal 0x7370694e
0047912c: movs         r1, #8
0047912e: ldr          r3, [r3]
00479130: mov.w        r0, #0x200
00479134: blx          r3
00479136: cbz          r0, #0x47914a
00479138: movs         r3, #0
0047913a: str          r3, [r0, #4]
0047913c: movw         r3, #0x9db8
00479140: movt         r3, #0x5e
00479144: str          r3, [r0]
00479146: pop.w        {fp, pc}
0047914a: movs         r0, #0
0047914c: pop.w        {fp, pc}
