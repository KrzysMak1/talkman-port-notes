101e1654: push.w       {r3, r4, fp, lr}
101e1658: add.w        fp, sp, #8
101e165c: mov          r4, r0
101e165e: cbz          r4, #0x101e167c
101e1660: ldr          r3, [r4]
101e1662: movs         r1, #0
101e1664: ldr          r3, [r3]
101e1666: blx          r3
101e1668: movw         r3, #0x6010
101e166c: movt         r3, #0x1024
101e1670: mov          r0, r4
101e1672: ldr          r3, [r3]
101e1674: blx          r3
101e1676: movs         r0, #0
101e1678: pop.w        {r3, r4, fp, pc}
101e167c: movs         r0, #0
101e167e: pop.w        {r3, r4, fp, pc}
