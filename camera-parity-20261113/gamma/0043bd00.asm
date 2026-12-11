0043bd00: push.w       {fp, lr}
0043bd04: mov          fp, sp
0043bd06: ldr          r3, [pc, #0x18] ; 0x26186
0043bd08: mov          r2, r1
0043bd0a: add          r0, r3
0043bd0c: mov.w        r3, #0xc00
0043bd10: mov.w        r1, r3
0043bd14: bl           #0x55ae54
0043bd18: movs         r0, #0
0043bd1a: pop.w        {fp, pc}
