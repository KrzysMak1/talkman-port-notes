004adb28: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004adb2c: add.w        fp, sp, #0x1c
004adb30: sub          sp, #0x2c
004adb32: mov          r6, r3
004adb34: movs         r3, #0xe
004adb36: mov          r7, r2
004adb38: ldrsh.w      r2, [r2, #0x34]
004adb3c: mov          sb, r1
004adb3e: ldrsh.w      r1, [r7, #0x32]
004adb42: str          r3, [sp, #8]
004adb44: add.w        sl, r0, #0x418
004adb48: movs         r3, #0x14
004adb4a: mov          r5, r0
004adb4c: mov          r0, sl
004adb4e: str          r3, [sp, #4]
004adb50: bl           #0x4e39b4
004adb54: ldr.w        r4, [sb, #0x20]
004adb58: ldrb.w       r5, [r5, #0x42c]
004adb5c: sub.w        r8, r4, #1
004adb60: cbz          r6, #0x4adb6c
004adb62: ldrb.w       r3, [sp, #0x50]
004adb66: cmp          r3, #0
004adb68: it           ne
004adb6a: movne        r5, #0
004adb6c: ldrb.w       r3, [r7, #0x28]
004adb70: cbz          r3, #0x4adb86
004adb72: ldrb.w       r3, [r7, #0xb8]
004adb76: cbz          r3, #0x4adb86
004adb78: ldr          r2, [r7, #0x24]
004adb7a: ldr.w        r0, [sb, #8]
004adb7e: mov          r3, r8
004adb80: mov          r1, r7
004adb82: bl           #0x4adcb8
004adb86: ldrb.w       r3, [r7, #0x30]
004adb8a: cbz          r3, #0x4adb9a
004adb8c: ldr          r2, [r7, #0x2c]
004adb8e: ldr.w        r0, [sb, #0x14]
004adb92: mov          r3, r8
004adb94: mov          r1, r7
004adb96: bl           #0x4adcb8
004adb9a: ldr          r3, [r7, #0xc]
004adb9c: ldr.w        r4, [sb, #0x18]
004adba0: cbz          r3, #0x4adc08
004adba2: ldr          r3, [r7, #0x10]
004adba4: cbz          r3, #0x4adc08
004adba6: ldr          r3, [r7, #0x14]
004adba8: cbz          r3, #0x4adc08
004adbaa: cbz          r4, #0x4adc08
004adbac: ldrsh.w      r3, [r7, #0x34]
004adbb0: vldr         s1, [r7, #0xd8]
004adbb4: vldr         s0, [r7, #0xd4]
004adbb8: str          r3, [sp, #8]
004adbba: ldrsh.w      r3, [r7, #0x32]
004adbbe: add          r2, sp, #0x20
004adbc0: add          r1, sp, #0x24
004adbc2: str          r3, [sp, #4]
004adbc4: add          r3, sp, #0x18
004adbc6: str          r3, [sp]
004adbc8: add          r3, sp, #0x1c
004adbca: bl           #0x4adedc
004adbce: ldr          r3, [sp, #0x18]
004adbd0: mov          r2, r8
004adbd2: mov          r1, r4
004adbd4: str          r3, [sp, #8]
004adbd6: ldr          r3, [sp, #0x1c]
004adbd8: mov          r0, r7
004adbda: str          r5, [sp, #0x10]
004adbdc: str          r3, [sp, #4]
004adbde: ldr          r3, [sp, #0x20]
004adbe0: str.w        sl, [sp, #0xc]
004adbe4: str          r3, [sp]
004adbe6: ldr          r3, [sp, #0x24]
004adbe8: bl           #0x4aeac8
004adbec: cmp.w        r8, #1
004adbf0: blo          #0x4adc08
004adbf2: adds         r0, r4, #4
004adbf4: mov          r4, r8
004adbf6: ldr          r1, [r0, #-0x4]
004adbfa: ldr          r2, [r0], #4
004adbfe: add          r2, r1
004adc00: str          r2, [r0, #-0x4]
004adc04: subs         r4, r4, #1
004adc06: bne          #0x4adbf6
004adc08: ldr.w        r1, [sb, #0xc]
004adc0c: add.w        r2, r7, #0xc0
004adc10: str          r2, [sp, #4]
004adc12: mov          r2, r7
004adc14: mov          r3, sl
004adc16: str.w        r8, [sp, #8]
004adc1a: bl           #0x4add70
004adc1e: add          sp, #0x2c
004adc20: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
