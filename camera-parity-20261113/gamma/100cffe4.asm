100cffe4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
100cffe8: add.w        fp, sp, #0x1c
100cffec: bl           #0x10036108
100cfff0: sub          sp, #0x50
100cfff2: strd         r3, r1, [sp, #0x2c]
100cfff6: mov          r6, r0
100cfff8: ldr          r3, [sp, #0x7c]
100cfffa: ldr          r4, [r6, #0x54]
100cfffc: ldr.w        sb, [sp, #0x78]
100d0000: str          r3, [sp, #0x34]
100d0002: mov          sl, r2
100d0004: cmp          r4, #0
100d0006: beq.w        #0x100d011a
100d000a: ldrb.w       r8, [r4, #0x354]
100d000e: cmp.w        r8, #0
100d0012: beq.w        #0x100d011a
100d0016: ldr.w        r2, [r4, #0x358]
100d001a: cmp          r2, #0
100d001c: beq          #0x100d011a
100d001e: ldr.w        r7, [r4, #0x35c]
100d0022: cmp          r7, #0
100d0024: beq          #0x100d011a
100d0026: ldr.w        r4, [r4, #0x33c]
100d002a: cmp          r4, #0
100d002c: beq          #0x100d011a
100d002e: mul          r1, r1, sl
100d0032: movs         r3, #0
100d0034: adds         r1, #0x80
100d0036: lsrs         r1, r1, #8
100d0038: uxth         r0, r1
100d003a: str          r3, [sp, #0x28]
100d003c: mov          r1, r8
100d003e: add          r3, sp, #0x28
100d0040: bl           #0x100d2030
100d0044: ldr          r3, [sp, #0x28]
100d0046: mov          r5, r0
100d0048: cmp          r3, r8
100d004a: bhs          #0x100d009c
100d004c: ldrb         r3, [r7, r3]
100d004e: cmp          r5, #0
100d0050: strb.w       r3, [sb]
100d0054: bne          #0x100d010e
100d0056: ldrd         r1, r3, [sp, #0x30]
100d005a: ldr          r2, [r6, #0x54]
100d005c: str          r3, [sp, #0x20]
100d005e: ldr          r3, [r2, #0x5c]
100d0060: str          r3, [sp, #0x1c]
100d0062: ldr          r3, [r2, #0x64]
100d0064: str          r3, [sp, #0x18]
100d0066: ldr          r3, [r2, #0x60]
100d0068: str          r3, [sp, #0x14]
100d006a: ldrb.w       r3, [r2, #0x58]
100d006e: str          r3, [sp, #0x10]
100d0070: ldrb.w       r3, [r2, #0x5a]
100d0074: str          r3, [sp, #0xc]
100d0076: ldrb.w       r3, [r2, #0x59]
100d007a: str          r3, [sp, #8]
100d007c: ldr.w        r3, [r2, #0x34c]
100d0080: str          r3, [sp, #4]
100d0082: ldr.w        r3, [r2, #0x33c]
100d0086: mov          r2, sl
100d0088: str          r3, [sp]
100d008a: ldr          r3, [sp, #0x2c]
100d008c: bl           #0x100ed4ac
100d0090: mov          r5, r0
100d0092: add          sp, #0x50
100d0094: bl           #0x10036120
100d0098: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100d009c: mvn          r5, #0x104
100d00a0: movs         r3, #0
100d00a2: mov          r0, r5
100d00a4: add          r1, sp, #0x38
100d00a6: strb.w       r3, [sp, #0x38]
100d00aa: str.w        r3, [sp, #0x39]
100d00ae: str.w        r3, [sp, #0x3d]
100d00b2: str.w        r3, [sp, #0x41]
100d00b6: str.w        r3, [sp, #0x45]
100d00ba: strh.w       r3, [sp, #0x49]
100d00be: strb.w       r3, [sp, #0x4b]
100d00c2: bl           #0x100b7898
100d00c6: ldr          r3, [r6, #4]
100d00c8: cbz          r3, #0x100d010e
100d00ca: mov          r0, r3
100d00cc: ldr          r3, [r3]
100d00ce: ldr          r3, [r3, #4]
100d00d0: blx          r3
100d00d2: cbz          r0, #0x100d010e
100d00d4: ldr          r3, [r6, #4]
100d00d6: mov          r0, r3
100d00d8: ldr          r3, [r3]
100d00da: ldr          r3, [r3, #4]
100d00dc: blx          r3
100d00de: ldr          r4, [r0, #4]
100d00e0: cbz          r4, #0x100d010e
100d00e2: add          r3, sp, #0x38
100d00e4: mov          r0, r4
100d00e6: ldr          r4, [r4]
100d00e8: str          r3, [sp, #8]
100d00ea: movw         r3, #0x95f8
100d00ee: movt         r3, #0x102d
100d00f2: movw         r2, #0x9460
100d00f6: movt         r2, #0x102d
100d00fa: movw         r1, #0x76e8
100d00fe: movt         r1, #0x102d
100d0102: ldr          r4, [r4, #0xc]
100d0104: str          r3, [sp]
100d0106: mov.w        r3, #0x3ec
100d010a: str          r5, [sp, #4]
100d010c: blx          r4
100d010e: mov          r0, r5
100d0110: add          sp, #0x50
100d0112: bl           #0x10036120
100d0116: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
100d011a: mvn          r0, #0x106
100d011e: add          sp, #0x50
100d0120: bl           #0x10036120
100d0124: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
