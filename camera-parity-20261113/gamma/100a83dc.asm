100a83dc: push.w       {r3, r4, fp, lr}
100a83e0: add.w        fp, sp, #8
100a83e4: movw         r3, #0x60e0
100a83e8: movt         r3, #0x1024
100a83ec: mov          r4, r0
100a83ee: movs         r0, #4
100a83f0: ldr          r3, [r3]
100a83f2: blx          r3
100a83f4: cbz          r0, #0x100a8402
100a83f6: movw         r3, #0x3f24
100a83fa: movt         r3, #0x102d
100a83fe: str          r3, [r0]
100a8400: b            #0x100a8404
100a8402: movs         r0, #0
100a8404: str          r0, [r4, #0xc]
100a8406: cbnz         r0, #0x100a8410
100a8408: mvn          r0, #0x102
100a840c: pop.w        {r3, r4, fp, pc}
100a8410: movw         r3, #0x60e0
100a8414: movt         r3, #0x1024
100a8418: movs         r0, #4
100a841a: ldr          r3, [r3]
100a841c: blx          r3
100a841e: cbz          r0, #0x100a842c
100a8420: movw         r3, #0x7a54
100a8424: movt         r3, #0x102d
100a8428: str          r3, [r0]
100a842a: b            #0x100a842e
100a842c: movs         r0, #0
100a842e: str          r0, [r4, #0x10]
100a8430: cmp          r0, #0
100a8432: beq          #0x100a8408
100a8434: movs         r0, #0
100a8436: pop.w        {r3, r4, fp, pc}
