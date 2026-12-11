00537cc0: push.w   {r4, r5, r6, r7, fp, lr}
00537cc4: add.w    fp, sp, #0x10
00537cc8: ldr      r3, [pc, #0xd0] ; =005e2e28 .rdata:005e2e28
00537cca: mov      r5, r0
00537ccc: movs     r6, #1
00537cce: str      r3, [r5, #4]
00537cd0: ldr      r3, [pc, #0xc4] ; =005f21c8 .rdata:005f21c8
00537cd2: movs     r7, #0
00537cd4: adds     r0, #0x38
00537cd6: str      r3, [r5]
00537cd8: ldr      r3, [pc, #0xb8] ; =005f230c .rdata:005f230c
00537cda: mov      r4, r2
00537cdc: strb     r6, [r5, #0xc]
00537cde: str      r3, [r5, #4]
00537ce0: movs     r3, #2
00537ce2: str      r3, [r5, #8]
00537ce4: strd     r1, r7, [r5, #0x10]
00537ce8: strd     r7, r7, [r5, #0x18]
00537cec: strd     r7, r7, [r5, #0x20]
00537cf0: str      r7, [r5, #0x28]
00537cf2: bl       #0x4565d4
00537cf6: add.w    r0, r5, #0x240
00537cfa: bl       #0x43f220
00537cfe: add.w    r0, r5, #0x298
00537d02: bl       #0x43e6fc
00537d06: add.w    r0, r5, #0x398
00537d0a: movs     r2, #0xf8
00537d0c: movs     r1, #0
00537d0e: strb.w   r7, [r5, #0x490]
00537d12: str.w    r7, [r5, #0x494]
00537d16: str.w    r7, [r5, #0x498]
00537d1a: str.w    r7, [r5, #0x49c]
00537d1e: str      r7, [r4]
00537d20: strd     r7, r7, [r5, #0x308]
00537d24: strd     r7, r7, [r5, #0x310]
00537d28: str.w    r7, [r5, #0x238]
00537d2c: bl       #0x401040
00537d30: add.w    r0, r5, #0x31c
00537d34: movs     r2, #0x3c
00537d36: movs     r1, #0
00537d38: bl       #0x401040
00537d3c: add.w    r0, r5, #0x358
00537d40: movs     r2, #0x3c
00537d42: movs     r1, #0
00537d44: bl       #0x401040
00537d48: movs     r3, #0x64
00537d4a: add.w    r0, r5, #0x4a0
00537d4e: movs     r2, #0x40
00537d50: movs     r1, #0
00537d52: strb.w   r3, [r5, #0x35c]
00537d56: str.w    r7, [r5, #0x48c]
00537d5a: strb.w   r7, [r5, #0x491]
00537d5e: strb.w   r7, [r5, #0x492]
00537d62: strb.w   r6, [r5, #0x318]
00537d66: bl       #0x401040
00537d6a: add.w    r0, r5, #0x4e0
00537d6e: movs     r2, #0x40
00537d70: movs     r1, #0
00537d72: bl       #0x401040
00537d76: add.w    r0, r5, #0x520
00537d7a: mov.w    r2, #0x230
00537d7e: movs     r1, #0
00537d80: bl       #0x401040
00537d84: str.w    r7, [r5, #0x820]
00537d88: str.w    r7, [r5, #0x824]
00537d8c: mov      r0, r5
00537d8e: pop.w    {r4, r5, r6, r7, fp, pc}
