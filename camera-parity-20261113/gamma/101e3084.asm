101e3084: push.w       {r4, r5, r6, r7, fp, lr}
101e3088: add.w        fp, sp, #0x10
101e308c: sub          sp, #0x18
101e308e: mov          r6, r0
101e3090: ldr          r4, [r6, #0x34]
101e3092: movs         r5, #0
101e3094: mov          r7, r1
101e3096: cbz          r4, #0x101e30b0
101e3098: movs         r1, #1
101e309a: mov          r0, r4
101e309c: bl           #0x100a7ef8
101e30a0: cbz          r0, #0x101e30b0
101e30a2: ldrb.w       r3, [r4, #0x28]
101e30a6: mov          r5, r4
101e30a8: cbz          r3, #0x101e30b0
101e30aa: ldr          r3, [r4, #0x10]
101e30ac: adds         r3, r3, #1
101e30ae: str          r3, [r4, #0x10]
101e30b0: ldr          r3, [r7, #4]
101e30b2: str.w        r3, [r6, #0xc4]
101e30b6: ldrb         r3, [r7, #8]
101e30b8: strb.w       r3, [r6, #0xc8]
101e30bc: ldrb         r3, [r7, #9]
101e30be: strb.w       r3, [r6, #0xc9]
101e30c2: ldr          r3, [r7, #0xc]
101e30c4: str.w        r3, [r6, #0xcc]
101e30c8: ldr          r3, [r7, #0x10]
101e30ca: str.w        r3, [r6, #0xd0]
101e30ce: ldr          r3, [r7, #0x14]
101e30d0: str.w        r3, [r6, #0xd4]
101e30d4: ldr          r3, [r7, #0x18]
101e30d6: str.w        r3, [r6, #0xd8]
101e30da: ldr          r3, [r7, #0x1c]
101e30dc: str.w        r3, [r6, #0xdc]
101e30e0: ldr          r3, [r7, #0x20]
101e30e2: str.w        r3, [r6, #0xe0]
101e30e6: ldr          r3, [r7, #0x24]
101e30e8: str.w        r3, [r6, #0xe4]
101e30ec: ldr          r0, [r6, #0x34]
101e30ee: cbz          r0, #0x101e3112
101e30f0: ldrb.w       r3, [r0, #0x28]
101e30f4: cbz          r3, #0x101e3112
101e30f6: movs         r3, #0
101e30f8: str          r3, [sp, #0x10]
101e30fa: movs         r3, #2
101e30fc: str          r3, [sp, #0xc]
101e30fe: movs         r3, #0x28
101e3100: str          r3, [sp, #4]
101e3102: movs         r3, #0xb
101e3104: str          r3, [sp]
101e3106: movs         r3, #2
101e3108: movs         r2, #9
101e310a: movs         r1, #1
101e310c: str          r7, [sp, #8]
101e310e: bl           #0x100a6ed8
101e3112: cbz          r5, #0x101e3128
101e3114: ldrb.w       r3, [r5, #0x28]
101e3118: cbz          r3, #0x101e3120
101e311a: ldr          r3, [r5, #0x10]
101e311c: subs         r3, r3, #1
101e311e: str          r3, [r5, #0x10]
101e3120: movs         r0, #0
101e3122: add          sp, #0x18
101e3124: pop.w        {r4, r5, r6, r7, fp, pc}
101e3128: movs         r0, #0
101e312a: add          sp, #0x18
101e312c: pop.w        {r4, r5, r6, r7, fp, pc}
