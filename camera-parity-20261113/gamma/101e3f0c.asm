101e3f0c: push.w       {r1, r2, r3, r4, fp, lr}
101e3f10: add.w        fp, sp, #0x10
101e3f14: ldrb.w       r3, [r0, #0x344]
101e3f18: cbnz         r3, #0x101e3f20
101e3f1a: ldr          r0, [pc, #0x18] ; 0xfffffefe
101e3f1c: pop.w        {r1, r2, r3, r4, fp, pc}
101e3f20: ldr.w        r4, [r0, #0x348]
101e3f24: movs         r3, #0
101e3f26: str          r3, [sp]
101e3f28: mov          r0, r4
101e3f2a: ldr          r4, [r4]
101e3f2c: ldr          r4, [r4, #0x58]
101e3f2e: blx          r4
101e3f30: pop.w        {r1, r2, r3, r4, fp, pc}
