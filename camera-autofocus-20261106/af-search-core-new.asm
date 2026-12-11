004b6678: push.w       {r3, r4, fp, lr}
004b667c: add.w        fp, sp, #8
004b6680: movw         r3, #0x2030
004b6684: movt         r3, #0x5a
004b6688: ldr          r2, [pc, #0x40] ; literal 0x7370694e
004b668a: movw         r1, #0x1790
004b668e: ldr          r3, [r3]
004b6690: mov.w        r0, #0x200
004b6694: blx          r3
004b6696: mov          r4, r0
004b6698: cbz          r4, #0x4b66c6
004b669a: movw         r3, #0x9454
004b669e: movt         r3, #0x5e
004b66a2: adds         r0, #8
004b66a4: str          r3, [r4]
004b66a6: bl           #0x4b652c
004b66aa: movw         r2, #0x1788
004b66ae: movs         r1, #0
004b66b0: add.w        r0, r4, #8
004b66b4: bl           #0x401040
004b66b8: add.w        r0, r4, #8
004b66bc: bl           #0x4b652c
004b66c0: mov          r0, r4
004b66c2: pop.w        {r3, r4, fp, pc}
004b66c6: movs         r0, #0
004b66c8: pop.w        {r3, r4, fp, pc}
