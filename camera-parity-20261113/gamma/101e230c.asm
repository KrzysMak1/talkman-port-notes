101e230c: push.w       {r3, r4, fp, lr}
101e2310: add.w        fp, sp, #8
101e2314: mov          r4, r0
101e2316: ldr          r3, [r4, #0xc]
101e2318: cbz          r3, #0x101e2360
101e231a: ldr          r3, [r4, #0x24]
101e231c: cbz          r3, #0x101e2360
101e231e: ldr          r3, [r4, #4]
101e2320: cmp          r3, #1
101e2322: beq          #0x101e234e
101e2324: cmp          r3, #2
101e2326: beq          #0x101e233e
101e2328: cmp          r3, #3
101e232a: beq          #0x101e2332
101e232c: ldr          r0, [pc, #0x3c] ; 0xfffffefa
101e232e: pop.w        {r3, r4, fp, pc}
101e2332: mov.w        r3, #0x158
101e2336: add.w        r2, r4, #0x38
101e233a: movs         r1, #3
101e233c: b            #0x101e2348
101e233e: add.w        r2, r4, #0x190
101e2342: mov.w        r3, #0x1b80
101e2346: movs         r1, #1
101e2348: bl           #0x101e38f4
101e234c: cbnz         r0, #0x101e235c
101e234e: ldr          r0, [r4, #0x24]
101e2350: movw         r3, #0x1a50
101e2354: adds         r1, r4, r3
101e2356: movs         r2, #1
101e2358: bl           #0x10092034
101e235c: pop.w        {r3, r4, fp, pc}
101e2360: ldr          r0, [pc, #4] ; 0xfffffefe
101e2362: pop.w        {r3, r4, fp, pc}
