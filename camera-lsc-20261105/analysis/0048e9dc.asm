0048e9dc: push.w       {r4, r5, fp, lr}
0048e9e0: add.w        fp, sp, #8
0048e9e4: mov          r4, r0
0048e9e6: ldr.w        r0, [r0, #0xa4]
0048e9ea: cbz          r0, #0x48e9fa
0048e9ec: movw         r3, #0x2148
0048e9f0: movt         r3, #0x5a
0048e9f4: ldr          r1, [pc, #0x30] ; literal 0x7370694e
0048e9f6: ldr          r3, [r3]
0048e9f8: blx          r3
0048e9fa: ldr.w        r0, [r4, #0xa8]
0048e9fe: movs         r5, #0
0048ea00: str.w        r5, [r4, #0xa4]
0048ea04: cbz          r0, #0x48ea14
0048ea06: movw         r3, #0x2148
0048ea0a: movt         r3, #0x5a
0048ea0e: ldr          r1, [pc, #0x18] ; literal 0x7370694e
0048ea10: ldr          r3, [r3]
0048ea12: blx          r3
0048ea14: movw         r3, #0x8768
0048ea18: movt         r3, #0x5e
0048ea1c: str.w        r5, [r4, #0xa8]
0048ea20: str          r3, [r4, #0x70]
0048ea22: str          r3, [r4, #0x48]
0048ea24: pop.w        {r4, r5, fp, pc}
