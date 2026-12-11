10032514: push     {r0, r1, r2, r3}
10032516: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1003251a: add.w    fp, sp, #0x1c
1003251e: bl       #0x10001d04
10032522: subw     sp, sp, #0x978
10032526: mov      r6, r0
10032528: add      r0, sp, #0x70
1003252a: addw     r1, sp, #0x9a4
1003252e: mov.w    r2, #0x308
10032532: str      r6, [sp]
10032534: bl       #0x1007e144
10032538: ldr.w    r3, [sp, #0xcb0]
1003253c: str      r3, [r6, #0x28]
1003253e: ldr.w    r3, [sp, #0xcb4]
10032542: str      r3, [r6, #0x2c]
10032544: movs     r3, #0
10032546: str      r3, [r6, #0x10]
10032548: str      r3, [r6, #0x1c]
1003254a: ldr      r3, [sp, #0x70]
1003254c: cbnz     r3, #0x10032560
1003254e: movs     r0, #0
10032550: addw     sp, sp, #0x978
10032554: bl       #0x10001d1c
10032558: pop.w    {r4, r5, r6, r7, r8, sb, sl, fp}
1003255c: ldr      pc, [sp], #0x14
10032560: movs     r3, #0
10032562: strd     r3, r3, [sp, #8]
10032566: strh.w   r3, [sp, #0x14]
1003256a: strh.w   r3, [sp, #0x16]
1003256e: strh.w   r3, [sp, #0x18]
10032572: strh.w   r3, [sp, #0x1a]
10032576: ldrh     r3, [r6, #0x24]
10032578: ldr.w    lr, [pc, #0x18c] ; =fffffe00 
1003257c: movs     r0, #0
1003257e: strh.w   r3, [sp, #0x10]
10032582: ldrh     r3, [r6, #0x26]
10032584: add.w    r8, sp, #0x70
10032588: add.w    sb, sp, #0x678
