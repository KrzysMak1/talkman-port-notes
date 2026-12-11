100af0c4: push.w       {r4, r5, r6, fp, lr}
100af0c8: add.w        fp, sp, #0xc
100af0cc: sub          sp, #0x14
100af0ce: mov          r5, r0
100af0d0: ldr          r3, [r5, #4]
100af0d2: cbnz         r3, #0x100af0dc
100af0d4: movs         r0, #0
100af0d6: add          sp, #0x14
100af0d8: pop.w        {r4, r5, r6, fp, pc}
100af0dc: mov          r0, r3
100af0de: ldr          r3, [r3]
100af0e0: movw         r1, #0x430c
100af0e4: movt         r1, #0x102d
100af0e8: add.w        r2, r5, #0x10
100af0ec: ldr.w        r3, [r3, #0x8c]
100af0f0: blx          r3
100af0f2: ldr          r4, [r5, #4]
100af0f4: movw         r1, #0x59b0
100af0f8: movt         r1, #0x102d
100af0fc: movs         r6, #0
100af0fe: mov          r0, r4
100af100: ldr          r4, [r4]
100af102: movs         r3, #0
100af104: add.w        r2, r5, #0x14
100af108: ldr.w        r4, [r4, #0xc0]
100af10c: str          r6, [sp, #0xc]
100af10e: str          r6, [sp, #8]
100af110: str          r6, [sp, #4]
100af112: str          r6, [sp]
100af114: blx          r4
100af116: ldr          r3, [r5, #4]
100af118: movw         r1, #0x590c
100af11c: movt         r1, #0x102d
100af120: add.w        r2, r5, #0x18
100af124: mov          r0, r3
100af126: ldr          r3, [r3]
100af128: ldr.w        r3, [r3, #0x8c]
100af12c: blx          r3
100af12e: ldr          r4, [r5, #4]
100af130: movw         r1, #0x59c8
100af134: movt         r1, #0x102d
100af138: movs         r3, #0
100af13a: mov          r0, r4
100af13c: ldr          r4, [r4]
100af13e: add.w        r2, r5, #0x1c
100af142: str          r6, [sp, #0xc]
100af144: ldr.w        r4, [r4, #0xc0]
100af148: str          r6, [sp, #8]
100af14a: str          r6, [sp, #4]
100af14c: str          r6, [sp]
100af14e: blx          r4
100af150: ldr          r3, [r5, #4]
100af152: movw         r1, #0x5924
100af156: movt         r1, #0x102d
100af15a: add.w        r2, r5, #0x20
100af15e: mov          r0, r3
100af160: ldr          r3, [r3]
100af162: ldr.w        r3, [r3, #0x8c]
100af166: blx          r3
100af168: ldr          r3, [r5, #4]
100af16a: movw         r1, #0x5940
100af16e: movt         r1, #0x102d
100af172: add.w        r2, r5, #0x21
100af176: mov          r0, r3
100af178: ldr          r3, [r3]
100af17a: ldr.w        r3, [r3, #0x8c]
100af17e: blx          r3
100af180: ldr          r3, [r5, #4]
100af182: movw         r1, #0x595c
100af186: movt         r1, #0x102d
100af18a: add.w        r2, r5, #0x22
100af18e: mov          r0, r3
100af190: ldr          r3, [r3]
100af192: ldr.w        r3, [r3, #0x8c]
100af196: blx          r3
100af198: ldr          r4, [r5, #4]
100af19a: movw         r1, #0x59e0
100af19e: movt         r1, #0x102d
100af1a2: movs         r3, #0
100af1a4: mov          r0, r4
100af1a6: ldr          r4, [r4]
100af1a8: add.w        r2, r5, #0x24
100af1ac: str          r6, [sp, #0xc]
100af1ae: ldr.w        r4, [r4, #0xc0]
100af1b2: str          r6, [sp, #8]
100af1b4: str          r6, [sp, #4]
100af1b6: str          r6, [sp]
100af1b8: blx          r4
100af1ba: ldr          r4, [r5, #4]
100af1bc: movw         r1, #0x59f4
100af1c0: movt         r1, #0x102d
100af1c4: str          r6, [sp, #0xc]
100af1c6: mov          r0, r4
100af1c8: ldr          r4, [r4]
100af1ca: str          r6, [sp, #8]
100af1cc: str          r6, [sp, #4]
100af1ce: str          r6, [sp]
100af1d0: movs         r3, #0
100af1d2: add.w        r2, r5, #0x28
100af1d6: ldr.w        r4, [r4, #0xc0]
100af1da: blx          r4
100af1dc: ldr          r4, [r5, #4]
100af1de: movw         r1, #0x5a08
100af1e2: movt         r1, #0x102d
100af1e6: movs         r3, #0
100af1e8: mov          r0, r4
100af1ea: ldr          r4, [r4]
100af1ec: add.w        r2, r5, #0x2c
100af1f0: str          r6, [sp, #0xc]
100af1f2: ldr.w        r4, [r4, #0xc0]
100af1f6: str          r6, [sp, #8]
100af1f8: str          r6, [sp, #4]
100af1fa: str          r6, [sp]
100af1fc: blx          r4
100af1fe: ldr          r3, [r5, #4]
100af200: movw         r1, #0x5978
100af204: movt         r1, #0x102d
100af208: add.w        r2, r5, #0x30
100af20c: mov          r0, r3
100af20e: ldr          r3, [r3]
100af210: ldr.w        r3, [r3, #0x8c]
100af214: blx          r3
100af216: ldr          r4, [r5, #4]
100af218: movw         r1, #0x5a20
100af21c: movt         r1, #0x102d
100af220: movs         r3, #0
100af222: mov          r0, r4
100af224: ldr          r4, [r4]
100af226: add.w        r2, r5, #0x34
100af22a: str          r6, [sp, #0xc]
100af22c: ldr.w        r4, [r4, #0xc0]
100af230: str          r6, [sp, #8]
100af232: str          r6, [sp, #4]
100af234: str          r6, [sp]
100af236: blx          r4
100af238: ldr          r3, [r5, #4]
100af23a: movw         r1, #0x5994
100af23e: movt         r1, #0x102d
100af242: add.w        r2, r5, #0x38
100af246: mov          r0, r3
100af248: ldr          r3, [r3]
100af24a: ldr.w        r3, [r3, #0x8c]
100af24e: blx          r3
100af250: ldr          r3, [r5, #4]
100af252: movw         r1, #0x5400
100af256: movt         r1, #0x102d
100af25a: add.w        r2, r5, #0x39
100af25e: mov          r0, r3
100af260: ldr          r3, [r3]
100af262: ldr.w        r3, [r3, #0x8c]
100af266: blx          r3
100af268: ldr          r3, [r5, #4]
100af26a: movw         r1, #0x5a3c
100af26e: movt         r1, #0x102d
100af272: add.w        r2, r5, #0x3a
100af276: mov          r0, r3
100af278: ldr          r3, [r3]
100af27a: ldr.w        r3, [r3, #0x8c]
100af27e: blx          r3
100af280: ldr          r4, [r5, #4]
100af282: movw         r1, #0x5414
100af286: movt         r1, #0x102d
100af28a: movs         r3, #0
100af28c: mov          r0, r4
100af28e: ldr          r4, [r4]
100af290: add.w        r2, r5, #0x3c
100af294: str          r6, [sp, #0xc]
100af296: ldr.w        r4, [r4, #0xc4]
100af29a: str          r6, [sp, #8]
100af29c: str          r6, [sp, #4]
100af29e: str          r6, [sp]
100af2a0: blx          r4
100af2a2: ldr          r4, [r5, #4]
100af2a4: movw         r1, #0x5a68
100af2a8: movt         r1, #0x102d
100af2ac: movs         r3, #0
100af2ae: mov          r0, r4
100af2b0: ldr          r4, [r4]
100af2b2: add.w        r2, r5, #0x40
100af2b6: str          r6, [sp, #0xc]
100af2b8: ldr.w        r4, [r4, #0xc4]
100af2bc: str          r6, [sp, #8]
100af2be: str          r6, [sp, #4]
100af2c0: str          r6, [sp]
100af2c2: blx          r4
100af2c4: ldr          r4, [r5, #4]
100af2c6: str          r6, [sp, #0xc]
100af2c8: str          r6, [sp, #8]
100af2ca: mov          r0, r4
100af2cc: ldr          r4, [r4]
100af2ce: movw         r1, #0x5a8c
100af2d2: movt         r1, #0x102d
100af2d6: movs         r3, #0
100af2d8: ldr.w        r4, [r4, #0xc0]
100af2dc: add.w        r2, r5, #0x44
100af2e0: str          r6, [sp, #4]
100af2e2: str          r6, [sp]
100af2e4: blx          r4
100af2e6: ldr          r4, [r5, #4]
100af2e8: movw         r1, #0x5aa8
100af2ec: movt         r1, #0x102d
100af2f0: movs         r3, #0
100af2f2: mov          r0, r4
100af2f4: ldr          r4, [r4]
100af2f6: add.w        r2, r5, #0x48
100af2fa: str          r6, [sp, #0xc]
100af2fc: ldr.w        r4, [r4, #0xc0]
100af300: str          r6, [sp, #8]
100af302: str          r6, [sp, #4]
100af304: str          r6, [sp]
100af306: blx          r4
100af308: ldr          r4, [r5, #4]
100af30a: movw         r1, #0x5abc
100af30e: movt         r1, #0x102d
100af312: movs         r3, #0
100af314: mov          r0, r4
100af316: ldr          r4, [r4]
100af318: add.w        r2, r5, #0x4c
100af31c: str          r6, [sp, #0xc]
100af31e: ldr.w        r4, [r4, #0xc0]
100af322: str          r6, [sp, #8]
100af324: str          r6, [sp, #4]
100af326: str          r6, [sp]
100af328: blx          r4
100af32a: ldr          r4, [r5, #4]
100af32c: movw         r1, #0x5ad0
100af330: movt         r1, #0x102d
100af334: movs         r3, #0
100af336: mov          r0, r4
100af338: ldr          r4, [r4]
100af33a: add.w        r2, r5, #0x50
100af33e: str          r6, [sp, #0xc]
100af340: ldr.w        r4, [r4, #0xc0]
100af344: str          r6, [sp, #8]
100af346: str          r6, [sp, #4]
100af348: str          r6, [sp]
100af34a: blx          r4
100af34c: ldr          r4, [r5, #4]
100af34e: movw         r1, #0x5ae4
100af352: movt         r1, #0x102d
100af356: movs         r3, #0
100af358: mov          r0, r4
100af35a: ldr          r4, [r4]
100af35c: add.w        r2, r5, #0x54
100af360: str          r6, [sp, #0xc]
100af362: ldr.w        r4, [r4, #0xc0]
100af366: str          r6, [sp, #8]
100af368: str          r6, [sp, #4]
100af36a: str          r6, [sp]
100af36c: blx          r4
100af36e: ldr          r4, [r5, #4]
100af370: movw         r1, #0x5afc
100af374: movt         r1, #0x102d
100af378: movs         r3, #0
100af37a: mov          r0, r4
100af37c: ldr          r4, [r4]
100af37e: add.w        r2, r5, #0x58
100af382: str          r6, [sp, #0xc]
100af384: ldr.w        r4, [r4, #0xc0]
100af388: str          r6, [sp, #8]
100af38a: str          r6, [sp, #4]
100af38c: str          r6, [sp]
100af38e: blx          r4
100af390: ldr          r4, [r5, #4]
100af392: movw         r1, #0x5b14
100af396: movt         r1, #0x102d
100af39a: movs         r3, #0
100af39c: mov          r0, r4
100af39e: ldr          r4, [r4]
100af3a0: add.w        r2, r5, #0x5c
100af3a4: str          r6, [sp, #0xc]
100af3a6: ldr.w        r4, [r4, #0xc0]
100af3aa: str          r6, [sp, #8]
100af3ac: str          r6, [sp, #4]
100af3ae: str          r6, [sp]
100af3b0: blx          r4
100af3b2: ldr          r4, [r5, #4]
100af3b4: movw         r1, #0x5b30
100af3b8: movt         r1, #0x102d
100af3bc: movs         r3, #0
100af3be: mov          r0, r4
100af3c0: ldr          r4, [r4]
100af3c2: add.w        r2, r5, #0x60
100af3c6: str          r6, [sp, #0xc]
100af3c8: ldr.w        r4, [r4, #0xc0]
100af3cc: str          r6, [sp, #8]
100af3ce: str          r6, [sp, #4]
100af3d0: str          r6, [sp]
100af3d2: blx          r4
100af3d4: ldr          r4, [r5, #4]
100af3d6: movw         r1, #0x5b44
100af3da: movt         r1, #0x102d
100af3de: movs         r3, #0
100af3e0: mov          r0, r4
100af3e2: ldr          r4, [r4]
100af3e4: add.w        r2, r5, #0x64
100af3e8: str          r6, [sp, #0xc]
100af3ea: ldr.w        r4, [r4, #0xc0]
100af3ee: str          r6, [sp, #8]
100af3f0: str          r6, [sp, #4]
100af3f2: str          r6, [sp]
100af3f4: blx          r4
100af3f6: movs         r0, #0
100af3f8: add          sp, #0x14
100af3fa: pop.w        {r4, r5, r6, fp, pc}
