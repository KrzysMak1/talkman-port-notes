101e3ee8: push.w       {fp, lr}
101e3eec: mov          fp, sp
101e3eee: ldrb.w       r3, [r0, #0x344]
101e3ef2: cbnz         r3, #0x101e3efa
101e3ef4: movs         r0, #0
101e3ef6: pop.w        {fp, pc}
101e3efa: ldr.w        r3, [r0, #0x348]
101e3efe: mov          r0, r3
101e3f00: ldr          r3, [r3]
101e3f02: ldr          r3, [r3, #0x3c]
101e3f04: blx          r3
101e3f06: pop.w        {fp, pc}
