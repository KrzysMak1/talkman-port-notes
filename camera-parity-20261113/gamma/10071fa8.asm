10071fa8: push.w       {r4, r5, fp, lr}
10071fac: add.w        fp, sp, #8
10071fb0: movw         r3, #0x26cc
10071fb4: movt         r3, #0x102d
10071fb8: mov          r4, r0
10071fba: mov          r5, r1
10071fbc: str          r3, [r4]
10071fbe: ldr          r3, [r4, #4]
10071fc0: cbz          r3, #0x10071fdc
10071fc2: mov          r0, r3
10071fc4: ldr          r3, [r3]
10071fc6: movs         r1, #0
10071fc8: ldr          r3, [r3]
10071fca: blx          r3
10071fcc: ldr          r0, [r4, #4]
10071fce: cbz          r0, #0x10071fdc
10071fd0: movw         r3, #0x6010
10071fd4: movt         r3, #0x1024
10071fd8: ldr          r3, [r3]
10071fda: blx          r3
10071fdc: movs         r3, #0
10071fde: str          r3, [r4, #4]
10071fe0: tst.w        r5, #1
10071fe4: mov          r0, r4
10071fe6: beq          #0x10071ff2
10071fe8: bl           #0x1020e308
10071fec: mov          r0, r4
10071fee: pop.w        {r4, r5, fp, pc}
10071ff2: pop.w        {r4, r5, fp, pc}
