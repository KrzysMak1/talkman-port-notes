100ce120: push.w       {r4, r5, fp, lr}
100ce124: add.w        fp, sp, #8
100ce128: movw         r3, #0x9744
100ce12c: movt         r3, #0x102d
100ce130: mov          r4, r0
100ce132: str          r3, [r4]
100ce134: ldr          r3, [r4, #0x50]
100ce136: cbz          r3, #0x100ce152
100ce138: mov          r0, r3
100ce13a: ldr          r3, [r3]
100ce13c: movs         r1, #0
100ce13e: ldr          r3, [r3]
100ce140: blx          r3
100ce142: ldr          r0, [r4, #0x50]
100ce144: cbz          r0, #0x100ce152
100ce146: movw         r3, #0x6010
100ce14a: movt         r3, #0x1024
100ce14e: ldr          r3, [r3]
100ce150: blx          r3
100ce152: movs         r5, #0
100ce154: strd         r5, r5, [r4, #0x50]
100ce158: ldr          r0, [r4, #0x5c]
100ce15a: str          r5, [r4, #0x58]
100ce15c: str          r5, [r4, #0x64]
100ce15e: cbz          r0, #0x100ce16c
100ce160: movw         r3, #0x6010
100ce164: movt         r3, #0x1024
100ce168: ldr          r3, [r3]
100ce16a: blx          r3
100ce16c: str          r5, [r4, #0x5c]
100ce16e: ldr          r3, [r4, #0x68]
100ce170: cbz          r3, #0x100ce18e
100ce172: mov          r0, r3
100ce174: ldr          r3, [r3]
100ce176: movs         r1, #0
100ce178: ldr.w        r3, [r3, #0x138]
100ce17c: blx          r3
100ce17e: ldr          r0, [r4, #0x68]
100ce180: cbz          r0, #0x100ce18e
100ce182: movw         r3, #0x6010
100ce186: movt         r3, #0x1024
100ce18a: ldr          r3, [r3]
100ce18c: blx          r3
100ce18e: movw         r3, #0x941c
100ce192: movt         r3, #0x102d
100ce196: str          r5, [r4, #0x68]
100ce198: str          r3, [r4]
100ce19a: pop.w        {r4, r5, fp, pc}
