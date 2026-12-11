101ec374: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
101ec378: add.w        fp, sp, #0x28
101ec37c: movw         sb, #0x60e0
101ec380: movt         sb, #0x1024
101ec384: movw         sl, #0x6174
101ec388: movt         sl, #0x1024
101ec38c: mov          r8, r0
101ec38e: movs         r6, #0
101ec390: mov          r7, r0
101ec392: ldr.w        r3, [sb]
101ec396: movs         r0, #4
101ec398: blx          r3
101ec39a: mov          r5, r0
101ec39c: cbz          r5, #0x101ec3b0
101ec39e: ldr.w        r4, [sl]
101ec3a2: movs         r3, #0
101ec3a4: movs         r2, #0
101ec3a6: movs         r1, #0
101ec3a8: movs         r0, #0
101ec3aa: blx          r4
101ec3ac: str          r0, [r5]
101ec3ae: b            #0x101ec3b2
101ec3b0: movs         r5, #0
101ec3b2: str          r5, [r7, #0xc]
101ec3b4: cbz          r5, #0x101ec412
101ec3b6: adds         r6, r6, #1
101ec3b8: adds         r7, r7, #4
101ec3ba: cmp          r6, #2
101ec3bc: blo          #0x101ec392
101ec3be: ldr.w        r3, [r8, #8]
101ec3c2: cbnz         r3, #0x101ec40a
101ec3c4: movw         r4, #0x6144
101ec3c8: movt         r4, #0x1024
101ec3cc: movw         r2, #0xe8fd
101ec3d0: movt         r2, #0x101b
101ec3d4: movs         r5, #0
101ec3d6: ldr          r4, [r4]
101ec3d8: mov          r3, r8
101ec3da: movs         r1, #0
101ec3dc: movs         r0, #0
101ec3de: str          r5, [sp, #4]
101ec3e0: str          r5, [sp]
101ec3e2: blx          r4
101ec3e4: str.w        r0, [r8, #8]
101ec3e8: cbz          r0, #0x101ec40a
101ec3ea: movw         r3, #0x6138
101ec3ee: movt         r3, #0x1024
101ec3f2: mvns         r1, r5
101ec3f4: ldr          r3, [r3]
101ec3f6: blx          r3
101ec3f8: cbz          r0, #0x101ec40a
101ec3fa: movs         r3, #2
101ec3fc: str.w        r3, [r8, #0x14]
101ec400: strb.w       r5, [r8, #0x18]
101ec404: movs         r0, #0
101ec406: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
101ec40a: mvn          r0, #0x104
101ec40e: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
101ec412: mov          r0, r8
101ec414: bl           #0x101ec420
101ec418: mvn          r0, #0x102
101ec41c: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
