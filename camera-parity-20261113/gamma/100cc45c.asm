100cc45c: push.w       {r4, r5, fp, lr}
100cc460: add.w        fp, sp, #8
100cc464: bl           #0x10036108
100cc468: sub          sp, #0x14
100cc46a: movw         r3, #0x61a4
100cc46e: movt         r3, #0x1024
100cc472: mov          r4, r0
100cc474: mov          r0, sp
100cc476: ldr          r3, [r3]
100cc478: mov          r5, r1
100cc47a: blx          r3
100cc47c: ldr          r4, [r4, #4]
100cc47e: ldrh.w       r3, [sp, #0xe]
100cc482: mov          r1, r5
100cc484: mov          r0, r4
100cc486: ldr          r4, [r4]
100cc488: uxtb         r2, r3
100cc48a: ldr          r3, [pc, #0x14] ; 0xd45ab21d
100cc48c: ldr          r4, [r4, #0x24]
100cc48e: cmp          r2, #0
100cc490: it           eq
100cc492: moveq        r2, #0xaa
100cc494: blx          r4
100cc496: add          sp, #0x14
100cc498: bl           #0x10036120
100cc49c: pop.w        {r4, r5, fp, pc}
