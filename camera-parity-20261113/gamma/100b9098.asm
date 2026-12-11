100b9098: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100b909c: add.w        fp, sp, #0x1c
100b90a0: bl           #0x10036108
100b90a4: sub          sp, #0x38
100b90a6: mov          r7, r0
100b90a8: ldr          r4, [r7, #0xc]
100b90aa: strd         r3, r2, [sp, #0x10]
100b90ae: ldrd         r8, sb, [r1]
100b90b2: mov          r0, r4
100b90b4: ldr          r4, [r4]
100b90b6: ldr          r3, [sp, #0x60]
100b90b8: mov          r5, r1
100b90ba: ldr          r4, [r4, #4]
100b90bc: str          r3, [sp, #0x18]
100b90be: movs         r6, #0
100b90c0: blx          r4
100b90c2: movw         sl, #0x7884
100b90c6: movt         sl, #0x102d
100b90ca: cbz          r0, #0x100b90e2
100b90cc: ldr          r4, [r0, #0x14]
100b90ce: cbz          r4, #0x100b90e2
100b90d0: ldr          r1, [r4]
100b90d2: mov          r2, r8
100b90d4: mov          r3, sb
100b90d6: ldr          r1, [r1, #0x28]
100b90d8: mov          r0, r4
100b90da: mov          r6, r4
100b90dc: str.w        sl, [sp]
100b90e0: blx          r1
100b90e2: ldrd         r2, r3, [sp, #0x14]
100b90e6: mov          r1, r5
100b90e8: mov          r0, r7
100b90ea: str          r3, [sp]
100b90ec: ldr          r3, [sp, #0x10]
100b90ee: bl           #0x100b9190
100b90f2: mov          r5, r0
100b90f4: cbz          r5, #0x100b9164
100b90f6: movs         r3, #0
100b90f8: add          r1, sp, #0x20
100b90fa: strb.w       r3, [sp, #0x20]
100b90fe: str.w        r3, [sp, #0x21]
100b9102: str.w        r3, [sp, #0x25]
100b9106: str.w        r3, [sp, #0x29]
100b910a: str.w        r3, [sp, #0x2d]
100b910e: strh.w       r3, [sp, #0x31]
100b9112: strb.w       r3, [sp, #0x33]
100b9116: bl           #0x100b7898
100b911a: ldr          r3, [r7, #0xc]
100b911c: cbz          r3, #0x100b9166
100b911e: mov          r0, r3
100b9120: ldr          r3, [r3]
100b9122: ldr          r3, [r3, #4]
100b9124: blx          r3
100b9126: cbz          r0, #0x100b9166
100b9128: ldr          r3, [r7, #0xc]
100b912a: mov          r0, r3
100b912c: ldr          r3, [r3]
100b912e: ldr          r3, [r3, #4]
100b9130: blx          r3
100b9132: ldr          r4, [r0, #4]
100b9134: cbz          r4, #0x100b9166
100b9136: add          r3, sp, #0x20
100b9138: mov          r0, r4
100b913a: ldr          r4, [r4]
100b913c: str          r3, [sp, #8]
100b913e: movw         r3, #0x7858
100b9142: movt         r3, #0x102d
100b9146: movw         r2, #0x76d0
100b914a: movt         r2, #0x102d
100b914e: movw         r1, #0x76e8
100b9152: movt         r1, #0x102d
100b9156: ldr          r4, [r4, #0xc]
100b9158: str          r3, [sp]
100b915a: mov.w        r3, #0x208
100b915e: str          r5, [sp, #4]
100b9160: blx          r4
100b9162: b            #0x100b9166
100b9164: movs         r5, #0
100b9166: cbz          r6, #0x100b9184
100b9168: ldr          r1, [r6]
100b916a: mov          r2, r8
100b916c: mov          r3, sb
100b916e: ldr          r1, [r1, #0x2c]
100b9170: mov          r0, r6
100b9172: str.w        sl, [sp]
100b9176: blx          r1
100b9178: mov          r0, r5
100b917a: add          sp, #0x38
100b917c: bl           #0x10036120
100b9180: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100b9184: mov          r0, r5
100b9186: add          sp, #0x38
100b9188: bl           #0x10036120
100b918c: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
