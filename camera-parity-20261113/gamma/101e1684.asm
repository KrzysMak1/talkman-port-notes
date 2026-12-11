101e1684: push.w       {r3, r4, r5, r6, fp, lr}
101e1688: add.w        fp, sp, #0x10
101e168c: movw         r3, #0x60e0
101e1690: movt         r3, #0x1024
101e1694: mov          r5, r0
101e1696: movw         r0, #0x1d10
101e169a: ldr          r3, [r3]
101e169c: blx          r3
101e169e: mov          r4, r0
101e16a0: cbz          r4, #0x101e1706
101e16a2: movw         r3, #0xbd78
101e16a6: movt         r3, #0x102e
101e16aa: adds         r0, #0x38
101e16ac: str          r3, [r4]
101e16ae: movs         r3, #0
101e16b0: str          r3, [r4, #4]
101e16b2: strb         r3, [r4, #8]
101e16b4: strd         r3, r3, [r4, #0xc]
101e16b8: strd         r3, r3, [r4, #0x14]
101e16bc: strd         r3, r3, [r4, #0x1c]
101e16c0: strd         r3, r3, [r4, #0x24]
101e16c4: strd         r3, r3, [r4, #0x2c]
101e16c8: str          r3, [r4, #0x34]
101e16ca: bl           #0x101e28f8
101e16ce: add.w        r0, r4, #0x190
101e16d2: bl           #0x101e2ae4
101e16d6: mov          r0, r4
101e16d8: bl           #0x101e17e0
101e16dc: mov          r6, r0
101e16de: cbz          r6, #0x101e16fe
101e16e0: ldr          r3, [r4]
101e16e2: movs         r1, #0
101e16e4: mov          r0, r4
101e16e6: ldr          r3, [r3]
101e16e8: blx          r3
101e16ea: movw         r3, #0x6010
101e16ee: movt         r3, #0x1024
101e16f2: mov          r0, r4
101e16f4: ldr          r3, [r3]
101e16f6: blx          r3
101e16f8: mov          r0, r6
101e16fa: pop.w        {r3, r4, r5, r6, fp, pc}
101e16fe: str          r4, [r5]
101e1700: movs         r0, #0
101e1702: pop.w        {r3, r4, r5, r6, fp, pc}
101e1706: mvn          r0, #0x102
101e170a: pop.w        {r3, r4, r5, r6, fp, pc}
