101e7740: push.w       {r4, r5, r6, r7, fp, lr}
101e7744: add.w        fp, sp, #0x10
101e7748: movw         r3, #0x60e0
101e774c: movt         r3, #0x1024
101e7750: mov          r7, r0
101e7752: movs         r0, #0x24
101e7754: ldr          r3, [r3]
101e7756: mov          r5, r2
101e7758: mov          r6, r1
101e775a: blx          r3
101e775c: mov          r4, r0
101e775e: cbz          r4, #0x101e77b4
101e7760: movw         r3, #0xc3b4
101e7764: movt         r3, #0x102e
101e7768: str          r3, [r4, #4]
101e776a: movw         r3, #0xc28c
101e776e: movt         r3, #0x102e
101e7772: str          r6, [r4, #0xc]
101e7774: str          r5, [r4, #0x18]
101e7776: str          r3, [r4]
101e7778: movw         r3, #0xc368
101e777c: movt         r3, #0x102e
101e7780: str          r7, [r4, #0x20]
101e7782: str          r3, [r4, #4]
101e7784: movs         r3, #0
101e7786: str          r3, [r4, #8]
101e7788: str          r3, [r4, #0x1c]
101e778a: strd         r3, r3, [r4, #0x10]
101e778e: bl           #0x101e78c8
101e7792: cmp          r0, #0
101e7794: mov          r0, r4
101e7796: beq          #0x101e77b0
101e7798: ldr          r3, [r4]
101e779a: movs         r1, #0
101e779c: ldr          r3, [r3]
101e779e: blx          r3
101e77a0: movw         r3, #0x6010
101e77a4: movt         r3, #0x1024
101e77a8: mov          r0, r4
101e77aa: ldr          r3, [r3]
101e77ac: blx          r3
101e77ae: movs         r0, #0
101e77b0: pop.w        {r4, r5, r6, r7, fp, pc}
101e77b4: movs         r0, #0
101e77b6: pop.w        {r4, r5, r6, r7, fp, pc}
