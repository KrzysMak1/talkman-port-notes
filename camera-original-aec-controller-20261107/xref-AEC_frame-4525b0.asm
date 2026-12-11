00452580: ldrb.w       r3, [r2, #0xb5]
00452584: cbz          r3, #0x45258a
00452586: movs         r3, #1
00452588: strb         r3, [r2, #0x14]
0045258a: ldr.w        r3, [r8, #0x1c]
0045258e: movw         r0, #0xfb94
00452592: movt         r0, #0x57
00452596: add.w        r5, r2, #8
0045259a: add.w        r1, r3, #0xa4
0045259e: bl           #0x442b80
004525a2: ldr.w        r0, [r8, #0x20]
004525a6: str          r1, [sp, #4]
004525a8: mov          r3, r7
004525aa: adds         r2, r4, #4
004525ac: mov          r1, r6
004525ae: str          r5, [sp]
004525b0: bl           #0x4891b0
004525b4: ldr.w        r4, [r8, #0x20]
004525b8: ldr.w        r2, [r8, #0x40]
004525bc: ldr.w        r3, [r4, #0x184]
004525c0: str          r3, [r2, #0x7c]
004525c2: ldr.w        r3, [r4, #0x188]
004525c6: str.w        r3, [r2, #0x80]
004525ca: ldr.w        r3, [r4, #0x18c]
