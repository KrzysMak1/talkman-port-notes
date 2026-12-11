0048e718: push.w       {r4, r5, r6, r7, fp, lr}
0048e71c: add.w        fp, sp, #0x10
0048e720: mov          r4, r3
0048e722: mov          r5, r0
0048e724: bl           #0x48e6b4
0048e728: movs         r3, #8
0048e72a: str          r3, [r5, #8]
0048e72c: movw         r3, #0x2030
0048e730: movt         r3, #0x5a
0048e734: mov.w        r6, #0x100
0048e738: ldr          r2, [pc, #0xa4] ; literal 0x7370694e
0048e73a: ldr          r3, [r3]
0048e73c: strd         r4, r6, [r5]
0048e740: mov          r1, r6
0048e742: mov.w        r0, #0x200
0048e746: cbnz         r4, #0x48e768
0048e748: blx          r3
0048e74a: str          r0, [r5, #0xc]
0048e74c: cbnz         r0, #0x48e756
0048e74e: mvn          r0, #0x102
0048e752: pop.w        {r4, r5, r6, r7, fp, pc}
0048e756: movs         r2, #0
0048e758: ldr          r3, [r5, #0xc]
0048e75a: strb         r2, [r3, r2]
0048e75c: adds         r2, r2, #1
0048e75e: cmp          r2, r6
0048e760: blo          #0x48e758
0048e762: movs         r0, #0
0048e764: pop.w        {r4, r5, r6, r7, fp, pc}
0048e768: blx          r3
0048e76a: str          r0, [r5, #0x10]
0048e76c: mvn          r4, #0x102
0048e770: cbnz         r0, #0x48e776
0048e772: mov          r7, r4
0048e774: b            #0x48e784
0048e776: movs         r2, #0
0048e778: ldr          r3, [r5, #0x10]
0048e77a: strb         r2, [r3, r2]
0048e77c: adds         r2, r2, #1
0048e77e: cmp          r2, r6
0048e780: blo          #0x48e778
0048e782: movs         r7, #0
0048e784: movw         r3, #0x2030
0048e788: movt         r3, #0x5a
0048e78c: ldr          r2, [pc, #0x50] ; literal 0x7370694e
0048e78e: mov          r1, r6
0048e790: ldr          r3, [r3]
0048e792: mov.w        r0, #0x200
0048e796: blx          r3
0048e798: str          r0, [r5, #0x14]
0048e79a: cbnz         r0, #0x48e7a0
0048e79c: mov          r3, r4
0048e79e: b            #0x48e7ae
0048e7a0: movs         r1, #0
0048e7a2: ldr          r3, [r5, #0x14]
0048e7a4: strb         r1, [r3, r1]
0048e7a6: adds         r1, r1, #1
0048e7a8: cmp          r1, r6
0048e7aa: blo          #0x48e7a2
0048e7ac: movs         r3, #0
0048e7ae: orrs         r7, r3
0048e7b0: movw         r3, #0x2030
0048e7b4: movt         r3, #0x5a
0048e7b8: ldr          r2, [pc, #0x24] ; literal 0x7370694e
0048e7ba: mov          r1, r6
0048e7bc: ldr          r3, [r3]
0048e7be: mov.w        r0, #0x200
0048e7c2: blx          r3
0048e7c4: str          r0, [r5, #0x18]
0048e7c6: cbz          r0, #0x48e7d6
0048e7c8: movs         r2, #0
0048e7ca: ldr          r3, [r5, #0x18]
0048e7cc: strb         r2, [r2, r3]
0048e7ce: adds         r2, r2, #1
0048e7d0: cmp          r2, r6
0048e7d2: blo          #0x48e7ca
0048e7d4: movs         r4, #0
0048e7d6: orr.w        r0, r4, r7
0048e7da: pop.w        {r4, r5, r6, r7, fp, pc}
