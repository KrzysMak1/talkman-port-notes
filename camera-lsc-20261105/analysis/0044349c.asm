0044349c: push.w       {r1, r2, r3, r4, r5, r6, fp, lr}
004434a0: add.w        fp, sp, #0x18
004434a4: mov          r6, r0
004434a6: ldr          r4, [r6, #8]
004434a8: movs         r5, #0
004434aa: cbz          r4, #0x4434c4
004434ac: movs         r1, #0xd
004434ae: mov          r0, r4
004434b0: bl           #0x4458b8
004434b4: cbz          r0, #0x4434c4
004434b6: ldrb.w       r3, [r4, #0x28]
004434ba: mov          r5, r4
004434bc: cbz          r3, #0x4434c4
004434be: ldr          r3, [r4, #0x10]
004434c0: adds         r3, r3, #1
004434c2: str          r3, [r4, #0x10]
004434c4: ldr          r3, [r6, #4]
004434c6: ldr          r0, [r3, #0x18]
004434c8: bl           #0x48d610
004434cc: ldr          r4, [r0]
004434ce: ldr          r0, [r6, #8]
004434d0: cbz          r0, #0x4434e8
004434d2: ldrb.w       r3, [r0, #0x28]
004434d6: cbz          r3, #0x4434e8
004434d8: movs         r3, #0x24
004434da: str          r3, [sp]
004434dc: movs         r3, #1
004434de: movs         r2, #0xb3
004434e0: movs         r1, #0xd
004434e2: str          r4, [sp, #4]
004434e4: bl           #0x444990
004434e8: mov          r0, r4
004434ea: cbz          r5, #0x4434f8
004434ec: ldrb.w       r3, [r5, #0x28]
004434f0: cbz          r3, #0x4434f8
004434f2: ldr          r3, [r5, #0x10]
004434f4: subs         r3, r3, #1
004434f6: str          r3, [r5, #0x10]
004434f8: pop.w        {r1, r2, r3, r4, r5, r6, fp, pc}
