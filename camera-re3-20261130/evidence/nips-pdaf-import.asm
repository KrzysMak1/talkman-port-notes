00493188: push.w   {r4, r5, r6, r7, fp, lr}
0049318c: add.w    fp, sp, #0x10
00493190: mov      r7, r2
00493192: movs     r3, #0
00493194: strb     r3, [r7]
00493196: strb.w   r3, [r0, #0x31c]
0049319a: ldrb.w   r3, [r1, #0x118]
0049319e: mov      r4, r1
004931a0: mov      r5, r0
004931a2: cbz      r3, #0x493204
004931a4: ldr.w    r3, [r1, #0xf8]
004931a8: movs     r6, #0
004931aa: str.w    r3, [r0, #0x2cc]
004931ae: ldr.w    r3, [r1, #0xfc]
004931b2: str.w    r3, [r0, #0x2d0]
004931b6: ldr.w    r3, [r1, #0x110]
004931ba: cbz      r3, #0x4931f6
004931bc: ldr.w    r3, [r5, #0x2d8]
004931c0: mov      r1, r6
004931c2: mov      r0, r3
004931c4: ldr      r3, [r3]
004931c6: ldr      r2, [r3, #8]
004931c8: blx      r2
004931ca: ldr.w    r3, [r4, #0x114]
004931ce: mov      r1, r6
004931d0: ldr.w    r2, [r3, r6, lsl #2]
004931d4: str      r2, [r0]
004931d6: ldr.w    r3, [r5, #0x2d4]
004931da: mov      r0, r3
004931dc: ldr      r3, [r3]
004931de: ldr      r2, [r3, #8]
004931e0: blx      r2
004931e2: ldr.w    r3, [r4, #0x108]
004931e6: ldr.w    r2, [r3, r6, lsl #2]
004931ea: adds     r6, r6, #1
004931ec: str      r2, [r0]
004931ee: ldr.w    r1, [r4, #0x110]
004931f2: cmp      r6, r1
004931f4: blo      #0x4931bc
004931f6: movs     r3, #1
004931f8: strb     r3, [r7]
004931fa: strb.w   r3, [r5, #0x31c]
004931fe: movs     r0, #0
00493200: pop.w    {r4, r5, r6, r7, fp, pc}
00493204: movs     r0, #0
00493206: pop.w    {r4, r5, r6, r7, fp, pc}
0049320a: movs     r0, r0
0049320c: push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00493210: add.w    fp, sp, #0x1c
00493214: sub      sp, #0x34
00493216: mov      r4, r0
00493218: ldr.w    r0, [r0, #0x110]
0049321c: mov      r5, r1
0049321e: ldrd     r2, r3, [r5, #0x28]
00493222: strd     r0, r2, [sp, #0x18]
00493226: ldr.w    r0, [r4, #0x138]
0049322a: ldrd     sl, sb, [r5, #0x18]
0049322e: ldr      r1, [r5, #0x14]
00493230: ldrd     lr, r7, [r5, #0x20]
00493234: ldrd     r6, r8, [r4, #0x114]
00493238: strd     r0, r3, [sp, #0x10]
0049323c: movw     r0, #0xf0a8
00493240: movt     r0, #0x57 ; =0057f0a8 '#NIPS3A Statistics# CStatistics::CopyAndConvertAvgGrid *InGridR: 0x%08x, *InGridG: 0x%08x, *InGridGr: 0x%08x, *InGridGb:'
00493244: str      r3, [sp, #0xc]
00493246: str      r2, [sp, #8]
00493248: mov      r3, sb
0049324a: mov      r2, sl
0049324c: strd     r1, r6, [sp, #0x20]
