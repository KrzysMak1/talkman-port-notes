100469a0: push.w   {r2, r3, r4, r5, fp, lr}
100469a4: add.w    fp, sp, #0x10
100469a8: mov      r5, r0
100469aa: ldr      r0, [r5, #0x10]
100469ac: bl       #0x10057d5c
100469b0: cbz      r0, #0x100469b6
100469b2: pop.w    {r2, r3, r4, r5, fp, pc}
100469b6: ldr      r0, [r5, #0x10]
100469b8: bl       #0x100592ac
100469bc: mov      r4, r0
100469be: ldr      r0, [r5, #0x18]
100469c0: movs     r1, #1
100469c2: bl       #0x10052380
100469c6: mov      r1, r0
100469c8: ldr      r0, [r5, #0x14]
100469ca: bl       #0x10053ab0
100469ce: ldr      r2, [r5, #4]
100469d0: mov      r3, r0
100469d2: ldr      r0, [r5, #0x34]
100469d4: adds     r2, #0x34
100469d6: str      r2, [sp]
100469d8: mov      r2, r1
100469da: mov      r1, r4
100469dc: bl       #0x1005fb74
100469e0: ldr      r3, [r5, #0x34]
100469e2: ldr      r2, [r5, #0x14]
100469e4: ldrh     r3, [r3, #0x30]
100469e6: strh.w   r3, [r2, #0xb40]
100469ea: ldr      r4, [r5, #0x14]
100469ec: movw     r3, #0x1954
100469f0: adds     r1, r4, r3
100469f2: add.w    r2, r4, #8
100469f6: bl       #0x10054140
100469fa: movw     r3, #0x1a6c
100469fe: adds     r1, r4, r3
10046a00: add.w    r2, r4, #8
10046a04: bl       #0x10053edc
10046a08: ldr      r3, [r5, #0x34]
10046a0a: movs     r0, #0
10046a0c: ldr      r3, [r3, #0x34]
10046a0e: addw     r2, r3, #0x57c
10046a12: ldr      r3, [r5, #0x40]
10046a14: str      r2, [r3, #0x74]
10046a16: ldr      r2, [r5, #0x40]
10046a18: movw     r3, #0x72c
10046a1c: str      r3, [r2, #0x6c]
10046a1e: pop.w    {r2, r3, r4, r5, fp, pc}
