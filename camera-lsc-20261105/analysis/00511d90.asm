00511d90: push.w       {fp, lr}
00511d94: mov          fp, sp
00511d96: mov          r3, r0
00511d98: movs         r0, #0
00511d9a: cmp.w        r1, #0x100
00511d9e: it           ne
00511da0: movne        r0, #0x14
00511da2: bne          #0x511da6
00511da4: str          r3, [r2]
00511da6: pop.w        {fp, pc}
