0048ffc4: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0048ffc8: add.w        fp, sp, #0x20
0048ffcc: vpush        {d8}
0048ffd0: ldrb.w       r3, [sp, #0x38]
0048ffd4: movs         r5, #0
0048ffd6: movs         r7, #0
0048ffd8: movs         r6, #0
0048ffda: vmov.f32     s16, s0
0048ffde: mov          r8, r2
0048ffe0: mov          r4, r0
0048ffe2: mov          sb, r5
0048ffe4: mov          sl, r7
0048ffe6: cbz          r3, #0x490060
0048ffe8: cmp          r1, #0
0048ffea: ble          #0x490010
0048ffec: ldrd         r3, r2, [r4, #0x5c]
0048fff0: ldr          r0, [r4, #0x64]
0048fff2: cmp          r1, r3
0048fff4: ble          #0x490010
0048fff6: cmp          r1, r2
0048fff8: bge          #0x49000e
0048fffa: subs         r2, r2, r3
0048fffc: beq          #0x490010
0048fffe: subs         r3, r1, r3
00490000: mul          r1, r3, r0
00490004: mov          r0, r2
00490006: cbnz         r0, #0x49000a
00490008: .byte        0xf9, 0xde
0049000a: bl           #0x4015ec
0049000e: mov          r6, r0
00490010: cmp.w        r8, #0
00490014: ble          #0x490040
00490016: ldrd         r3, r2, [r4, #0x74]
0049001a: ldr          r1, [r4, #0x7c]
0049001c: movs         r5, #0
0049001e: cmp          r8, r3
00490020: ble          #0x490040
00490022: cmp          r8, r2
00490024: it           ge
00490026: movge        r5, r1
00490028: bge          #0x490040
0049002a: subs         r0, r2, r3
0049002c: beq          #0x490040
0049002e: sub.w        r3, r8, r3
00490032: mul          r1, r3, r1
00490036: cbnz         r0, #0x49003a
00490038: .byte        0xf9, 0xde
0049003a: bl           #0x4015ec
0049003e: mov          r5, r0
00490040: vcmpe.f32    s16, #0
00490044: vmrs         apsr_nzcv, fpscr
00490048: blt          #0x490124
0049004a: ldr.w        r3, [r4, #0x9c]
0049004e: cmp          r3, #0
00490050: blt          #0x490124
00490052: ldr.w        r2, [r4, #0xa0]
00490056: cmp          r2, #0
00490058: blt          #0x490124
0049005a: ldr.w        r8, [r4, #0xa4]
0049005e: b            #0x4900da
00490060: cmp          r1, #0
00490062: ble          #0x49008a
00490064: ldrd         r3, r2, [r4, #0x68]
00490068: ldr          r0, [r4, #0x70]
0049006a: movs         r6, #0
0049006c: cmp          r1, r3
0049006e: ble          #0x49008a
00490070: cmp          r1, r2
00490072: bge          #0x490088
00490074: subs         r2, r2, r3
00490076: beq          #0x49008a
00490078: subs         r3, r1, r3
0049007a: mul          r1, r3, r0
0049007e: mov          r0, r2
00490080: cbnz         r0, #0x490084
00490082: .byte        0xf9, 0xde
00490084: bl           #0x4015ec
00490088: mov          r6, r0
0049008a: cmp.w        r8, #0
0049008e: ble          #0x4900bc
00490090: ldrd         r3, r2, [r4, #0x80]
00490094: ldr.w        r1, [r4, #0x88]
00490098: movs         r5, #0
0049009a: cmp          r8, r3
0049009c: ble          #0x4900bc
0049009e: cmp          r8, r2
004900a0: it           ge
004900a2: movge        r5, r1
004900a4: bge          #0x4900bc
004900a6: subs         r0, r2, r3
004900a8: beq          #0x4900bc
004900aa: sub.w        r3, r8, r3
004900ae: mul          r1, r3, r1
004900b2: cbnz         r0, #0x4900b6
004900b4: .byte        0xf9, 0xde
004900b6: bl           #0x4015ec
004900ba: mov          r5, r0
004900bc: vcmpe.f32    s16, #0
004900c0: vmrs         apsr_nzcv, fpscr
004900c4: blt          #0x490124
004900c6: ldr.w        r3, [r4, #0xa8]
004900ca: cmp          r3, #0
004900cc: blt          #0x490124
004900ce: ldr.w        r2, [r4, #0xac]
004900d2: cmp          r2, #0
004900d4: blt          #0x490124
004900d6: ldr.w        r8, [r4, #0xb0]
004900da: cmp.w        r8, #0
004900de: blt          #0x490124
004900e0: vldr         s0, [pc, #0x11c]
004900e4: mov.w        r1, #0x3e8
004900e8: mul          r2, r2, r1
004900ec: vmul.f32     s0, s16, s0
004900f0: mul          r1, r3, r1
004900f4: vcvt.s32.f32 s0, s0
004900f8: movs         r7, #0
004900fa: vmov         r3, s0
004900fe: cmp          r3, r1
00490100: it           le
00490102: movle        r7, r8
00490104: ble          #0x490124
00490106: cmp          r3, r2
00490108: it           ge
0049010a: movge        r7, #0
0049010c: bge          #0x490124
0049010e: subs         r0, r2, r1
00490110: beq          #0x490124
00490112: subs         r3, r3, r1
00490114: mul          r1, r3, r8
00490118: cbnz         r0, #0x49011c
0049011a: .byte        0xf9, 0xde
0049011c: bl           #0x4015ec
00490120: sub.w        r7, r8, r0
00490124: ldr          r3, [sp, #0x30]
00490126: cmp          r3, #0
00490128: ble          #0x490142
0049012a: ldr.w        sb, [r4, #0x90]
0049012e: cmp.w        r3, #0x100
00490132: bge          #0x490142
00490134: mul          r2, sb, r3
00490138: asrs         r3, r2, #7
0049013a: add.w        r3, r2, r3, lsr #24
0049013e: asr.w        sb, r3, #8
00490142: ldrb.w       r3, [sp, #0x3c]
00490146: cbz          r3, #0x49014c
00490148: ldr.w        sl, [r4, #0x98]
0049014c: cmp          r6, r5
0049014e: mov          r2, r6
00490150: it           lt
00490152: movlt        r2, r5
00490154: cmp.w        sb, #0
00490158: it           le
0049015a: movle        r3, #0
0049015c: it           gt
0049015e: movgt        r3, sb
00490160: cmp          r2, r3
00490162: blt          #0x490170
00490164: cmp          r6, r5
00490166: it           ge
00490168: movge        r3, r6
0049016a: bge          #0x49017c
0049016c: mov          r3, r5
0049016e: b            #0x49017c
00490170: cmp.w        sb, #0
00490174: it           le
00490176: movle        r3, #0
00490178: it           gt
0049017a: movgt        r3, sb
0049017c: cmp          r7, #0
0049017e: mov          r2, r7
00490180: it           lt
00490182: movlt        r2, #0
00490184: cmp          r2, sl
00490186: blt          #0x490194
00490188: cmp          r7, #0
0049018a: it           ge
0049018c: movge        r2, r7
0049018e: bge          #0x490196
00490190: movs         r2, #0
00490192: b            #0x490196
00490194: mov          r2, sl
00490196: cmp          r3, r2
00490198: blt          #0x4901c8
0049019a: cmp          r6, r5
0049019c: mov          r2, r6
0049019e: it           lt
004901a0: movlt        r2, r5
004901a2: cmp.w        sb, #0
004901a6: it           le
004901a8: movle        r3, #0
004901aa: it           gt
004901ac: movgt        r3, sb
004901ae: cmp          r2, r3
004901b0: blt          #0x4901be
004901b2: cmp          r6, r5
004901b4: it           ge
004901b6: movge        r0, r6
004901b8: bge          #0x4901e2
004901ba: mov          r0, r5
004901bc: b            #0x4901e2
004901be: cmp.w        sb, #0
004901c2: ble          #0x4901dc
004901c4: mov          r0, sb
004901c6: b            #0x4901e2
004901c8: cmp          r7, #0
004901ca: mov          r3, r7
004901cc: it           lt
004901ce: movlt        r3, #0
004901d0: cmp          r3, sl
004901d2: blt          #0x4901e0
004901d4: cmp          r7, #0
004901d6: it           ge
004901d8: movge        r0, r7
004901da: bge          #0x4901e2
004901dc: movs         r0, #0
004901de: b            #0x4901e2
004901e0: mov          r0, sl
004901e2: movs         r3, #0
004901e4: strd         r5, r3, [r4, #0x2a0]
004901e8: strd         r7, r3, [r4, #0x2ac]
004901ec: str.w        r6, [r4, #0x29c]
004901f0: str.w        sb, [r4, #0x2a8]
004901f4: strd         sl, r0, [r4, #0x2b4]
004901f8: vpop         {d8}
004901fc: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
