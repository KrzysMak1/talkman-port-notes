00452a2a: ldrb.w       r3, [r2, #0xb5]
00452a2e: cbz          r3, #0x452a34
00452a30: movs         r3, #1
00452a32: strb         r3, [r2, #0x14]
00452a34: ldr.w        r3, [r8, #0x1c]
00452a38: movw         r0, #0xfb94
00452a3c: movt         r0, #0x57
00452a40: add.w        r1, r3, #0xa4
00452a44: bl           #0x442b80
00452a48: ldr.w        r0, [r8, #0x20]
00452a4c: add.w        r3, r2, #8
00452a50: str          r3, [sp]
00452a52: str          r1, [sp, #4]
00452a54: mov          r3, r6
00452a56: adds         r2, r4, #4
00452a58: mov          r1, r5
00452a5a: bl           #0x4891b0
00452a5e: ldr.w        r3, [r8, #4]
00452a62: ldr.w        r4, [r8, #0x20]
00452a66: ldr.w        r2, [r8, #0x18]
00452a6a: ldr          r1, [r3, #0x3c]
00452a6c: cmp          r1, #7
00452a6e: bhi          #0x452a94
00452a70: tbb          [pc, r1]
