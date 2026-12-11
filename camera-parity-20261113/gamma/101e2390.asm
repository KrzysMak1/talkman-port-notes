101e2390: push.w       {fp, lr}
101e2394: mov          fp, sp
101e2396: ldr          r3, [r0, #0x10]
101e2398: cbnz         r3, #0x101e23a0
101e239a: ldr          r0, [pc, #0x10] ; 0xfffffefe
101e239c: pop.w        {fp, pc}
101e23a0: mov          r0, r3
101e23a2: ldr          r3, [r3]
101e23a4: ldr          r3, [r3, #4]
101e23a6: blx          r3
101e23a8: pop.w        {fp, pc}
