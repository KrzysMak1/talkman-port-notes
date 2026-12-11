101e2660: push.w       {fp, lr}
101e2664: mov          fp, sp
101e2666: cbnz         r1, #0x101e266e
101e2668: ldr          r0, [pc, #0x14] ; 0xfffffefa
101e266a: pop.w        {fp, pc}
101e266e: movw         r3, #0xa904
101e2672: movt         r3, #0x1030
101e2676: movs         r0, #0
101e2678: str          r1, [r3]
101e267a: pop.w        {fp, pc}
