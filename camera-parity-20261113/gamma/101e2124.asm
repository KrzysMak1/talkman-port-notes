101e2124: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
101e2128: add.w        fp, sp, #0x18
101e212c: sub          sp, #0x28
101e212e: mov          r6, r0
101e2130: ldr          r4, [r6, #0x34]
101e2132: movs         r7, #0
101e2134: mov          r8, r2
101e2136: mov          sb, r1
101e2138: cbz          r4, #0x101e2152
101e213a: movs         r1, #1
101e213c: mov          r0, r4
101e213e: bl           #0x100a7ef8
101e2142: cbz          r0, #0x101e2152
101e2144: ldrb.w       r3, [r4, #0x28]
101e2148: mov          r7, r4
101e214a: cbz          r3, #0x101e2152
101e214c: ldr          r3, [r4, #0x10]
101e214e: adds         r3, r3, #1
101e2150: str          r3, [r4, #0x10]
101e2152: cmp.w        sb, #0
101e2156: beq          #0x101e21d4
101e2158: cmp.w        r8, #0
101e215c: beq          #0x101e21d4
101e215e: ldr.w        r3, [r6, #0x128]
101e2162: cbz          r3, #0x101e2168
101e2164: ldr          r5, [pc, #0xb4] ; 0xfffffefe
101e2166: b            #0x101e21d6
101e2168: ldr.w        r0, [r6, #0x118]
101e216c: mov          r2, r8
101e216e: mov          r1, sb
101e2170: bl           #0x1019f23c
101e2174: mov          r5, r0
101e2176: cbnz         r5, #0x101e21d6
101e2178: ldr.w        r3, [r6, #0x118]
101e217c: ldr          r3, [r3, #4]
101e217e: cbz          r3, #0x101e219a
101e2180: movw         r0, #0xac98
101e2184: movt         r0, #0x102e
101e2188: adds         r1, r3, #4
101e218a: bl           #0x1003fda0
101e218e: cmn.w        r3, #4
101e2192: beq          #0x101e219a
101e2194: ldr          r3, [r3, #8]
101e2196: str.w        r3, [r6, #0x128]
101e219a: cbnz         r5, #0x101e21d6
101e219c: ldr          r3, [r6, #0x30]
101e219e: movw         r1, #0x79e8
101e21a2: movt         r1, #0x102d
101e21a6: add          r2, sp, #0x20
101e21a8: ldr.w        r3, [r3, #0x348]
101e21ac: mov          r0, r3
101e21ae: ldr          r3, [r3]
101e21b0: ldr          r3, [r3, #0x14]
101e21b2: blx          r3
101e21b4: cbnz         r0, #0x101e21d6
101e21b6: ldr          r4, [sp, #0x20]
101e21b8: movw         r1, #0x9488
101e21bc: movt         r1, #0x102d
101e21c0: mov.w        r3, #0x10000
101e21c4: mov          r0, r4
101e21c6: ldr          r4, [r4]
101e21c8: str          r3, [sp]
101e21ca: mov          r3, r8
101e21cc: ldr          r4, [r4, #0x74]
101e21ce: mov          r2, sb
101e21d0: blx          r4
101e21d2: b            #0x101e21d6
101e21d4: ldr          r5, [pc, #0x40] ; 0xfffffefa
101e21d6: ldr          r0, [r6, #0x34]
101e21d8: cbz          r0, #0x101e2202
101e21da: ldrb.w       r3, [r0, #0x28]
101e21de: cbz          r3, #0x101e2202
101e21e0: movs         r2, #2
101e21e2: movs         r3, #0xc
101e21e4: str          r2, [sp, #0x14]
101e21e6: str          r3, [sp, #8]
101e21e8: str          r2, [sp]
101e21ea: movs         r3, #3
101e21ec: movs         r2, #8
101e21ee: movs         r1, #1
101e21f0: str          r5, [sp, #0x18]
101e21f2: str.w        sb, [sp, #0x10]
101e21f6: str.w        r8, [sp, #0xc]
101e21fa: str.w        r8, [sp, #4]
101e21fe: bl           #0x100a6ed8
101e2202: mov          r0, r5
101e2204: cbz          r7, #0x101e2212
101e2206: ldrb.w       r3, [r7, #0x28]
101e220a: cbz          r3, #0x101e2212
101e220c: ldr          r3, [r7, #0x10]
101e220e: subs         r3, r3, #1
101e2210: str          r3, [r7, #0x10]
101e2212: add          sp, #0x28
101e2214: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
