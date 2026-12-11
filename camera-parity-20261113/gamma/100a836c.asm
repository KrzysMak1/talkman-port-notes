100a836c: push.w       {r3, r4, fp, lr}
100a8370: add.w        fp, sp, #8
100a8374: movw         r3, #0x60e0
100a8378: movt         r3, #0x1024
100a837c: movs         r0, #0x18
100a837e: ldr          r3, [r3]
100a8380: blx          r3
100a8382: mov          r4, r0
100a8384: cbz          r4, #0x100a83d4
100a8386: movs         r3, #0
100a8388: strd         r3, r3, [r4, #4]
100a838c: strd         r3, r3, [r4, #0xc]
100a8390: movw         r3, #0xb10
100a8394: movt         r3, #0x102d
100a8398: str          r3, [r4, #0x14]
100a839a: movw         r3, #0x2670
100a839e: movt         r3, #0x102d
100a83a2: str          r3, [r4]
100a83a4: movw         r3, #0x2464
100a83a8: movt         r3, #0x102d
100a83ac: str          r3, [r4, #0x14]
100a83ae: bl           #0x100a83dc
100a83b2: cmp          r0, #0
100a83b4: mov          r0, r4
100a83b6: beq          #0x100a83d0
100a83b8: ldr          r3, [r4]
100a83ba: movs         r1, #0
100a83bc: ldr          r3, [r3]
100a83be: blx          r3
100a83c0: movw         r3, #0x6010
100a83c4: movt         r3, #0x1024
100a83c8: mov          r0, r4
100a83ca: ldr          r3, [r3]
100a83cc: blx          r3
100a83ce: movs         r0, #0
100a83d0: pop.w        {r3, r4, fp, pc}
100a83d4: movs         r0, #0
100a83d6: pop.w        {r3, r4, fp, pc}
