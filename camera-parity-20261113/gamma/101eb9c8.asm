101eb9c8: push.w       {r4, r5, r6, r7, fp, lr}
101eb9cc: add.w        fp, sp, #0x10
101eb9d0: bl           #0x10036108
101eb9d4: sub          sp, #0xac
101eb9d6: mov          r5, r0
101eb9d8: ldr          r3, [r5, #0x10]
101eb9da: mov          r7, r1
101eb9dc: cbnz         r3, #0x101eb9ea
101eb9de: movs         r0, #0
101eb9e0: add          sp, #0xac
101eb9e2: bl           #0x10036120
101eb9e6: pop.w        {r4, r5, r6, r7, fp, pc}
101eb9ea: movs         r3, #0
101eb9ec: str          r3, [r7]
101eb9ee: ldr          r3, [r5, #0x10]
101eb9f0: movs         r6, #0
101eb9f2: mov          r0, r3
101eb9f4: ldr          r3, [r3]
101eb9f6: ldr          r3, [r3]
101eb9f8: blx          r3
101eb9fa: cbz          r0, #0x101eba4a
101eb9fc: ldr          r3, [r5, #0x10]
101eb9fe: mov          r1, r6
101eba00: mov          r0, r3
101eba02: ldr          r3, [r3]
101eba04: ldr          r2, [r3, #0x1c]
101eba06: blx          r2
101eba08: ldr          r3, [r0]
101eba0a: mov          r1, sp
101eba0c: mov          r0, r3
101eba0e: ldr          r3, [r3]
101eba10: ldr          r2, [r3, #0xc]
101eba12: blx          r2
101eba14: cmp          r0, #0
101eba16: bne          #0x101eb9e0
101eba18: ldr          r4, [sp]
101eba1a: movs         r1, #0
101eba1c: cbz          r4, #0x101eba2c
101eba1e: mov          r2, sp
101eba20: mov          r0, r4
101eba22: ldr          r3, [r2, #0x10]
101eba24: adds         r2, #0xc
101eba26: add          r1, r3
101eba28: subs         r0, r0, #1
101eba2a: bne          #0x101eba22
101eba2c: ldr          r3, [r7]
101eba2e: add.w        r2, r4, r4, lsl #1
101eba32: adds         r6, r6, #1
101eba34: add.w        r2, r3, r2, lsl #2
101eba38: add          r1, r2
101eba3a: str          r1, [r7]
101eba3c: ldr          r3, [r5, #0x10]
101eba3e: mov          r0, r3
101eba40: ldr          r3, [r3]
101eba42: ldr          r2, [r3]
101eba44: blx          r2
101eba46: cmp          r6, r0
101eba48: blo          #0x101eb9fc
101eba4a: movs         r0, #0
101eba4c: add          sp, #0xac
101eba4e: bl           #0x10036120
101eba52: pop.w        {r4, r5, r6, r7, fp, pc}
