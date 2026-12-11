101e2030: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
101e2034: add.w        fp, sp, #0x18
101e2038: sub          sp, #0x28
101e203a: ldr          r4, [r0, #0x34]
101e203c: movs         r6, #0
101e203e: mov          r7, r2
101e2040: mov          sb, r1
101e2042: mov          r8, r0
101e2044: cbz          r4, #0x101e205e
101e2046: movs         r1, #1
101e2048: mov          r0, r4
101e204a: bl           #0x100a7ef8
101e204e: cbz          r0, #0x101e205e
101e2050: ldrb.w       r3, [r4, #0x28]
101e2054: mov          r6, r4
101e2056: cbz          r3, #0x101e205e
101e2058: ldr          r3, [r4, #0x10]
101e205a: adds         r3, r3, #1
101e205c: str          r3, [r4, #0x10]
101e205e: cmp.w        sb, #0
101e2062: beq          #0x101e20da
101e2064: cbz          r7, #0x101e20da
101e2066: ldr.w        r3, [r8, #0x138]
101e206a: cbz          r3, #0x101e2070
101e206c: ldr          r5, [pc, #0xb0] ; 0xfffffefe
101e206e: b            #0x101e20dc
101e2070: cbz          r7, #0x101e20d4
101e2072: movw         r3, #0x60e0
101e2076: movt         r3, #0x1024
101e207a: mov          r0, r7
101e207c: ldr          r3, [r3]
101e207e: blx          r3
101e2080: mov          r4, r0
101e2082: cbz          r4, #0x101e20d4
101e2084: movw         r3, #0x60bc
101e2088: movt         r3, #0x1024
101e208c: mov          r2, r7
101e208e: mov          r1, sb
101e2090: ldr          r3, [r3]
101e2092: blx          r3
101e2094: strd         r4, r7, [r8, #0x138]
101e2098: ldr.w        r3, [r8, #0x30]
101e209c: movw         r1, #0x79e8
101e20a0: movt         r1, #0x102d
101e20a4: add          r2, sp, #0x20
101e20a6: ldr.w        r3, [r3, #0x348]
101e20aa: movs         r5, #0
101e20ac: mov          r0, r3
101e20ae: ldr          r3, [r3]
101e20b0: ldr          r3, [r3, #0x14]
101e20b2: blx          r3
101e20b4: cbnz         r0, #0x101e20dc
101e20b6: ldr          r4, [sp, #0x20]
101e20b8: movw         r1, #0x948c
101e20bc: movt         r1, #0x102d
101e20c0: mov.w        r3, #0x10000
101e20c4: mov          r0, r4
101e20c6: ldr          r4, [r4]
101e20c8: str          r3, [sp]
101e20ca: mov          r3, r7
101e20cc: ldr          r4, [r4, #0x74]
101e20ce: mov          r2, sb
101e20d0: blx          r4
101e20d2: b            #0x101e20dc
101e20d4: mvn          r5, #0x102
101e20d8: b            #0x101e20dc
101e20da: ldr          r5, [pc, #0x40] ; 0xfffffefa
101e20dc: ldr.w        r0, [r8, #0x34]
101e20e0: cbz          r0, #0x101e2106
101e20e2: ldrb.w       r3, [r0, #0x28]
101e20e6: cbz          r3, #0x101e2106
101e20e8: movs         r2, #2
101e20ea: movs         r3, #0xc
101e20ec: str          r2, [sp, #0x14]
101e20ee: str          r3, [sp, #8]
101e20f0: str          r2, [sp]
101e20f2: movs         r3, #3
101e20f4: movs         r2, #7
101e20f6: movs         r1, #1
101e20f8: str          r5, [sp, #0x18]
101e20fa: str.w        sb, [sp, #0x10]
101e20fe: str          r7, [sp, #0xc]
101e2100: str          r7, [sp, #4]
101e2102: bl           #0x100a6ed8
101e2106: mov          r0, r5
101e2108: cbz          r6, #0x101e2116
101e210a: ldrb.w       r3, [r6, #0x28]
101e210e: cbz          r3, #0x101e2116
101e2110: ldr          r3, [r6, #0x10]
101e2112: subs         r3, r3, #1
101e2114: str          r3, [r6, #0x10]
101e2116: add          sp, #0x28
101e2118: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
