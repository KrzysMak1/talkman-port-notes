101e2634: push.w       {r2, r3, r4, r5, fp, lr}
101e2638: add.w        fp, sp, #0x10
101e263c: ldr          r4, [r0, #0x10]
101e263e: mov          r5, r3
101e2640: cbnz         r4, #0x101e2648
101e2642: ldr          r0, [pc, #0x18] ; 0xfffffefe
101e2644: pop.w        {r2, r3, r4, r5, fp, pc}
101e2648: mov          r0, r4
101e264a: ldr          r4, [r4]
101e264c: ldr          r3, [sp, #0x18]
101e264e: ldr          r4, [r4, #0xc]
101e2650: str          r3, [sp]
101e2652: mov          r3, r5
101e2654: blx          r4
101e2656: pop.w        {r2, r3, r4, r5, fp, pc}
