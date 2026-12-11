1003228a: ldrh.w   r2, [r5, #0x52]
1003228e: ldrh.w   r3, [r5, #0x50]
10032292: movs     r6, #0
10032294: mul      r3, r2, r3
10032298: cmp      r3, #0
1003229a: ble      #0x10032326
1003229c: movs     r0, #0
1003229e: mov.w    lr, #4
100322a2: mov.w    sl, #2
100322a6: ldr      r3, [r5, #0x54]
100322a8: add.w    r4, r0, r0, lsl #1
100322ac: str.w    lr, [r3, r4, lsl #2]
100322b0: ldr      r2, [r5, #0x54]
100322b2: add.w    r1, r2, r4, lsl #2
100322b6: ldr      r0, [r1, #4]
100322b8: str.w    r8, [r0]
100322bc: ldr      r3, [r5, #0x54]
100322be: add.w    r2, r3, r4, lsl #2
100322c2: ldr      r1, [r2, #8]
100322c4: str.w    r8, [r1]
100322c8: ldr      r0, [r5, #0x54]
100322ca: add.w    r3, r0, r4, lsl #2
100322ce: ldr      r2, [r3, #4]
100322d0: str.w    sb, [r2, #4]
100322d4: ldr      r1, [r5, #0x54]
100322d6: add.w    r0, r1, r4, lsl #2
100322da: ldr      r3, [r0, #8]
100322dc: str.w    sl, [r3, #4]
100322e0: ldr      r2, [r5, #0x54]
100322e2: add.w    r1, r2, r4, lsl #2
100322e6: ldr      r0, [r1, #4]
100322e8: str.w    sl, [r0, #8]
100322ec: ldr      r3, [r5, #0x54]
100322ee: add.w    r2, r3, r4, lsl #2
100322f2: ldr      r1, [r2, #8]
100322f4: str.w    lr, [r1, #8]
100322f8: ldr      r0, [r5, #0x54]
100322fa: add.w    r3, r0, r4, lsl #2
100322fe: ldr      r2, [r3, #4]
10032300: movs     r3, #3
10032302: str      r3, [r2, #0xc]
10032304: ldr      r1, [r5, #0x54]
10032306: movs     r2, #6
10032308: add.w    r0, r1, r4, lsl #2
1003230c: ldr      r3, [r0, #8]
1003230e: str      r2, [r3, #0xc]
10032310: ldrh.w   r1, [r5, #0x52]
10032314: ldrh.w   r3, [r5, #0x50]
10032318: adds     r2, r6, #1
1003231a: uxth     r6, r2
1003231c: mul      r2, r1, r3
10032320: mov      r0, r6
10032322: cmp      r6, r2
10032324: blt      #0x100322a6
10032326: ldrh.w   r3, [r5, #0x50]
1003232a: movs     r4, #0
1003232c: cbz      r3, #0x10032358
1003232e: movs     r6, #0
10032330: ldrh     r2, [r5, #0x24]
10032332: ldrh.w   r3, [r5, #0x50]
10032336: mul      r1, r2, r4
1003233a: subs     r0, r3, #1
1003233c: cbnz     r0, #0x10032340
