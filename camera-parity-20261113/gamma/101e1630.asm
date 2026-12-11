101e1630: push.w       {r3, r4, fp, lr}
101e1634: add.w        fp, sp, #8
101e1638: mov          r4, r0
101e163a: movs         r3, #0
101e163c: mov          r0, sp
101e163e: str          r3, [sp]
101e1640: bl           #0x101e1684
101e1644: cbz          r0, #0x101e164a
101e1646: pop.w        {r3, r4, fp, pc}
101e164a: ldr          r3, [sp]
101e164c: movs         r0, #0
101e164e: str          r3, [r4]
101e1650: pop.w        {r3, r4, fp, pc}
