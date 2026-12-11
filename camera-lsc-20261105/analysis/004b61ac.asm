004b61ac: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
004b61b0: add.w        fp, sp, #0x20
004b61b4: movw         r3, #0x2030
004b61b8: movt         r3, #0x5a
004b61bc: ldr          r2, [pc, #0xf0] ; literal 0x7370694e
004b61be: mov          r5, r0
004b61c0: ldr          r3, [r3]
004b61c2: movs         r1, #0x3c
004b61c4: mov.w        r0, #0x200
004b61c8: blx          r3
004b61ca: mov          r4, r0
004b61cc: movw         r6, #0xa18c
004b61d0: movt         r6, #0x5e
004b61d4: movs         r7, #0
004b61d6: mov.w        sb, #2
004b61da: mov.w        r8, #1
004b61de: cbz          r4, #0x4b622e
004b61e0: strd         r6, r7, [r4]
004b61e4: str          r7, [r4, #8]
004b61e6: str.w        sb, [r0, #0xc]
004b61ea: strd         r7, r7, [r4, #0x34]
004b61ee: movs         r3, #1
004b61f0: movs         r2, #0x12
004b61f2: movs         r1, #0xe
004b61f4: strd         r7, r7, [r4, #0x10]
004b61f8: strd         r7, r7, [r4, #0x24]
004b61fc: strd         r7, r7, [r4, #0x18]
004b6200: strd         r7, r7, [r4, #0x2c]
004b6204: str          r7, [r4, #0x20]
004b6206: str.w        r8, [sp, #4]
004b620a: str.w        r8, [sp]
004b620e: bl           #0x495cd8
004b6212: cbz          r0, #0x4b6230
004b6214: ldr          r3, [r4]
004b6216: movs         r1, #0
004b6218: mov          r0, r4
004b621a: ldr          r3, [r3, #0x18]
004b621c: blx          r3
004b621e: movw         r3, #0x2148
004b6222: movt         r3, #0x5a
004b6226: ldr          r1, [pc, #0x88] ; literal 0x7370694e
004b6228: mov          r0, r4
004b622a: ldr          r3, [r3]
004b622c: blx          r3
004b622e: movs         r4, #0
004b6230: str          r4, [r5, #4]
004b6232: cbnz         r4, #0x4b623c
004b6234: mvn          r0, #0x102
004b6238: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
004b623c: movw         r3, #0x2030
004b6240: movt         r3, #0x5a
004b6244: ldr          r2, [pc, #0x68] ; literal 0x7370694e
004b6246: movs         r1, #0x3c
004b6248: ldr          r3, [r3]
004b624a: mov.w        r0, #0x200
004b624e: blx          r3
004b6250: mov          r4, r0
004b6252: cbz          r4, #0x4b62a2
004b6254: strd         r6, r7, [r4]
004b6258: str          r7, [r4, #8]
004b625a: str.w        sb, [r0, #0xc]
004b625e: strd         r7, r7, [r4, #0x34]
004b6262: movs         r3, #1
004b6264: movs         r2, #0x12
004b6266: movs         r1, #0xe
004b6268: strd         r7, r7, [r4, #0x10]
004b626c: strd         r7, r7, [r4, #0x24]
004b6270: strd         r7, r7, [r4, #0x18]
004b6274: strd         r7, r7, [r4, #0x2c]
004b6278: str          r7, [r4, #0x20]
004b627a: str.w        r8, [sp, #4]
004b627e: str.w        r8, [sp]
004b6282: bl           #0x495cd8
004b6286: cbz          r0, #0x4b62a4
004b6288: ldr          r3, [r4]
004b628a: movs         r1, #0
004b628c: mov          r0, r4
004b628e: ldr          r3, [r3, #0x18]
004b6290: blx          r3
004b6292: movw         r3, #0x2148
004b6296: movt         r3, #0x5a
004b629a: ldr          r1, [pc, #0x14] ; literal 0x7370694e
004b629c: mov          r0, r4
004b629e: ldr          r3, [r3]
004b62a0: blx          r3
004b62a2: movs         r4, #0
004b62a4: str          r4, [r5, #8]
004b62a6: cmp          r4, #0
004b62a8: beq          #0x4b6234
004b62aa: movs         r0, #0
004b62ac: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
