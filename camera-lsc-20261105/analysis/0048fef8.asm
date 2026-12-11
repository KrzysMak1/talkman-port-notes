0048fef8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0048fefc: add.w        fp, sp, #0x1c
0048ff00: sub          sp, #0x54
0048ff02: add.w        r7, r3, #0x48
0048ff06: ldm.w        r7, {r2, r4, r5, r6}
0048ff0a: mov          sb, r0
0048ff0c: ldrb         r0, [r1]
0048ff0e: add.w        lr, sp, #0x40
0048ff12: stm.w        lr, {r2, r4, r5, r6}
0048ff16: ldr          r2, [r7, #0x10]
0048ff18: str          r0, [sp, #0x38]
0048ff1a: mov          r8, r3
0048ff1c: ldr          r3, [r3]
0048ff1e: str.w        r2, [lr, #0x10]
0048ff22: ldr          r2, [sp, #0x78]
0048ff24: str          r3, [sp, #0x3c]
0048ff26: ldrd         r6, r7, [r8, #4]
0048ff2a: ldr          r3, [r2, #4]
0048ff2c: ldr.w        sl, [r8, #0xc]
0048ff30: cmp          r3, #4
0048ff32: beq          #0x48ff3c
0048ff34: cmp          r3, #2
0048ff36: it           ne
0048ff38: movne        r5, #0
0048ff3a: bne          #0x48ff3e
0048ff3c: movs         r5, #1
0048ff3e: ldr.w        r3, [r8, #0x2c]
0048ff42: ldrd         r1, r2, [r1, #4]
0048ff46: vldr         s0, [r8, #0x34]
0048ff4a: str          r0, [sp, #0xc]
0048ff4c: mov          r0, sb
0048ff4e: str          r3, [sp]
0048ff50: str          r5, [sp, #8]
0048ff52: bl           #0x48ffc4
0048ff56: ldr.w        r3, [r8, #0x30]
0048ff5a: ldr          r2, [sp, #0x3c]
0048ff5c: str          r0, [sp, #0x20]
0048ff5e: str          r3, [sp, #0x30]
0048ff60: ldr          r3, [sp, #0x38]
0048ff62: ldr.w        r0, [sb, #8]
0048ff66: add.w        r4, sb, #0xf8
0048ff6a: str          r3, [sp, #0x28]
0048ff6c: ldr.w        r3, [r8, #0x24]
0048ff70: add          r1, sp, #0x40
0048ff72: str          r4, [sp, #0x34]
0048ff74: str          r3, [sp, #0x1c]
0048ff76: ldr.w        r3, [r8, #0x20]
0048ff7a: str          r5, [sp, #0x2c]
0048ff7c: str.w        sl, [sp, #4]
0048ff80: str          r3, [sp, #0x18]
0048ff82: ldr.w        r3, [r8, #0x1c]
0048ff86: str          r7, [sp]
0048ff88: str          r3, [sp, #0x14]
0048ff8a: ldr.w        r3, [r8, #0x18]
0048ff8e: str          r3, [sp, #0x10]
0048ff90: ldr.w        r3, [r8, #0x14]
0048ff94: str          r3, [sp, #0xc]
0048ff96: ldr.w        r3, [r8, #0x10]
0048ff9a: str          r3, [sp, #8]
0048ff9c: mov          r3, r6
0048ff9e: bl           #0x4b767c
0048ffa2: add.w        r1, sb, #0x5c
0048ffa6: mov          r2, r4
0048ffa8: bl           #0x4902b4
0048ffac: add.w        r1, sb, #0xb4
0048ffb0: bl           #0x490344
0048ffb4: strd         r6, r7, [sb, #0x2bc]
0048ffb8: str.w        sl, [sb, #0x2c4]
0048ffbc: add          sp, #0x54
0048ffbe: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
