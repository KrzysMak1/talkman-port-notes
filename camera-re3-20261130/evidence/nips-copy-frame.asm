004929b4: push.w   {fp, lr}
004929b8: mov      fp, sp
004929ba: ldr.w    r3, [r1, #0x90]
004929be: str.w    r3, [r0, #0x9f0]
004929c2: ldr.w    r3, [r1, #0x94]
004929c6: str.w    r3, [r0, #0x9f4]
004929ca: ldr.w    r3, [r1, #0x98]
004929ce: str.w    r3, [r0, #0x9f8]
004929d2: ldr.w    r3, [r1, #0x9c]
004929d6: str.w    r3, [r0, #0x9fc]
004929da: ldr.w    r3, [r1, #0xa0]
004929de: str.w    r3, [r0, #0xa00]
004929e2: ldr.w    r3, [r1, #0xa4]
004929e6: str.w    r3, [r0, #0xa04]
004929ea: ldr.w    r3, [r1, #0xb8]
004929ee: str.w    r3, [r0, #0xa08]
004929f2: ldr.w    r3, [r1, #0xbc]
004929f6: str.w    r3, [r0, #0xa0c]
004929fa: ldr.w    r3, [r1, #0xc0]
004929fe: str.w    r3, [r0, #0xa10]
00492a02: ldr.w    r3, [r2, #0x90]
00492a06: str.w    r3, [r0, #0x9cc]
00492a0a: ldr.w    r3, [r2, #0x94]
00492a0e: str.w    r3, [r0, #0x9d0]
00492a12: ldr.w    r3, [r2, #0x98]
00492a16: str.w    r3, [r0, #0x9d4]
00492a1a: ldr.w    r3, [r2, #0x9c]
00492a1e: str.w    r3, [r0, #0x9d8]
00492a22: ldr.w    r3, [r2, #0xa0]
00492a26: str.w    r3, [r0, #0x9dc]
00492a2a: ldr.w    r3, [r2, #0xa4]
00492a2e: str.w    r3, [r0, #0x9e0]
00492a32: ldr.w    r3, [r2, #0xb8]
00492a36: str.w    r3, [r0, #0x9e4]
00492a3a: ldr.w    r3, [r2, #0xbc]
00492a3e: str.w    r3, [r0, #0x9e8]
00492a42: ldr.w    r3, [r2, #0xc0]
00492a46: str.w    r3, [r0, #0x9ec]
00492a4a: movs     r0, #0
00492a4c: pop.w    {fp, pc}
00492a50: push.w   {r4, r5, r6, r7, fp, lr}
00492a54: add.w    fp, sp, #0x10
00492a58: mov      r5, r3
00492a5a: movs     r3, #0
00492a5c: mov      r6, r2
00492a5e: strb     r3, [r5]
00492a60: ldr      r4, [r1]
00492a62: ldr      r0, [r6, #4]
00492a64: movs     r7, #1
00492a66: cmp      r4, r0
00492a68: beq      #0x492a6c
00492a6a: strb     r7, [r5]
00492a6c: ldr      r4, [r1, #4]
00492a6e: ldr      r0, [r6, #8]
00492a70: cmp      r4, r0
00492a72: beq      #0x492a76
00492a74: strb     r7, [r5]
00492a76: ldr      r4, [r1, #0x10]
00492a78: ldr      r0, [r6, #0x14]
00492a7a: cmp      r4, r0
00492a7c: beq      #0x492a80
00492a7e: strb     r7, [r5]
00492a80: ldr      r2, [r1, #0xc]
00492a82: ldr      r3, [r6, #0x10]
00492a84: cmp      r2, r3
00492a86: beq      #0x492a8a
00492a88: strb     r7, [r5]
00492a8a: ldr      r2, [r1, #8]
00492a8c: ldr      r3, [r6, #0xc]
00492a8e: cmp      r2, r3
00492a90: beq      #0x492a94
00492a92: strb     r7, [r5]
00492a94: ldrsh.w  r2, [r1, #0x14]
00492a98: ldrsh.w  r3, [r6, #0x18]
00492a9c: cmp      r2, r3
00492a9e: beq      #0x492aa2
00492aa0: strb     r7, [r5]
00492aa2: ldrb     r2, [r1, #0x16]
00492aa4: ldrb     r3, [r6, #0x1a]
00492aa6: cmp      r2, r3
00492aa8: beq      #0x492aac
00492aaa: strb     r7, [r5]
00492aac: ldrb.w   r2, [r1, #0x26]
00492ab0: ldrb.w   r3, [r6, #0x2a]
00492ab4: cmp      r2, r3
00492ab6: beq      #0x492aba
00492ab8: strb     r7, [r5]
00492aba: ldrsb.w  r2, [r1, #0x1c]
00492abe: ldrsb.w  r3, [r6, #0x20]
00492ac2: cmp      r2, r3
00492ac4: beq      #0x492ac8
00492ac6: strb     r7, [r5]
00492ac8: ldr      r2, [r1, #0x18]
00492aca: ldr      r3, [r6, #0x1c]
00492acc: cmp      r2, r3
00492ace: beq      #0x492ad2
00492ad0: strb     r7, [r5]
00492ad2: pop.w    {r4, r5, r6, r7, fp, pc}
00492ad6: movs     r0, r0
00492ad8: push.w   {r2, r3, r4, r5, fp, lr}
00492adc: add.w    fp, sp, #0x10
00492ae0: mov      r4, r1
00492ae2: ldr      r3, [r4, #8]
