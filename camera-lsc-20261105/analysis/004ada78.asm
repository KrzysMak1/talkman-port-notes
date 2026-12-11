004ada78: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
004ada7c: add.w        fp, sp, #0x18
004ada80: mov          r7, r2
004ada82: ldr          r3, [r7, #0xc]
004ada84: subs         r4, r1, #1
004ada86: mov          r8, r0
004ada88: ldr          r3, [r3]
004ada8a: str          r3, [r0]
004ada8c: ldrsh.w      r2, [r2, #0x10]
004ada90: adds         r3, r4, #1
004ada92: cmp          r2, r3
004ada94: bge          #0x4adb08
004ada96: cmp          r2, #0
004ada98: ble          #0x4adb08
004ada9a: subs         r0, r2, #1
004ada9c: lsls         r3, r4, #8
004ada9e: add.w        r1, r3, r0, asr #1
004adaa2: cbnz         r0, #0x4adaa6
004adaa4: .byte        0xf9, 0xde
004adaa6: bl           #0x4015ec
004adaaa: mov          sb, r0
004adaac: cmp          r4, #1
004adaae: blt          #0x4adac4
004adab0: movs         r1, #0
004adab2: add.w        r3, r8, #4
004adab6: cbz          r4, #0x4adac4
004adab8: add.w        r2, r3, r4, lsl #2
004adabc: str          r1, [r3], #4
004adac0: cmp          r3, r2
004adac2: bne          #0x4adabc
004adac4: ldrsh.w      r3, [r7, #0x10]
004adac8: mov.w        lr, #1
004adacc: cmp          r3, #1
004adace: ble          #0x4adb24
004adad0: add.w        r6, sb, #0x80
004adad4: ldr          r3, [r7, #0xc]
004adad6: asrs         r5, r6, #8
004adad8: cmp          r5, r4
004adada: add.w        r2, r3, lr, lsl #2
004adade: ldr          r2, [r2, #-0x4]
004adae2: ldr.w        r1, [r3, lr, lsl #2]
004adae6: it           gt
004adae8: movgt        r5, r4
004adaea: ldr.w        r3, [r8, r5, lsl #2]
004adaee: subs         r0, r1, r2
004adaf0: add.w        lr, lr, #1
004adaf4: adds         r1, r0, r3
004adaf6: str.w        r1, [r8, r5, lsl #2]
004adafa: ldrsh.w      r3, [r7, #0x10]
004adafe: add          r6, sb
004adb00: cmp          lr, r3
004adb02: blt          #0x4adad4
004adb04: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
004adb08: movs         r1, #1
004adb0a: cmp          r4, #1
004adb0c: blt          #0x4adb24
004adb0e: ldr          r3, [r7, #0xc]
004adb10: add.w        r3, r3, r1, lsl #2
004adb14: ldrd         r3, r2, [r3, #-0x4]
004adb18: subs         r3, r2, r3
004adb1a: str.w        r3, [r8, r1, lsl #2]
004adb1e: adds         r1, r1, #1
004adb20: cmp          r1, r4
004adb22: ble          #0x4adb0e
004adb24: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
