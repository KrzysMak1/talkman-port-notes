100c11f8: push.w       {fp, lr}
100c11fc: mov          fp, sp
100c11fe: ldr          r3, [r0, #4]
100c1200: mov          r0, r3
100c1202: ldr          r3, [r3]
100c1204: ldr.w        r3, [r3, #0x138]
100c1208: blx          r3
100c120a: adds         r0, #0x20
100c120c: pop.w        {fp, pc}
