00494104: push.w       {r4, r5, r6, r7, fp, lr}
00494108: add.w        fp, sp, #0x10
0049410c: ldr.w        r3, [r0, #0xd0]
00494110: add.w        r5, r0, #0x110
00494114: add.w        r6, r0, #0x340
00494118: str.w        r3, [r0, #0x320]
0049411c: ldr.w        r3, [r0, #0xd4]
00494120: mov          r7, r0
00494122: str.w        r3, [r0, #0x324]
00494126: ldr.w        r3, [r0, #0xd8]
0049412a: str.w        r3, [r0, #0x328]
0049412e: ldr.w        r3, [r0, #0xb0]
00494132: str.w        r3, [r0, #0x330]
00494136: ldr.w        r3, [r0, #0xb4]
0049413a: str.w        r3, [r0, #0x334]
0049413e: ldr.w        r3, [r0, #0xb8]
00494142: str.w        r3, [r0, #0x338]
00494146: ldm          r5!, {r1, r2, r3, r4}
00494148: stm          r6!, {r1, r2, r3, r4}
0049414a: ldm          r5!, {r1, r2, r3, r4}
0049414c: stm          r6!, {r1, r2, r3, r4}
0049414e: add.w        r4, r7, #0x48
00494152: ldm          r5!, {r0, r1, r2, r3}
00494154: stm          r6!, {r0, r1, r2, r3}
00494156: ldm          r5!, {r0, r1, r2, r3}
00494158: stm          r6!, {r0, r1, r2, r3}
0049415a: ldm          r5!, {r0, r1, r2, r3}
0049415c: stm          r6!, {r0, r1, r2, r3}
0049415e: ldm          r5!, {r0, r1, r2, r3}
00494160: stm          r6!, {r0, r1, r2, r3}
00494162: ldm          r5!, {r2, r3}
00494164: add.w        r5, r7, #0x3a8
00494168: stm          r6!, {r2, r3}
0049416a: ldm          r4!, {r0, r1, r2, r3}
0049416c: stm          r5!, {r0, r1, r2, r3}
0049416e: ldm          r4!, {r0, r1, r2, r3}
00494170: stm          r5!, {r0, r1, r2, r3}
00494172: ldm.w        r4, {r0, r1, r2, r3}
00494176: stm.w        r5, {r0, r1, r2, r3}
0049417a: ldr          r3, [r4, #0x10]
0049417c: add.w        r4, r7, #0x178
00494180: str          r3, [r5, #0x10]
00494182: ldm          r4!, {r0, r1, r2, r3}
00494184: add.w        r5, r7, #0x3f0
00494188: stm          r5!, {r0, r1, r2, r3}
0049418a: ldm          r4!, {r0, r1, r2, r3}
0049418c: stm          r5!, {r0, r1, r2, r3}
0049418e: ldm          r4!, {r0, r1, r2, r3}
00494190: stm          r5!, {r0, r1, r2, r3}
00494192: ldm          r4!, {r0, r1, r2, r3}
00494194: stm          r5!, {r0, r1, r2, r3}
00494196: ldm          r4!, {r0, r1, r2, r3}
00494198: stm          r5!, {r0, r1, r2, r3}
0049419a: ldm          r4!, {r0, r1, r2, r3}
0049419c: stm          r5!, {r0, r1, r2, r3}
0049419e: ldm          r4!, {r2, r3}
004941a0: add.w        r4, r7, #0x7c
004941a4: stm          r5!, {r2, r3}
004941a6: add.w        r5, r7, #0x458
004941aa: ldm          r4!, {r0, r1, r2, r3}
004941ac: stm          r5!, {r0, r1, r2, r3}
004941ae: ldm          r4!, {r0, r1, r2, r3}
004941b0: stm          r5!, {r0, r1, r2, r3}
004941b2: ldm.w        r4, {r0, r1, r2, r3}
004941b6: stm.w        r5, {r0, r1, r2, r3}
004941ba: ldr          r3, [r4, #0x10]
004941bc: str          r3, [r5, #0x10]
004941be: ldr.w        r3, [r7, #0xf0]
004941c2: str.w        r3, [r7, #0x490]
004941c6: ldr.w        r3, [r7, #0xf4]
004941ca: str.w        r3, [r7, #0x494]
004941ce: ldr.w        r3, [r7, #0xf8]
004941d2: str.w        r3, [r7, #0x498]
004941d6: ldr.w        r3, [r7, #0xc8]
004941da: str.w        r3, [r7, #0x4a8]
004941de: ldr.w        r3, [r7, #0xc0]
004941e2: str.w        r3, [r7, #0x4a0]
004941e6: ldr.w        r3, [r7, #0xc4]
004941ea: str.w        r3, [r7, #0x4a4]
004941ee: ldrb.w       r3, [r7, #0x978]
004941f2: strb.w       r3, [r7, #0x4b0]
004941f6: ldr.w        r3, [r7, #0x97c]
004941fa: str.w        r3, [r7, #0x4b4]
004941fe: ldr.w        r3, [r7, #0x980]
00494202: add.w        r0, r7, #0x4f0
00494206: addw         r1, r7, #0xa28
0049420a: str.w        r3, [r7, #0x4b8]
0049420e: ldr.w        r3, [r7, #0x984]
00494212: mov.w        r2, #0x1b4
00494216: str.w        r3, [r7, #0x4bc]
0049421a: ldr.w        r3, [r7, #0x99c]
0049421e: str.w        r3, [r7, #0x4c8]
00494222: ldr.w        r3, [r7, #0x9a0]
00494226: str.w        r3, [r7, #0x4cc]
0049422a: ldr.w        r3, [r7, #0x9a8]
0049422e: str.w        r3, [r7, #0x4d4]
00494232: ldr.w        r3, [r7, #0x994]
00494236: str.w        r3, [r7, #0x4c0]
0049423a: ldr.w        r3, [r7, #0x998]
0049423e: str.w        r3, [r7, #0x4c4]
00494242: ldr.w        r3, [r7, #0x9a4]
00494246: str.w        r3, [r7, #0x4d0]
0049424a: ldr.w        r3, [r7, #0x9b0]
0049424e: str.w        r3, [r7, #0x4dc]
00494252: ldr.w        r3, [r7, #0x9b4]
00494256: str.w        r3, [r7, #0x4e0]
0049425a: ldr.w        r3, [r7, #0x9b8]
0049425e: str.w        r3, [r7, #0x4e4]
00494262: ldr.w        r3, [r7, #0x9bc]
00494266: str.w        r3, [r7, #0x4e8]
0049426a: ldrh.w       r3, [r7, #0x9c0]
0049426e: strh.w       r3, [r7, #0x4ec]
00494272: ldrh.w       r3, [r7, #0x9c2]
00494276: strh.w       r3, [r7, #0x4ee]
0049427a: bl           #0x4010e0
0049427e: add.w        r4, r7, #0x288
00494282: ldm.w        r4, {r0, r1, r2, r3}
00494286: add.w        r5, r7, #0x3dc
0049428a: stm.w        r5, {r0, r1, r2, r3}
0049428e: add.w        r1, r7, #0x320
00494292: ldr          r3, [r4, #0x10]
00494294: movw         r0, #0xf608
00494298: movt         r0, #0x57
0049429c: str          r3, [r5, #0x10]
0049429e: bl           #0x442b80
004942a2: add.w        r0, r7, #0x320
004942a6: pop.w        {r4, r5, r6, r7, fp, pc}
