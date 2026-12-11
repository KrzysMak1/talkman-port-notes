101af980: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
101af984: add.w        fp, sp, #0x18
101af988: mov          r6, r0
101af98a: ldr          r0, [r6, #4]
101af98c: mov          r7, r3
101af98e: movs         r5, #0
101af990: ldr          r4, [r0]
101af992: mov          r3, r1
101af994: cbz          r4, #0x101af99c
101af996: ldr          r0, [pc, #0x74] ; 0xfffffefe
101af998: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
101af99c: ldr          r1, [sp, #0x24]
101af99e: cmn.w        r1, #2
101af9a2: bge          #0x101af9aa
101af9a4: mvn          r1, #1
101af9a8: b            #0x101af9b0
101af9aa: cmp          r1, #2
101af9ac: ble          #0x101af9b0
101af9ae: movs         r1, #2
101af9b0: str          r3, [r0, #4]
101af9b2: ldr          r3, [r6, #4]
101af9b4: movw         r4, #0x6144
101af9b8: movt         r4, #0x1024
101af9bc: movs         r0, #0
101af9be: str          r2, [r3, #8]
101af9c0: ldr          r3, [r6, #4]
101af9c2: ldr          r4, [r4]
101af9c4: str          r7, [r3, #0xc]
101af9c6: ldr          r2, [r6, #4]
101af9c8: ldr          r3, [sp, #0x20]
101af9ca: str          r3, [r2, #0x10]
101af9cc: ldr          r3, [r6, #4]
101af9ce: movw         r2, #0xf959
101af9d2: movt         r2, #0x101a
101af9d6: str          r1, [r3, #0x14]
101af9d8: movs         r3, #0
101af9da: str          r3, [sp, #4]
101af9dc: str          r3, [sp]
101af9de: ldr          r3, [r6, #4]
101af9e0: movs         r1, #0
101af9e2: adds         r3, r3, #4
101af9e4: blx          r4
101af9e6: ldr          r3, [r6, #4]
101af9e8: str          r0, [r3]
101af9ea: ldr          r3, [r6, #4]
101af9ec: ldr          r0, [r3]
101af9ee: cbz          r0, #0x101afa00
101af9f0: ldr          r1, [r3, #0x14]
101af9f2: movw         r3, #0x6138
101af9f6: movt         r3, #0x1024
101af9fa: ldr          r3, [r3]
101af9fc: blx          r3
101af9fe: cbnz         r0, #0x101afa04
101afa00: mvn          r5, #0x104
101afa04: mov          r0, r5
101afa06: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
