0052e6e0: push.w       {r4, r5, r6, r7, r8, fp, lr}
0052e6e4: add.w        fp, sp, #0x14
0052e6e8: sub          sp, #0x1c
0052e6ea: mov          r6, r1
0052e6ec: movs         r5, #0
0052e6ee: mov          r7, r0
0052e6f0: cbnz         r6, #0x52e6f6
0052e6f2: movs         r5, #0x14
0052e6f4: b            #0x52e7c0
0052e6f6: ldr.w        r8, [pc, #0xf0] ; literal 0x610770
0052e6fa: ldrb.w       r3, [r8]
0052e6fe: cbz          r3, #0x52e72a
0052e700: ldr          r4, [r6]
0052e702: movw         r3, #0x36f4
0052e706: ldrb.w       r3, [r8, r3]
0052e70a: ldr          r4, [r4, #4]
0052e70c: ldr          r1, [pc, #0xb8] ; literal 0x8150000a
0052e70e: movs         r2, #1
0052e710: mov          r0, r6
0052e712: blx          r4
0052e714: ldr          r3, [r6]
0052e716: ldr          r1, [pc, #0xb0] ; literal 0x8150000a
0052e718: movs         r2, #1
0052e71a: ldr          r3, [r3, #0xc]
0052e71c: mov          r0, r6
0052e71e: blx          r3
0052e720: movw         r3, #0x36f6
0052e724: add.w        r1, r8, r3
0052e728: b            #0x52e7b6
0052e72a: ldr          r4, [r7]
0052e72c: movs         r3, #0
0052e72e: strd         r3, r3, [sp, #0x10]
0052e732: str          r3, [sp, #0x18]
0052e734: ldr          r4, [r4]
0052e736: mov          r3, r2
0052e738: ldr          r2, [pc, #0xa8] ; literal 0x1030000f
0052e73a: add          r1, sp, #0x10
0052e73c: mov          r0, r7
0052e73e: blx          r4
0052e740: cbnz         r0, #0x52e7c0
0052e742: ldr          r3, [r7]
0052e744: add          r1, sp, #0x10
0052e746: mov          r0, r7
0052e748: ldr          r3, [r3, #4]
0052e74a: blx          r3
0052e74c: ldr          r4, [r6]
0052e74e: ldr          r1, [pc, #0x78] ; literal 0x8150000a
0052e750: mov          r8, r0
0052e752: ldr          r4, [r4, #4]
0052e754: mov          r3, r0
0052e756: movs         r2, #1
0052e758: mov          r0, r6
0052e75a: blx          r4
0052e75c: mov          r5, r0
0052e75e: cbnz         r5, #0x52e7c0
0052e760: cmp.w        r8, #0
0052e764: beq          #0x52e7c0
0052e766: ldr          r3, [r7]
0052e768: add          r1, sp, #0x10
0052e76a: mov          r0, r7
0052e76c: ldr          r3, [r3, #8]
0052e76e: blx          r3
0052e770: ldr          r1, [pc, #0x6c] ; literal 0x590038 Gamma updateNeeded = %d
0052e772: mov          r4, r0
0052e774: ldr          r0, [pc, #0x64] ; literal 0x5ef884
0052e776: mov          r2, r4
0052e778: bl           #0x426700
0052e77c: cbz          r4, #0x52e7c0
0052e77e: movs         r3, #0
0052e780: str          r3, [sp, #8]
0052e782: add          r3, sp, #8
0052e784: ldr          r4, [r7]
0052e786: str          r3, [sp, #4]
0052e788: mov.w        r3, #0xc00
0052e78c: ldr          r2, [pc, #0x48] ; literal 0x1040001a
0052e78e: ldr          r4, [r4, #0xc]
0052e790: str          r3, [sp]
0052e792: ldr          r3, [pc, #0x40] ; literal 0x1050000e
0052e794: add          r1, sp, #0x10
0052e796: mov          r0, r7
0052e798: blx          r4
0052e79a: cbz          r0, #0x52e7a8
0052e79c: ldr          r1, [pc, #0x30] ; literal 0x590140 Autotuner: EGammaCorrection GetBlockConfig(EConfig_GammaCorrection) FAILED!!!
0052e79e: ldr          r0, [pc, #0x2c] ; literal 0x5ef594
0052e7a0: bl           #0x426700
0052e7a4: movs         r5, #1
0052e7a6: b            #0x52e7c0
0052e7a8: ldr          r3, [r6]
0052e7aa: ldr          r1, [pc, #0x1c] ; literal 0x8150000a
0052e7ac: movs         r2, #1
0052e7ae: ldr          r3, [r3, #0xc]
0052e7b0: mov          r0, r6
0052e7b2: blx          r3
0052e7b4: ldr          r1, [sp, #8]
0052e7b6: ldr          r3, [r6]
0052e7b8: mov          r0, r6
0052e7ba: ldr          r3, [r3, #0x44]
0052e7bc: blx          r3
0052e7be: mov          r5, r0
0052e7c0: mov          r0, r5
0052e7c2: add          sp, #0x1c
0052e7c4: pop.w        {r4, r5, r6, r7, r8, fp, pc}
