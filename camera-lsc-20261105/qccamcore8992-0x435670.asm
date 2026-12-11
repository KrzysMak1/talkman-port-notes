00435670: push.w       {fp, lr}
00435674: mov          fp, sp
00435676: ldrh         r3, [r1]
00435678: cbnz         r3, #0x435684
0043567a: ldr          r1, [pc, #0x24]
0043567c: ldr          r0, [pc, #0x1c]
0043567e: bl           #0x426700
00435682: b            #0x435690
00435684: ldr          r3, [pc, #0x10]
00435686: movw         r2, #0xdd4
0043568a: add          r0, r3
0043568c: bl           #0x4010e0
00435690: movs         r0, #0
00435692: pop.w        {fp, pc}
