0048e7e4: push.w       {r3, r4, r5, r6, fp, lr}
0048e7e8: add.w        fp, sp, #0x10
0048e7ec: movw         r3, #0x2030
0048e7f0: movt         r3, #0x5a
0048e7f4: ldr          r2, [pc, #0x7c] ; literal 0x7370694e
0048e7f6: mov.w        r4, #0x100
0048e7fa: ldr          r3, [r3]
0048e7fc: mov          r5, r1
0048e7fe: mov          r6, r0
0048e800: mov          r1, r4
0048e802: mov.w        r0, #0x200
0048e806: blx          r3
0048e808: movw         r3, #0x2030
0048e80c: movt         r3, #0x5a
0048e810: ldr          r2, [pc, #0x60] ; literal 0x7370694e
0048e812: mov.w        r1, #0x200
0048e816: ldr          r3, [r3]
0048e818: str          r0, [r6]
0048e81a: mov.w        r0, r1
0048e81e: blx          r3
0048e820: mov          r3, r0
0048e822: str          r3, [r5]
0048e824: ldr          r0, [r6]
0048e826: cbz          r0, #0x48e852
0048e828: cbz          r3, #0x48e842
0048e82a: movs         r2, #0
0048e82c: ldr          r3, [r6]
0048e82e: strb         r2, [r3, r2]
0048e830: ldr          r3, [r5]
0048e832: strh.w       r4, [r3, r2, lsl #1]
0048e836: adds         r2, r2, #1
0048e838: cmp          r2, r4
0048e83a: blo          #0x48e82c
0048e83c: movs         r0, #0
0048e83e: pop.w        {r3, r4, r5, r6, fp, pc}
0048e842: cbz          r0, #0x48e852
0048e844: movw         r3, #0x2148
0048e848: movt         r3, #0x5a
0048e84c: ldr          r1, [pc, #0x24] ; literal 0x7370694e
0048e84e: ldr          r3, [r3]
0048e850: blx          r3
0048e852: movs         r4, #0
0048e854: str          r4, [r6]
0048e856: ldr          r0, [r5]
0048e858: cbz          r0, #0x48e868
0048e85a: movw         r3, #0x2148
0048e85e: movt         r3, #0x5a
0048e862: ldr          r1, [pc, #0x10] ; literal 0x7370694e
0048e864: ldr          r3, [r3]
0048e866: blx          r3
0048e868: str          r4, [r5]
0048e86a: mvn          r0, #0x102
0048e86e: pop.w        {r3, r4, r5, r6, fp, pc}
