00452ab2: cbz          r3, #0x452ab6
00452ab4: strb         r7, [r2, #0x13]
00452ab6: strb.w       r7, [r2, #0xaf]
00452aba: ldr.w        r2, [r8, #4]
00452abe: ldr          r3, [r2, #0x6c]
00452ac0: str.w        r7, [r2, #0x88]
00452ac4: adds         r3, r3, #1
00452ac6: str          r3, [r2, #0x6c]
00452ac8: ldrb.w       r3, [r2, #0xb4]
00452acc: cbz          r3, #0x452ad8
00452ace: ldr.w        r3, [r2, #0x84]
00452ad2: adds         r3, r3, #1
00452ad4: str.w        r3, [r2, #0x84]
00452ad8: ldr.w        r3, [r8, #0x14]
00452adc: ldr.w        r0, [r8, #4]
00452ae0: add.w        r1, r3, #8
00452ae4: bl           #0x4960f0
00452ae8: ldr.w        r3, [r8, #0x20]
00452aec: ldr.w        r0, [r8, #0x10]
00452af0: add.w        r2, r3, sb
00452af4: add.w        r1, r3, sl
00452af8: bl           #0x4929b4
00452afc: movs         r3, #0
00452afe: vldr         s0, [pc, #0x26c]
