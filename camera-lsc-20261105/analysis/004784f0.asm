004784f0: push.w       {fp, lr}
004784f4: mov          fp, sp
004784f6: movs         r3, #0
004784f8: strd         r3, r3, [r1]
004784fc: ldr          r3, [pc, #0x30] ; literal 0x10400002
004784fe: str          r3, [r1, #8]
00478500: ldr          r3, [r1]
00478502: add.w        r3, r3, r3, lsl #1
00478506: add.w        r2, r1, r3, lsl #2
0047850a: ldr          r3, [pc, #0x20] ; literal 0x10500016
0047850c: str          r3, [r2, #0xc]
0047850e: ldr          r3, [r1]
00478510: add.w        r3, r3, r3, lsl #1
00478514: add.w        r2, r1, r3, lsl #2
00478518: mov.w        r3, #0x268
0047851c: str          r3, [r2, #0x10]
0047851e: ldr          r3, [r1]
00478520: adds         r3, r3, #1
00478522: str          r3, [r1]
00478524: movs         r0, #0
00478526: pop.w        {fp, pc}
