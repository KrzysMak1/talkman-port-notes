100ce8c8: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
100ce8cc: add.w        fp, sp, #0x18
100ce8d0: mov          r6, r0
100ce8d2: ldr          r3, [r6, #0x58]
100ce8d4: mov          r7, r1
100ce8d6: str          r7, [sp, #4]
100ce8d8: ldr          r3, [r3, #4]
100ce8da: cbz          r3, #0x100ce924
100ce8dc: movs         r2, #0
100ce8de: str          r2, [sp]
100ce8e0: add.w        r0, r3, #0x14
100ce8e4: ldr          r3, [r3, #0x14]
100ce8e6: mov          r2, sp
100ce8e8: add          r1, sp, #4
100ce8ea: ldr          r3, [r3, #0xc]
100ce8ec: blx          r3
100ce8ee: cmp          r0, #1
100ce8f0: bne          #0x100ce8f6
100ce8f2: ldr          r4, [sp]
100ce8f4: b            #0x100ce8f8
100ce8f6: movs         r4, #0
100ce8f8: movs         r5, #0
100ce8fa: cbz          r4, #0x100ce91a
100ce8fc: ldr          r3, [r4]
100ce8fe: mov          r0, r4
100ce900: ldr          r3, [r3]
100ce902: blx          r3
100ce904: cmp          r0, #6
100ce906: beq          #0x100ce910
100ce908: movw         r3, #0xfe9b
100ce90c: cmp          r0, r3
100ce90e: bne          #0x100ce91a
100ce910: str          r4, [r6, #0x54]
100ce912: str          r7, [r6, #0x60]
100ce914: mov          r0, r5
100ce916: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
100ce91a: mvn          r5, #0x106
100ce91e: mov          r0, r5
100ce920: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
100ce924: ldr          r0, [pc, #4] ; 0xfffffefe
100ce926: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
