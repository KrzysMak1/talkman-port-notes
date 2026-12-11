00490204: push.w       {r4, r5, r6, r7, fp, lr}
00490208: add.w        fp, sp, #0x10
0049020c: sub          sp, #0x30
0049020e: ldr          r7, [r0, #8]
00490210: mov          r6, sp
00490212: mov          lr, r0
00490214: add.w        r5, r7, #0x6c
00490218: ldm          r5!, {r1, r2, r3, r4}
0049021a: stm          r6!, {r1, r2, r3, r4}
0049021c: ldm          r5!, {r1, r2, r3, r4}
0049021e: stm          r6!, {r1, r2, r3, r4}
00490220: ldm          r5!, {r1, r2, r3, r4}
00490222: mov          r5, sp
00490224: stm          r6!, {r1, r2, r3, r4}
00490226: add.w        r4, r7, #0x9c
0049022a: ldr          r3, [sp]
0049022c: str          r3, [r0, #0x10]
0049022e: ldr          r3, [sp, #4]
00490230: str          r3, [r0, #0x14]
00490232: ldr          r3, [sp, #8]
00490234: str          r3, [r0, #0x18]
00490236: ldr          r3, [sp, #0xc]
00490238: str          r3, [r0, #0x1c]
0049023a: ldr          r3, [sp, #0x10]
0049023c: str          r3, [r0, #0x20]
0049023e: ldr          r3, [sp, #0x14]
00490240: str          r3, [r0, #0x24]
00490242: ldr          r3, [sp, #0x18]
00490244: str          r3, [r0, #0x28]
00490246: ldr          r3, [sp, #0x1c]
00490248: str          r3, [r0, #0x2c]
0049024a: ldr          r3, [sp, #0x20]
0049024c: str          r3, [r0, #0x30]
0049024e: ldm          r4!, {r0, r1, r2, r3}
00490250: stm          r5!, {r0, r1, r2, r3}
00490252: ldm          r4!, {r0, r1, r2, r3}
00490254: stm          r5!, {r0, r1, r2, r3}
00490256: ldm          r4!, {r0, r1, r2, r3}
00490258: stm          r5!, {r0, r1, r2, r3}
0049025a: add.w        r0, lr, #0xc
0049025e: ldr          r3, [sp]
00490260: str.w        r3, [lr, #0x38]
00490264: ldr          r3, [sp, #4]
00490266: str.w        r3, [lr, #0x3c]
0049026a: ldr          r3, [sp, #8]
0049026c: str.w        r3, [lr, #0x40]
00490270: ldr          r3, [sp, #0xc]
00490272: str.w        r3, [lr, #0x44]
00490276: ldr          r3, [sp, #0x10]
00490278: str.w        r3, [lr, #0x48]
0049027c: ldr          r3, [sp, #0x14]
0049027e: str.w        r3, [lr, #0x4c]
00490282: ldr          r3, [sp, #0x18]
00490284: str.w        r3, [lr, #0x50]
00490288: ldr          r3, [sp, #0x1c]
0049028a: str.w        r3, [lr, #0x54]
0049028e: ldr          r3, [sp, #0x20]
00490290: str.w        r3, [lr, #0x58]
00490294: ldr.w        r3, [r7, #0x154]
00490298: str.w        r3, [lr, #0x238]
0049029c: ldr.w        r3, [r7, #0x158]
004902a0: str.w        r3, [lr, #0x23c]
004902a4: ldr.w        r3, [r7, #0x15c]
004902a8: str.w        r3, [lr, #0x240]
004902ac: add          sp, #0x30
004902ae: pop.w        {r4, r5, r6, r7, fp, pc}
