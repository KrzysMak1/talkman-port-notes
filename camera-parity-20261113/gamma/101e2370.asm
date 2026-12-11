101e2370: push.w       {fp, lr}
101e2374: mov          fp, sp
101e2376: ldr          r3, [r0, #0x10]
101e2378: cbnz         r3, #0x101e2380
101e237a: ldr          r0, [pc, #0x10] ; 0xfffffefe
101e237c: pop.w        {fp, pc}
101e2380: mov          r0, r3
101e2382: ldr          r3, [r3]
101e2384: ldr          r3, [r3]
101e2386: blx          r3
101e2388: pop.w        {fp, pc}
