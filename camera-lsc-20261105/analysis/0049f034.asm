0049f034: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049f038: add.w        fp, sp, #0x1c
0049f03c: sub          sp, #0x54
0049f03e: movw         r5, #0x3ff
0049f042: rsb          r3, r5, r2, lsl #10
0049f046: asrs         r3, r3, #1
0049f048: mov.w        sl, #0x400
0049f04c: mov          r6, r2
0049f04e: add.w        r1, r3, #0x400000
0049f052: rsb          r0, sl, r2, lsl #10
0049f056: str          r6, [sp, #0x24]
0049f058: cbnz         r0, #0x49f05c
