101eb390: push.w       {r4, r5, fp, lr}
101eb394: add.w        fp, sp, #8
101eb398: mov          r5, r0
101eb39a: strd         r1, r2, [r5, #4]
101eb39e: bl           #0x100deab4
101eb3a2: str          r0, [r5, #0x10]
101eb3a4: cbnz         r0, #0x101eb3ae
101eb3a6: mvn          r0, #0x102
101eb3aa: pop.w        {r4, r5, fp, pc}
101eb3ae: bl           #0x100c3d94
101eb3b2: str          r0, [r5, #0x18]
101eb3b4: cmp          r0, #0
101eb3b6: beq          #0x101eb3a6
101eb3b8: movw         r3, #0x60e0
101eb3bc: movt         r3, #0x1024
101eb3c0: movs         r0, #8
101eb3c2: ldr          r3, [r3]
101eb3c4: blx          r3
101eb3c6: mov          r4, r0
101eb3c8: cbz          r4, #0x101eb3da
101eb3ca: movw         r3, #0xcea0
101eb3ce: movt         r3, #0x102e
101eb3d2: str          r3, [r4]
101eb3d4: movs         r3, #0
101eb3d6: str          r3, [r4, #4]
101eb3d8: b            #0x101eb3dc
101eb3da: movs         r4, #0
101eb3dc: str          r4, [r5, #0x1c]
101eb3de: cmp          r4, #0
101eb3e0: beq          #0x101eb3a6
101eb3e2: bl           #0x100a836c
101eb3e6: str          r0, [r4, #4]
101eb3e8: cmp          r0, #0
101eb3ea: beq          #0x101eb3a6
101eb3ec: movs         r0, #0
101eb3ee: pop.w        {r4, r5, fp, pc}
