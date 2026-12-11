101e3630: push         {r0, r1, r2, r3}
101e3632: push.w       {r3, r4, fp, lr}
101e3636: add.w        fp, sp, #8
101e363a: ldr          r3, [r0, #8]
101e363c: mov          r4, r2
101e363e: cbnz         r3, #0x101e364a
101e3640: ldr          r0, [pc, #0x38] ; 0xfffffefe
101e3642: pop.w        {r3, r4, fp}
101e3646: ldr          pc, [sp], #0x14
101e364a: movs         r2, #0
101e364c: str          r2, [sp]
101e364e: add.w        r0, r3, #0x14
101e3652: ldr          r3, [r3, #0x14]
101e3654: mov          r2, sp
101e3656: add          r1, sp, #0x14
101e3658: ldr          r3, [r3, #0xc]
101e365a: blx          r3
101e365c: cbnz         r0, #0x101e366a
101e365e: mvn          r0, #0x106
101e3662: pop.w        {r3, r4, fp}
101e3666: ldr          pc, [sp], #0x14
101e366a: ldr          r0, [sp]
101e366c: mov          r1, r4
101e366e: bl           #0x101eb5a4
101e3672: pop.w        {r3, r4, fp}
101e3676: ldr          pc, [sp], #0x14
