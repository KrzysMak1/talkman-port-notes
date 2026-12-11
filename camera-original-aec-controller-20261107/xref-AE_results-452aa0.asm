00452a70: tbb          [pc, r1]
00452a74: lsrs         r5, r1, #0x14
00452a76: lsrs         r4, r0, #0x14
00452a78: asrs         r4, r0, #0x20
00452a7a: lsls         r4, r0, #0x10
00452a7c: ldrb.w       r3, [r2, #0x328]
00452a80: cbz          r3, #0x452a88
00452a82: ldr.w        r2, [r2, #0x394]
00452a86: b            #0x452a98
00452a88: ldr.w        r2, [r2, #0x38c]
00452a8c: b            #0x452a98
00452a8e: ldr.w        r2, [r2, #0x3a0]
00452a92: b            #0x452a98
00452a94: ldr.w        r2, [r2, #0x39c]
00452a98: ldr.w        r0, [r8, #0x14]
00452a9c: add.w        r1, r4, #0x120
00452aa0: bl           #0x48ee84
00452aa4: ldr.w        r2, [r8, #4]
00452aa8: ldrb.w       r3, [r2, #0x35]
00452aac: strb.w       r7, [r2, #0xb1]
00452ab0: strb         r7, [r2, #0x13]
00452ab2: cbz          r3, #0x452ab6
00452ab4: strb         r7, [r2, #0x13]
00452ab6: strb.w       r7, [r2, #0xaf]
