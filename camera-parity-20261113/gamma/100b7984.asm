100b7984: push.w       {r3, r4, r5, r6, fp, lr}
100b7988: add.w        fp, sp, #0x10
100b798c: movw         r3, #0x60e0
100b7990: movt         r3, #0x1024
100b7994: mov          r6, r0
100b7996: movs         r0, #0x1c
100b7998: ldr          r3, [r3]
100b799a: blx          r3
100b799c: mov          r4, r0
100b799e: cbz          r4, #0x100b7a0a
100b79a0: movw         r3, #0x7a80
100b79a4: movt         r3, #0x102d
100b79a8: adds         r0, #8
100b79aa: str          r3, [r4]
100b79ac: movs         r3, #0
100b79ae: strd         r3, r3, [r4, #4]
100b79b2: strd         r3, r3, [r4, #0xc]
100b79b6: strd         r3, r3, [r4, #0x14]
100b79ba: bl           #0x100c4ae0
100b79be: mov          r5, r0
100b79c0: cbnz         r5, #0x100b79e2
100b79c2: ldr          r3, [r4, #8]
100b79c4: mov          r0, r3
100b79c6: ldr          r3, [r3]
100b79c8: ldr          r3, [r3, #0x34]
100b79ca: blx          r3
100b79cc: str          r0, [r4, #0xc]
100b79ce: cbnz         r0, #0x100b79d6
100b79d0: mvn          r5, #0x104
100b79d4: b            #0x100b79e2
100b79d6: bl           #0x100baa30
100b79da: str          r0, [r4, #0x18]
100b79dc: cbnz         r0, #0x100b7a00
100b79de: mvn          r5, #0x102
100b79e2: ldr          r3, [r4]
100b79e4: movs         r1, #0
100b79e6: mov          r0, r4
100b79e8: ldr          r3, [r3]
100b79ea: blx          r3
100b79ec: movw         r3, #0x6010
100b79f0: movt         r3, #0x1024
100b79f4: mov          r0, r4
100b79f6: ldr          r3, [r3]
100b79f8: blx          r3
100b79fa: mov          r0, r5
100b79fc: pop.w        {r3, r4, r5, r6, fp, pc}
100b7a00: movs         r5, #0
100b7a02: mov          r0, r5
100b7a04: str          r4, [r6]
100b7a06: pop.w        {r3, r4, r5, r6, fp, pc}
100b7a0a: mvn          r0, #0x102
100b7a0e: pop.w        {r3, r4, r5, r6, fp, pc}
