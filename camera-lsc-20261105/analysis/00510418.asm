00510418: push.w       {fp, lr}
0051041c: mov          fp, sp
0051041e: ldr          r3, [r0, #0x20]
00510420: str          r3, [r1]
00510422: ldr          r3, [r0, #0x24]
00510424: movs         r0, #0
00510426: str          r3, [r2]
00510428: pop.w        {fp, pc}
