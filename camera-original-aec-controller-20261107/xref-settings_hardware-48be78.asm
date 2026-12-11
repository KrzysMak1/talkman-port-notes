0048be52: mov.w        r1, #0x3ac
0048be56: mov.w        r0, #0x200
0048be5a: mov          r6, r3
0048be5c: blx          r4
0048be5e: cbz          r0, #0x48be98
0048be60: bl           #0x48c71c
0048be64: mov          r5, r0
0048be66: cbz          r5, #0x48be9a
0048be68: ldr          r4, [sp, #0x34]
0048be6a: mov          r3, r7
0048be6c: mov          r2, r8
0048be6e: str          r4, [sp, #8]
0048be70: ldr          r4, [sp, #0x30]
0048be72: mov          r1, sb
0048be74: str          r6, [sp]
0048be76: str          r4, [sp, #4]
0048be78: bl           #0x48bf84
0048be7c: cbz          r0, #0x48be9a
0048be7e: ldr          r3, [r5]
0048be80: movs         r1, #0
0048be82: mov          r0, r5
0048be84: ldr          r3, [r3]
0048be86: blx          r3
0048be88: movw         r3, #0x2148
