100508c8: push.w       {r4, r5, fp, lr}
100508cc: add.w        fp, sp, #8
100508d0: movw         r3, #0xb6c
100508d4: movt         r3, #0x102d
100508d8: mov          r4, r0
100508da: mov          r5, r1
100508dc: str          r3, [r4]
100508de: ldr          r3, [r4, #0xc]
100508e0: cbz          r3, #0x100508fc
100508e2: mov          r0, r3
100508e4: ldr          r3, [r3]
100508e6: movs         r1, #0
100508e8: ldr          r3, [r3]
100508ea: blx          r3
100508ec: ldr          r0, [r4, #0xc]
100508ee: cbz          r0, #0x100508fc
100508f0: movw         r3, #0x6010
100508f4: movt         r3, #0x1024
100508f8: ldr          r3, [r3]
100508fa: blx          r3
100508fc: movs         r3, #0
100508fe: str          r3, [r4, #0xc]
10050900: tst.w        r5, #1
10050904: mov          r0, r4
10050906: beq          #0x10050912
10050908: bl           #0x1020e308
1005090c: mov          r0, r4
1005090e: pop.w        {r4, r5, fp, pc}
10050912: pop.w        {r4, r5, fp, pc}
