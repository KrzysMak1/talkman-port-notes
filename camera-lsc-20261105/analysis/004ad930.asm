004ad930: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
004ad934: add.w        fp, sp, #0x28
004ad938: subs         r4, r1, #1
004ad93a: ldrsh.w      r1, [r2]
004ad93e: mov          r8, r3
004ad940: mov          r6, r0
004ad942: cmp          r1, #0
004ad944: ble          #0x4ad95c
004ad946: ldrsh.w      r1, [r2, #2]
004ad94a: cmp          r1, #0
004ad94c: ble          #0x4ad95c
004ad94e: ldrsh.w      sb, [r2, #6]
004ad952: ldrsh.w      lr, [r2, #8]
004ad956: ldrsh.w      sl, [r2, #0xa]
004ad95a: b            #0x4ad964
004ad95c: mov.w        sb, #0x100
004ad960: mov          lr, sb
004ad962: mov          sl, sb
004ad964: ldrd         r2, r3, [r8, #4]
004ad968: strd         lr, sl, [sp]
004ad96c: ldr          r1, [r3]
004ad96e: ldr          r3, [r2]
004ad970: adds         r2, r1, r3
004ad972: ldr.w        r3, [r8]
004ad976: ldr          r3, [r3]
004ad978: add          r3, r2
004ad97a: str          r3, [r6]
004ad97c: cmp          r4, #1
004ad97e: blt          #0x4ad992
004ad980: adds         r3, r6, #4
004ad982: movs         r1, #0
004ad984: cbz          r4, #0x4ad992
004ad986: add.w        r2, r3, r4, lsl #2
004ad98a: str          r1, [r3], #4
004ad98e: cmp          r3, r2
004ad990: bne          #0x4ad98a
004ad992: ldrsh.w      r5, [r8, #0x10]
004ad996: adds         r3, r4, #1
004ad998: cmp          r5, r3
004ad99a: bge          #0x4ad9de
004ad99c: cmp          r5, #1
004ad99e: ble          #0x4ad9de
004ad9a0: subs         r0, r5, #1
004ad9a2: lsls         r3, r4, #8
004ad9a4: add.w        r1, r3, r0, asr #1
004ad9a8: cbnz         r0, #0x4ad9ac
004ad9aa: .byte        0xf9, 0xde
004ad9ac: bl           #0x4015ec
004ad9b0: mul          r3, sb, r0
004ad9b4: adds         r3, #0x80
004ad9b6: asrs         r3, r3, #8
004ad9b8: sxth.w       sb, r3
004ad9bc: ldr          r3, [sp]
004ad9be: mul          r3, r3, r0
004ad9c2: adds         r3, #0x80
004ad9c4: asrs         r3, r3, #8
004ad9c6: sxth.w       lr, r3
004ad9ca: mul          r3, sl, r0
004ad9ce: str.w        lr, [sp]
004ad9d2: adds         r3, #0x80
004ad9d4: asrs         r3, r3, #8
004ad9d6: sxth.w       sl, r3
004ad9da: str.w        sl, [sp, #4]
004ad9de: movs         r7, #1
004ad9e0: cmp          r5, #1
004ad9e2: ble          #0x4ada72
004ad9e4: add.w        r0, lr, #0x80
004ad9e8: str          r0, [sp, #8]
004ad9ea: add.w        sl, sl, #0x80
004ad9ee: add.w        lr, sb, #0x80
004ad9f2: ldr.w        r3, [r8]
004ad9f6: asr.w        r1, lr, #8
004ad9fa: cmp          r1, r4
004ad9fc: add.w        r3, r3, r7, lsl #2
004ada00: ldrd         r3, r2, [r3, #-0x4]
004ada04: it           gt
004ada06: movgt        r1, r4
004ada08: asr.w        r5, sl, #8
004ada0c: subs         r2, r2, r3
004ada0e: ldr.w        r3, [r6, r1, lsl #2]
004ada12: add          lr, sb
004ada14: add          r3, r2
004ada16: str.w        r3, [r6, r1, lsl #2]
004ada1a: ldr.w        r3, [r8, #4]
004ada1e: asrs         r1, r0, #8
004ada20: cmp          r1, r4
004ada22: add.w        r3, r3, r7, lsl #2
004ada26: ldrd         r3, r2, [r3, #-0x4]
004ada2a: it           gt
004ada2c: movgt        r1, r4
004ada2e: subs         r2, r2, r3
004ada30: ldr.w        r3, [r6, r1, lsl #2]
004ada34: add          r3, r2
004ada36: str.w        r3, [r6, r1, lsl #2]
004ada3a: ldr.w        r3, [r8, #8]
004ada3e: cmp          r5, r4
004ada40: it           gt
004ada42: movgt        r5, r4
004ada44: add.w        r2, r3, r7, lsl #2
004ada48: ldr          r2, [r2, #-0x4]
004ada4c: ldr.w        r1, [r3, r7, lsl #2]
004ada50: ldr.w        r3, [r6, r5, lsl #2]
004ada54: adds         r7, r7, #1
004ada56: subs         r0, r1, r2
004ada58: adds         r1, r0, r3
004ada5a: ldr          r0, [sp, #8]
004ada5c: ldr          r3, [sp]
004ada5e: str.w        r1, [r6, r5, lsl #2]
004ada62: add          r0, r3
004ada64: ldr          r3, [sp, #4]
004ada66: str          r0, [sp, #8]
004ada68: add          sl, r3
004ada6a: ldrsh.w      r3, [r8, #0x10]
004ada6e: cmp          r7, r3
004ada70: blt          #0x4ad9f2
004ada72: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
