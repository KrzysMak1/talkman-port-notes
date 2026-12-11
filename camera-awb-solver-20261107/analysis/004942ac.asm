004942ac: push.w       {r4, r5, r6, r7, fp, lr}
004942b0: add.w        fp, sp, #0x10
004942b4: ldr.w        r3, [r0, #0xd0]
004942b8: add.w        r5, r0, #0x110
004942bc: add.w        r6, r0, #0x6c8
004942c0: str.w        r3, [r0, #0x6a8]
004942c4: ldr.w        r3, [r0, #0xd4]
004942c8: mov          r7, r0
004942ca: str.w        r3, [r0, #0x6ac]
004942ce: ldr.w        r3, [r0, #0xd8]
004942d2: str.w        r3, [r0, #0x6b0]
004942d6: ldr.w        r3, [r0, #0xb0]
004942da: str.w        r3, [r0, #0x6b8]
004942de: ldr.w        r3, [r0, #0xb4]
004942e2: str.w        r3, [r0, #0x6bc]
004942e6: ldr.w        r3, [r0, #0xb8]
004942ea: str.w        r3, [r0, #0x6c0]
004942ee: ldm          r5!, {r1, r2, r3, r4}
004942f0: stm          r6!, {r1, r2, r3, r4}
004942f2: ldm          r5!, {r1, r2, r3, r4}
004942f4: stm          r6!, {r1, r2, r3, r4}
004942f6: add.w        r4, r7, #0x178
004942fa: ldm          r5!, {r0, r1, r2, r3}
004942fc: stm          r6!, {r0, r1, r2, r3}
004942fe: ldm          r5!, {r0, r1, r2, r3}
00494300: stm          r6!, {r0, r1, r2, r3}
00494302: ldm          r5!, {r0, r1, r2, r3}
00494304: stm          r6!, {r0, r1, r2, r3}
00494306: ldm          r5!, {r0, r1, r2, r3}
00494308: stm          r6!, {r0, r1, r2, r3}
0049430a: ldm          r5!, {r2, r3}
0049430c: add.w        r5, r7, #0x760
00494310: stm          r6!, {r2, r3}
00494312: ldm          r4!, {r0, r1, r2, r3}
00494314: stm          r5!, {r0, r1, r2, r3}
00494316: ldm          r4!, {r0, r1, r2, r3}
00494318: stm          r5!, {r0, r1, r2, r3}
0049431a: ldm          r4!, {r0, r1, r2, r3}
0049431c: stm          r5!, {r0, r1, r2, r3}
0049431e: ldm          r4!, {r0, r1, r2, r3}
00494320: stm          r5!, {r0, r1, r2, r3}
00494322: ldm          r4!, {r0, r1, r2, r3}
00494324: stm          r5!, {r0, r1, r2, r3}
00494326: ldm          r4!, {r0, r1, r2, r3}
00494328: stm          r5!, {r0, r1, r2, r3}
0049432a: ldm          r4!, {r2, r3}
0049432c: stm          r5!, {r2, r3}
0049432e: ldr          r3, [r7, #0x48]
00494330: ldr          r2, [r7, #0x50]
00494332: str.w        r3, [r7, #0x730]
00494336: ldr          r3, [r7, #0x4c]
00494338: str.w        r2, [r7, #0x738]
0049433c: mul          r3, r2, r3
00494340: ldr.w        r2, [r7, #0x84]
00494344: asrs         r3, r3, #8
00494346: str.w        r3, [r7, #0x734]
0049434a: ldr.w        r3, [r7, #0xf0]
0049434e: str.w        r2, [r7, #0x7d0]
00494352: str.w        r3, [r7, #0x740]
00494356: ldr.w        r3, [r7, #0xf4]
0049435a: str.w        r3, [r7, #0x744]
0049435e: ldr.w        r3, [r7, #0xf8]
00494362: str.w        r3, [r7, #0x748]
00494366: ldr.w        r3, [r7, #0xc0]
0049436a: str.w        r3, [r7, #0x750]
0049436e: ldr.w        r3, [r7, #0xc4]
00494372: str.w        r3, [r7, #0x754]
00494376: ldr.w        r3, [r7, #0xc8]
0049437a: str.w        r3, [r7, #0x758]
0049437e: ldr          r3, [r7, #0x7c]
00494380: str.w        r3, [r7, #0x7c8]
00494384: ldr.w        r3, [r7, #0x80]
00494388: mul          r3, r2, r3
0049438c: asrs         r3, r3, #8
0049438e: str.w        r3, [r7, #0x7cc]
00494392: ldrb.w       r3, [r7, #0x2e9]
00494396: strb.w       r3, [r7, #0x7d4]
0049439a: ldr          r3, [r7, #0x78]
0049439c: str.w        r3, [r7, #0x7e0]
004943a0: ldrh.w       r3, [r7, #0x70]
004943a4: strh.w       r3, [r7, #0x7d8]
004943a8: ldrh.w       r3, [r7, #0x72]
004943ac: strh.w       r3, [r7, #0x7da]
004943b0: ldrh.w       r3, [r7, #0x74]
004943b4: movw         r0, #0xf658
004943b8: movt         r0, #0x57
004943bc: add.w        r1, r7, #0x6a8
004943c0: strh.w       r3, [r7, #0x7dc]
004943c4: ldrb.w       r3, [r7, #0x9c8]
004943c8: strb.w       r3, [r7, #0x7e4]
004943cc: ldr.w        r3, [r7, #0xa14]
004943d0: str.w        r3, [r7, #0x7e8]
004943d4: ldr.w        r3, [r7, #0xa18]
004943d8: str.w        r3, [r7, #0x7ec]
004943dc: bl           #0x442b80
004943e0: add.w        r0, r7, #0x6a8
004943e4: pop.w        {r4, r5, r6, r7, fp, pc}
