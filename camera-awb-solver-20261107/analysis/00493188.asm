00493188: push.w       {r4, r5, r6, r7, fp, lr}
0049318c: add.w        fp, sp, #0x10
00493190: mov          r7, r2
00493192: movs         r3, #0
00493194: strb         r3, [r7]
00493196: strb.w       r3, [r0, #0x31c]
0049319a: ldrb.w       r3, [r1, #0x118]
0049319e: mov          r4, r1
004931a0: mov          r5, r0
004931a2: cbz          r3, #0x493204
004931a4: ldr.w        r3, [r1, #0xf8]
004931a8: movs         r6, #0
004931aa: str.w        r3, [r0, #0x2cc]
004931ae: ldr.w        r3, [r1, #0xfc]
004931b2: str.w        r3, [r0, #0x2d0]
004931b6: ldr.w        r3, [r1, #0x110]
004931ba: cbz          r3, #0x4931f6
004931bc: ldr.w        r3, [r5, #0x2d8]
004931c0: mov          r1, r6
004931c2: mov          r0, r3
004931c4: ldr          r3, [r3]
004931c6: ldr          r2, [r3, #8]
004931c8: blx          r2
004931ca: ldr.w        r3, [r4, #0x114]
004931ce: mov          r1, r6
004931d0: ldr.w        r2, [r3, r6, lsl #2]
004931d4: str          r2, [r0]
004931d6: ldr.w        r3, [r5, #0x2d4]
004931da: mov          r0, r3
004931dc: ldr          r3, [r3]
004931de: ldr          r2, [r3, #8]
004931e0: blx          r2
004931e2: ldr.w        r3, [r4, #0x108]
004931e6: ldr.w        r2, [r3, r6, lsl #2]
004931ea: adds         r6, r6, #1
004931ec: str          r2, [r0]
004931ee: ldr.w        r1, [r4, #0x110]
004931f2: cmp          r6, r1
004931f4: blo          #0x4931bc
004931f6: movs         r3, #1
004931f8: strb         r3, [r7]
004931fa: strb.w       r3, [r5, #0x31c]
004931fe: movs         r0, #0
00493200: pop.w        {r4, r5, r6, r7, fp, pc}
00493204: movs         r0, #0
00493206: pop.w        {r4, r5, r6, r7, fp, pc}
0049320a: movs         r0, r0
0049320c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00493210: add.w        fp, sp, #0x1c
00493214: sub          sp, #0x34
00493216: mov          r4, r0
00493218: ldr.w        r0, [r0, #0x110]
0049321c: mov          r5, r1
0049321e: ldrd         r2, r3, [r5, #0x28]
00493222: strd         r0, r2, [sp, #0x18]
00493226: ldr.w        r0, [r4, #0x138]
0049322a: ldrd         sl, sb, [r5, #0x18]
0049322e: ldr          r1, [r5, #0x14]
00493230: ldrd         lr, r7, [r5, #0x20]
00493234: ldrd         r6, r8, [r4, #0x114]
00493238: strd         r0, r3, [sp, #0x10]
0049323c: movw         r0, #0xf0a8
00493240: movt         r0, #0x57
00493244: str          r3, [sp, #0xc]
00493246: str          r2, [sp, #8]
00493248: mov          r3, sb
0049324a: mov          r2, sl
0049324c: strd         r1, r6, [sp, #0x20]
00493250: strd         sb, sl, [sp, #0x28]
00493254: str.w        lr, [sp, #0x30]
00493258: str          r7, [sp, #4]
0049325a: str.w        lr, [sp]
0049325e: bl           #0x442b80
00493262: ldr          r3, [sp, #0x10]
00493264: movw         r0, #0xf160
00493268: movt         r0, #0x57
0049326c: ldr          r1, [sp, #0x18]
0049326e: str          r3, [sp]
00493270: mov          r3, r8
00493272: mov          r2, r6
00493274: bl           #0x442b80
00493278: ldrh         r3, [r5, #0x30]
0049327a: ldr.w        lr, [sp, #0x14]
0049327e: movs         r0, #0
00493280: strh.w       r3, [r4, #0x15e]
00493284: ldrh         r3, [r5, #0x32]
00493286: strh.w       r3, [r4, #0x160]
0049328a: ldrsh.w      r2, [r5, #0x32]
0049328e: ldrsh.w      r3, [r5, #0x30]
00493292: mul          r3, r2, r3
00493296: cmp          r3, #0
00493298: ble          #0x4932e6
0049329a: ldr          r3, [sp, #0x1c]
0049329c: sub.w        r6, r1, r8
004932a0: subs         r4, r3, r7
004932a2: ldr          r3, [sp, #0x20]
004932a4: sub.w        sl, r3, r7
004932a8: ldr          r3, [sp, #0x10]
004932aa: sub.w        r3, r3, r8
004932ae: str          r3, [sp, #0x20]
004932b0: mov          sb, r3
004932b2: ldrb.w       r3, [sl, r7]
004932b6: adds         r0, r0, #1
004932b8: strb.w       r3, [r6, r8]
004932bc: ldrb         r2, [r7]
004932be: strb.w       r2, [r8]
004932c2: ldrb         r1, [r4, r7]
004932c4: add          r7, lr
004932c6: strb.w       r1, [sb, r8]
004932ca: ldrsh.w      r2, [r5, #0x32]
004932ce: ldrsh.w      r3, [r5, #0x30]
004932d2: add.w        r8, r8, #1
004932d6: mul          r2, r2, r3
004932da: cmp          r0, r2
004932dc: blt          #0x4932b2
004932de: ldrd         r6, sb, [sp, #0x24]
004932e2: ldr.w        sl, [sp, #0x2c]
004932e6: ldr          r3, [r5, #0x10]
004932e8: cbnz         r3, #0x49331e
004932ea: ldrsh.w      r2, [r5, #0x32]
004932ee: ldrsh.w      r3, [r5, #0x30]
004932f2: movs         r1, #0
004932f4: mul          r3, r2, r3
004932f8: cmp          r3, #0
004932fa: ble          #0x493362
004932fc: ldrb.w       r3, [sl]
00493300: adds         r1, r1, #1
00493302: add          sl, lr
00493304: strb         r3, [r6], #1
00493308: ldrsh.w      r2, [r5, #0x32]
0049330c: ldrsh.w      r3, [r5, #0x30]
00493310: mul          r3, r2, r3
00493314: cmp          r1, r3
00493316: blt          #0x4932fc
00493318: add          sp, #0x34
0049331a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049331e: cmp          r3, #1
00493320: bne          #0x493362
00493322: ldrsh.w      r2, [r5, #0x32]
00493326: ldrsh.w      r3, [r5, #0x30]
0049332a: movs         r4, #0
0049332c: mul          r3, r2, r3
00493330: cmp          r3, #0
00493332: ble          #0x493362
00493334: ldr          r3, [sp, #0x30]
00493336: sub.w        r7, r3, sb
0049333a: ldrb.w       r2, [r7, sb]
0049333e: ldrb.w       r3, [sb]
00493342: adds         r4, r4, #1
00493344: add          sb, lr
00493346: add          r2, r3
00493348: adds         r1, r2, #1
0049334a: uxtb         r0, r1
0049334c: lsrs         r3, r0, #1
0049334e: strb         r3, [r6], #1
00493352: ldrsh.w      r2, [r5, #0x32]
00493356: ldrsh.w      r3, [r5, #0x30]
0049335a: mul          r2, r2, r3
0049335e: cmp          r4, r2
00493360: blt          #0x49333a
00493362: add          sp, #0x34
00493364: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00493368: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049336c: add.w        fp, sp, #0x1c
00493370: vpush        {d8, d9, d10, d11, d12, d13, d14, d15}
00493374: sub          sp, #0x64
00493376: mov          r6, r1
00493378: ldrd         r3, r8, [r6, #0x54]
0049337c: ldrsh.w      r2, [r6, #0x76]
00493380: ldrd         r1, sb, [r6, #0x40]
00493384: str          r3, [sp, #0x24]
00493386: ldrd         r3, r4, [r6, #0x48]
0049338a: ldr.w        sl, [r6, #0x60]
0049338e: ldr.w        lr, [r6, #0x50]
00493392: strd         r1, r3, [sp, #0x2c]
00493396: ldr          r3, [r6, #0x5c]
00493398: str          r6, [sp, #0x10]
0049339a: ldr.w        r7, [r0, #0x114]
0049339e: strd         lr, r3, [sp, #0x1c]
004933a2: ldr          r3, [r6, #0x64]
004933a4: ldr.w        r5, [r0, #0x138]
004933a8: str          r4, [sp, #0x38]
004933aa: str          r3, [sp, #0x14]
004933ac: ldr          r3, [r6, #0x68]
004933ae: str.w        lr, [sp, #4]
004933b2: str          r4, [sp]
004933b4: str          r3, [sp, #0x44]
004933b6: ldr          r3, [r6, #0x6c]
004933b8: str          r3, [sp, #0x40]
004933ba: ldrb.w       r3, [r6, #0x3c]
004933be: str          r3, [sp, #0x34]
004933c0: ldr.w        r3, [r0, #0x110]
004933c4: str          r3, [sp, #0x18]
004933c6: ldr.w        r3, [r0, #0x118]
004933ca: str          r3, [sp, #0x28]
004933cc: ldrsh.w      r3, [r6, #0x74]
004933d0: mul          r6, r2, r3
004933d4: ldr          r2, [sp, #0x10]
004933d6: str          r6, [sp, #0x3c]
004933d8: ldrh.w       r3, [r2, #0x70]
004933dc: strh.w       r3, [r0, #0x15e]
004933e0: ldrh.w       r3, [r2, #0x72]
004933e4: mov          r2, sb
004933e6: strh.w       r3, [r0, #0x160]
004933ea: ldr          r3, [sp, #0x44]
004933ec: movw         r0, #0xf200
004933f0: movt         r0, #0x57
004933f4: str          r3, [sp, #8]
004933f6: ldr          r3, [sp, #0x30]
004933f8: bl           #0x442b80
004933fc: ldr          r3, [sp, #0x40]
004933fe: movw         r0, #0xf2c0
00493402: movt         r0, #0x57
00493406: ldr          r1, [sp, #0x24]
00493408: str          r3, [sp, #8]
0049340a: ldr          r3, [sp, #0x14]
0049340c: mov          r2, r8
0049340e: str.w        sl, [sp]
00493412: str          r3, [sp, #4]
00493414: ldr          r3, [sp, #0x20]
00493416: bl           #0x442b80
0049341a: movw         r0, #0xf380
0049341e: movt         r0, #0x57
00493422: ldr          r3, [sp, #0x28]
00493424: ldr          r1, [sp, #0x18]
00493426: mov          r2, r7
00493428: str          r5, [sp]
0049342a: bl           #0x442b80
0049342e: ldr          r3, [sp, #0x10]
00493430: ldr          r2, [r3, #0x38]
00493432: cmp          r2, #0
00493434: bne.w        #0x4936d0
00493438: ldrsh.w      r2, [r3, #0x72]
0049343c: ldrsh.w      r3, [r3, #0x70]
00493440: mul          sl, r2, r3
00493444: ldr          r3, [sp, #0x44]
00493446: str.w        sl, [sp, #0x10]
0049344a: cmp          r3, #1
0049344c: bne.w        #0x4935b2
00493450: ldr          r3, [sp, #0x40]
00493452: cmp          r3, #2
00493454: bne.w        #0x4935b2
00493458: lsrs         r4, r6, #2
0049345a: mov          r0, r4
0049345c: mov.w        r1, #-0x80000000
00493460: cbnz         r0, #0x493464
