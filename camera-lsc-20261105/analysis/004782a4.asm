004782a4: push.w       {fp, lr}
004782a8: mov          fp, sp
004782aa: movw         r3, #0x2030
004782ae: movt         r3, #0x5a
004782b2: ldr          r2, [pc, #0x24] ; literal 0x7370694e
004782b4: movs         r1, #8
004782b6: ldr          r3, [r3]
004782b8: mov.w        r0, #0x200
004782bc: blx          r3
004782be: cbz          r0, #0x4782d2
004782c0: movs         r3, #0
004782c2: str          r3, [r0, #4]
004782c4: movw         r3, #0x9d48
004782c8: movt         r3, #0x5e
004782cc: str          r3, [r0]
004782ce: pop.w        {fp, pc}
004782d2: movs         r0, #0
004782d4: pop.w        {fp, pc}
