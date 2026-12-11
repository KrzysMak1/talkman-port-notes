101af958: push.w       {r3, r4, fp, lr}
101af95c: add.w        fp, sp, #8
101af960: cbz          r0, #0x101af978
101af962: ldrd         r4, r3, [r0]
101af966: ldrd         r1, r2, [r0, #8]
101af96a: mov          r0, r4
101af96c: ldr          r4, [r4]
101af96e: ldr          r4, [r4, #4]
101af970: blx          r4
101af972: movs         r0, #0
101af974: pop.w        {r3, r4, fp, pc}
101af978: movs         r0, #0
101af97a: pop.w        {r3, r4, fp, pc}
