00490344: push.w       {r4, r5, r6, r7, fp, lr}
00490348: add.w        fp, sp, #0x10
0049034c: mov          r6, r1
0049034e: ldrb         r3, [r6]
00490350: mov          r5, r2
00490352: strb.w       r3, [r2, #0x54]
00490356: ldrb         r3, [r6, #1]
00490358: strb.w       r3, [r2, #0x55]
0049035c: ldrb         r3, [r6, #2]
0049035e: strb.w       r3, [r2, #0x56]
00490362: ldrb         r3, [r6, #3]
00490364: strb.w       r3, [r2, #0x57]
00490368: ldrb         r3, [r6, #4]
0049036a: strb.w       r3, [r2, #0x58]
0049036e: ldrb         r3, [r6, #5]
00490370: strb.w       r3, [r2, #0x59]
00490374: ldr          r3, [r6, #8]
00490376: cbz          r3, #0x490394
00490378: ldrb.w       r3, [r2, #0x54]
0049037c: movs         r0, #0
0049037e: cbz          r3, #0x490394
00490380: ldr          r3, [r6, #8]
00490382: adds         r2, r0, r5
00490384: ldrb         r3, [r3, r0]
00490386: adds         r0, r0, #1
00490388: strb.w       r3, [r2, #0x5a]
0049038c: ldrb.w       r3, [r5, #0x54]
00490390: cmp          r0, r3
00490392: blt          #0x490380
00490394: ldr          r3, [r6, #0xc]
00490396: cbz          r3, #0x4903d8
00490398: ldr          r3, [r6, #0x10]
0049039a: cbz          r3, #0x4903d8
0049039c: ldr          r3, [r6, #0x14]
0049039e: cbz          r3, #0x4903d8
004903a0: ldr          r3, [r6, #0x18]
004903a2: cbz          r3, #0x4903d8
004903a4: ldrb.w       r3, [r5, #0x55]
004903a8: movs         r7, #0
004903aa: cbz          r3, #0x4903d8
004903ac: ldr          r3, [r6, #0xc]
004903ae: adds         r4, r7, r5
004903b0: ldrb         r2, [r3, r7]
004903b2: strb.w       r2, [r4, #0x64]
004903b6: ldr          r1, [r6, #0x10]
004903b8: ldrb         r0, [r1, r7]
004903ba: strb.w       r0, [r4, #0x80]
004903be: ldr          r3, [r6, #0x14]
004903c0: ldrb         r2, [r3, r7]
004903c2: strb.w       r2, [r4, #0x9c]
004903c6: ldr          r1, [r6, #0x18]
004903c8: ldrb         r0, [r1, r7]
004903ca: adds         r7, r7, #1
004903cc: strb.w       r0, [r4, #0xb8]
004903d0: ldrb.w       r3, [r5, #0x55]
004903d4: cmp          r7, r3
004903d6: blt          #0x4903ac
004903d8: ldr          r3, [r6, #0x1c]
004903da: cbz          r3, #0x490402
004903dc: ldrb.w       r3, [r5, #0x55]
004903e0: movs         r1, #0
004903e2: subs         r3, r3, #1
004903e4: cmp          r3, #0
004903e6: ble          #0x490402
004903e8: ldr          r3, [r6, #0x1c]
004903ea: add.w        r2, r5, r1, lsl #2
004903ee: ldr.w        r3, [r3, r1, lsl #2]
004903f2: adds         r1, r1, #1
004903f4: str.w        r3, [r2, #0xd4]
004903f8: ldrb.w       r3, [r5, #0x55]
004903fc: subs         r3, r3, #1
004903fe: cmp          r1, r3
00490400: blt          #0x4903e8
00490402: pop.w        {r4, r5, r6, r7, fp, pc}
