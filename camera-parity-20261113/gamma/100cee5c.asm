100cee5c: push.w       {r4, r5, r6, fp, lr}
100cee60: add.w        fp, sp, #0xc
100cee64: bl           #0x10036108
100cee68: sub          sp, #0x30
100cee6a: mov          r6, r0
100cee6c: ldr          r4, [r6, #0x54]
100cee6e: cmp          r4, #0
100cee70: bne          #0x100cef00
100cee72: movs         r3, #0
100cee74: strb.w       r3, [sp, #0x18]
100cee78: str.w        r3, [sp, #0x19]
100cee7c: str.w        r3, [sp, #0x1d]
100cee80: str.w        r3, [sp, #0x21]
100cee84: str.w        r3, [sp, #0x25]
100cee88: strh.w       r3, [sp, #0x29]
100cee8c: strb.w       r3, [sp, #0x2b]
100cee90: movw         r3, #0x60d4
100cee94: movt         r3, #0x1024
100cee98: movw         r2, #0x7694
100cee9c: movt         r2, #0x102d
100ceea0: movs         r1, #0x14
100ceea2: ldr          r3, [r3]
100ceea4: add          r0, sp, #0x18
100ceea6: blx          r3
100ceea8: ldr          r3, [r6, #4]
100ceeaa: mvn          r5, #0x106
100ceeae: cbz          r3, #0x100ceef4
100ceeb0: mov          r0, r3
100ceeb2: ldr          r3, [r3]
100ceeb4: ldr          r3, [r3, #4]
100ceeb6: blx          r3
100ceeb8: cbz          r0, #0x100ceef4
100ceeba: ldr          r3, [r6, #4]
100ceebc: mov          r0, r3
100ceebe: ldr          r3, [r3]
100ceec0: ldr          r3, [r3, #4]
100ceec2: blx          r3
100ceec4: ldr          r4, [r0, #4]
100ceec6: cbz          r4, #0x100ceef4
100ceec8: add          r3, sp, #0x18
100ceeca: mov          r0, r4
100ceecc: ldr          r4, [r4]
100ceece: str          r3, [sp, #8]
100ceed0: movw         r3, #0x953c
100ceed4: movt         r3, #0x102d
100ceed8: movw         r2, #0x9460
100ceedc: movt         r2, #0x102d
100ceee0: movw         r1, #0x76e8
100ceee4: movt         r1, #0x102d
100ceee8: ldr          r4, [r4, #0xc]
100ceeea: str          r3, [sp]
100ceeec: mov.w        r3, #0x170
100ceef0: str          r5, [sp, #4]
100ceef2: blx          r4
100ceef4: mov          r0, r5
100ceef6: add          sp, #0x30
100ceef8: bl           #0x10036120
100ceefc: pop.w        {r4, r5, r6, fp, pc}
100cef00: str          r3, [sp, #0x14]
100cef02: ldr          r3, [r4, #0x64]
100cef04: str          r3, [sp, #0x10]
100cef06: ldr          r3, [r4, #0x60]
100cef08: str          r3, [sp, #0xc]
100cef0a: ldrb.w       r3, [r4, #0x5a]
100cef0e: str          r3, [sp, #8]
100cef10: ldrb.w       r3, [r4, #0x59]
100cef14: str          r3, [sp, #4]
100cef16: ldr.w        r3, [r4, #0x584]
100cef1a: str          r3, [sp]
100cef1c: ldr.w        r3, [r4, #0x524]
100cef20: bl           #0x100ed590
100cef24: add          sp, #0x30
100cef26: bl           #0x10036120
100cef2a: pop.w        {r4, r5, r6, fp, pc}
