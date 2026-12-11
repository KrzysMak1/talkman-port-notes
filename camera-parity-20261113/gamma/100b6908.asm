100b6908: push.w       {fp, lr}
100b690c: mov          fp, sp
100b690e: movw         r3, #0x60e0
100b6912: movt         r3, #0x1024
100b6916: movs         r0, #4
100b6918: ldr          r3, [r3]
100b691a: blx          r3
100b691c: cbz          r0, #0x100b692c
100b691e: movw         r3, #0x75fc
100b6922: movt         r3, #0x102d
100b6926: str          r3, [r0]
100b6928: pop.w        {fp, pc}
100b692c: movs         r0, #0
100b692e: pop.w        {fp, pc}
