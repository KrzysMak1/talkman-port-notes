1003ff54: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
1003ff58: add.w        fp, sp, #0x1c
1003ff5c: sub          sp, #0x84
1003ff5e: mov          r7, r0
1003ff60: adds         r0, #0xc
1003ff62: mov          r8, r3
1003ff64: mov          sb, r2
1003ff66: mov          sl, r1
1003ff68: bl           #0x100bb520
1003ff6c: mov          r6, r0
1003ff6e: cbz          r6, #0x1003ff8e
1003ff70: movw         r4, #0xcc40
1003ff74: movt         r4, #0x1024
1003ff78: ldr          r3, [sp, #0xa8]
1003ff7a: str.w        r4, [sl]
1003ff7e: str.w        r4, [sb]
1003ff82: str.w        r4, [r8]
1003ff86: str          r4, [r3]
1003ff88: add          sp, #0x84
1003ff8a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
1003ff8e: ldr          r4, [r7, #8]
1003ff90: movs         r5, #0
1003ff92: cbz          r4, #0x1003ffac
1003ff94: movs         r1, #0xd
1003ff96: mov          r0, r4
1003ff98: bl           #0x100a7ef8
1003ff9c: cbz          r0, #0x1003ffac
1003ff9e: ldrb.w       r3, [r4, #0x28]
1003ffa2: mov          r5, r4
1003ffa4: cbz          r3, #0x1003ffac
1003ffa6: ldr          r3, [r4, #0x10]
1003ffa8: adds         r3, r3, #1
1003ffaa: str          r3, [r4, #0x10]
1003ffac: movw         r3, #0xd0
1003ffb0: movt         r3, #0x102d
1003ffb4: ldr          r4, [sp, #0xa8]
1003ffb6: add          r2, sp, #0x60
1003ffb8: str          r3, [sp, #0x78]
1003ffba: ldr          r3, [r4, #4]
1003ffbc: add          r1, sp, #0x68
1003ffbe: add          r0, sp, #0x70
1003ffc0: str          r3, [sp, #0x7c]
1003ffc2: ldr          r3, [r4, #8]
1003ffc4: str          r3, [sp, #0x80]
1003ffc6: movw         r3, #0xf8
1003ffca: movt         r3, #0x102d
1003ffce: str          r3, [sp, #0x60]
1003ffd0: ldr.w        r3, [r8, #4]
1003ffd4: str          r3, [sp, #0x64]
1003ffd6: movw         r3, #0xe4
1003ffda: movt         r3, #0x102d
1003ffde: str          r3, [sp, #0x68]
1003ffe0: ldr.w        r3, [sb, #4]
1003ffe4: str          r3, [sp, #0x6c]
1003ffe6: movw         r3, #0x10c
1003ffea: movt         r3, #0x102d
1003ffee: str          r3, [sp, #0x70]
1003fff0: ldr.w        r3, [sl, #4]
1003fff4: str          r3, [sp, #0x74]
1003fff6: ldr          r3, [sp, #0xc4]
1003fff8: str          r3, [sp, #0x18]
1003fffa: ldr          r3, [sp, #0xbc]
1003fffc: str          r3, [sp, #0x10]
1003fffe: ldr          r3, [sp, #0xb8]
10040000: str          r3, [sp, #0xc]
10040002: ldr          r3, [sp, #0xb4]
10040004: str          r3, [sp, #8]
10040006: ldr          r3, [sp, #0xb0]
10040008: str          r3, [sp, #4]
1004000a: ldr          r3, [sp, #0xac]
1004000c: str          r3, [sp]
1004000e: add          r3, sp, #0x78
10040010: bl           #0x100453bc
10040014: mov          r2, r0
10040016: ldr          r0, [r7, #8]
10040018: str          r2, [r7, #4]
1004001a: cbz          r0, #0x10040084
1004001c: ldrb.w       r3, [r0, #0x28]
10040020: cbz          r3, #0x10040084
10040022: movs         r3, #0x1a
10040024: str          r3, [sp, #0x58]
10040026: ldr          r3, [sp, #0xc4]
10040028: str          r2, [sp, #0x5c]
1004002a: movs         r2, #0x3e
1004002c: str          r3, [sp, #0x54]
1004002e: movs         r3, #0x41
10040030: str          r3, [sp, #0x50]
10040032: ldr          r3, [sp, #0xc0]
10040034: str          r2, [sp, #0x30]
10040036: str          r2, [sp, #0x28]
10040038: str          r3, [sp, #0x4c]
1004003a: movs         r3, #0x23
1004003c: str          r3, [sp, #0x48]
1004003e: ldr          r3, [sp, #0xbc]
10040040: str          r2, [sp, #0x20]
10040042: movs         r2, #0x8b
10040044: str          r3, [sp, #0x44]
10040046: movs         r3, #0x40
10040048: str          r3, [sp, #0x40]
1004004a: ldr          r3, [sp, #0xb8]
1004004c: str          r4, [sp, #0x1c]
1004004e: str.w        r8, [sp, #0x14]
10040052: str          r3, [sp, #0x3c]
10040054: movs         r3, #0x3f
10040056: str          r3, [sp, #0x38]
10040058: ldr          r3, [sp, #0xb4]
1004005a: str.w        sb, [sp, #0xc]
1004005e: str.w        sl, [sp, #4]
10040062: str          r3, [sp, #0x34]
10040064: ldr          r3, [sp, #0xb0]
10040066: str          r3, [sp, #0x2c]
10040068: ldr          r3, [sp, #0xac]
1004006a: str          r3, [sp, #0x24]
1004006c: movs         r3, #0x3d
1004006e: str          r3, [sp, #0x18]
10040070: movs         r3, #0x3c
10040072: str          r3, [sp, #0x10]
10040074: movs         r3, #0x3b
10040076: str          r3, [sp, #8]
10040078: movs         r3, #0x3a
1004007a: str          r3, [sp]
1004007c: movs         r3, #0xc
1004007e: movs         r1, #0xd
10040080: bl           #0x100a6ed8
10040084: ldr          r3, [r7, #4]
10040086: cbnz         r3, #0x1004008c
10040088: mvn          r6, #0x102
1004008c: cbz          r5, #0x1004009a
1004008e: ldrb.w       r3, [r5, #0x28]
10040092: cbz          r3, #0x1004009a
10040094: ldr          r3, [r5, #0x10]
10040096: subs         r3, r3, #1
10040098: str          r3, [r5, #0x10]
1004009a: movw         r3, #0xcc40
1004009e: movt         r3, #0x1024
100400a2: mov          r0, r6
100400a4: str.w        r3, [sl]
100400a8: str.w        r3, [sb]
100400ac: str.w        r3, [r8]
100400b0: str          r3, [r4]
100400b2: add          sp, #0x84
100400b4: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
