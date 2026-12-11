00420540: push.w       {fp, lr}
00420544: mov          fp, sp
00420546: ldr          r3, [r0, #0x10]
00420548: cbnz         r3, #0x42054e
0042054a: ldr          r0, [pc, #0x18] ; 0xfffffefe
0042054c: b            #0x420560
0042054e: movs         r3, #0
00420550: strd         r3, r3, [r1]
00420554: strd         r3, r3, [r1, #8]
00420558: movs         r3, #1
0042055a: str          r3, [r1]
0042055c: strb         r3, [r1, #4]
0042055e: movs         r0, #0
00420560: pop.w        {fp, pc}
