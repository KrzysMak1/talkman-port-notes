0049ced4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0049ced8: add.w        fp, sp, #0x1c
0049cedc: sub          sp, #0x3c
0049cede: ldrb.w       r3, [r0, #0xf1]
0049cee2: mov          r7, r0
0049cee4: movs         r4, #0
0049cee6: cmp          r3, #0
0049cee8: mov          r5, r1
0049ceea: str          r7, [sp, #0x28]
0049ceec: beq.w        #0x49d084
0049cef0: ldr.w        r3, [r0, #0xf4]
0049cef4: cmp          r3, #0
0049cef6: beq.w        #0x49d084
0049cefa: ldr.w        r3, [r0, #0xf8]
0049cefe: cmp          r3, #0
0049cf00: beq.w        #0x49d084
0049cf04: ldrb.w       r3, [r0, #0xfc]
0049cf08: cmp          r3, #1
0049cf0a: it           eq
0049cf0c: moveq        r3, #1
0049cf0e: it           ne
0049cf10: movne        r3, #0
0049cf12: strb         r3, [r5, #4]
0049cf14: ldr          r3, [r5, #0xc]
0049cf16: ldrh.w       r8, [r7, #0xe4]
0049cf1a: ldrh.w       sb, [r7, #0xe2]
0049cf1e: ldrb.w       r6, [r7, #0xf1]
0049cf22: movs         r4, #0
0049cf24: str          r4, [sp, #0x10]
0049cf26: cbz          r3, #0x49cf2e
0049cf28: mov          r0, r5
0049cf2a: bl           #0x4d37a0
0049cf2e: cbz          r6, #0x49cf6c
0049cf30: mov          r1, r6
0049cf32: mov          r0, r5
0049cf34: bl           #0x4d3694
0049cf38: mov          r4, r0
0049cf3a: str          r4, [sp, #0x10]
0049cf3c: cbnz         r4, #0x49cf66
0049cf3e: movs         r4, #0
0049cf40: cbz          r6, #0x49cf60
0049cf42: ldr          r3, [r5, #0xc]
0049cf44: uxtb.w       r2, r8
0049cf48: uxtb.w       r1, sb
0049cf4c: ldr.w        r0, [r3, r4, lsl #2]
0049cf50: bl           #0x4d3518
0049cf54: str          r0, [sp, #0x10]
0049cf56: cbnz         r0, #0x49cf5e
0049cf58: adds         r4, r4, #1
0049cf5a: cmp          r4, r6
0049cf5c: blt          #0x49cf42
0049cf5e: ldr          r7, [sp, #0x28]
0049cf60: ldr          r4, [sp, #0x10]
0049cf62: strb         r6, [r5]
0049cf64: cbz          r4, #0x49cf72
0049cf66: mov          r0, r5
0049cf68: bl           #0x4d37a0
0049cf6c: cmp          r4, #0
0049cf6e: bne.w        #0x49d084
0049cf72: ldrb         r0, [r5]
0049cf74: movs         r1, #0
0049cf76: movs         r2, #0
0049cf78: str          r1, [sp, #8]
0049cf7a: cbz          r0, #0x49cf96
0049cf7c: ldr.w        r6, [r7, #0xf4]
0049cf80: ldrb         r3, [r6, r2]
0049cf82: cmp          r3, #0x15
0049cf84: beq          #0x49cf8a
0049cf86: cmp          r3, #0x16
0049cf88: bne          #0x49cf8e
0049cf8a: adds         r3, r1, #1
0049cf8c: uxtb         r1, r3
0049cf8e: adds         r2, r2, #1
0049cf90: cmp          r2, r0
0049cf92: blt          #0x49cf80
0049cf94: str          r1, [sp, #8]
0049cf96: subs         r3, r0, r1
0049cf98: uxtb         r6, r3
0049cf9a: mvn          lr, #0
0049cf9e: str          r6, [sp, #0x14]
0049cfa0: strb         r1, [r5, #1]
0049cfa2: strd         lr, lr, [sp, #0x24]
0049cfa6: mov          sl, lr
0049cfa8: cbz          r1, #0x49cfb6
0049cfaa: sub.w        lr, r0, r1
0049cfae: sub.w        sl, r0, #1
0049cfb2: strd         lr, sl, [sp, #0x24]
0049cfb6: ldrh.w       r2, [r7, #0xe4]
0049cfba: ldrh.w       r3, [r7, #0xe2]
0049cfbe: mul          r3, r2, r3
0049cfc2: movs         r2, #0
0049cfc4: cmp          r0, #0
0049cfc6: str          r3, [sp, #0x38]
0049cfc8: beq          #0x49d084
0049cfca: movs         r3, #0
0049cfcc: movw         r4, #0x45a0
0049cfd0: movt         r4, #0x5a
0049cfd4: str          r3, [sp, #0xc]
0049cfd6: ldrb         r3, [r5, #4]
0049cfd8: cbz          r3, #0x49cfe4
0049cfda: ldr.w        r3, [r7, #0x100]
0049cfde: ldrb         r0, [r3, r2]
0049cfe0: str          r0, [sp, #0x1c]
0049cfe2: b            #0x49cfe8
0049cfe4: movs         r3, #0
0049cfe6: str          r3, [sp, #0x1c]
0049cfe8: adds         r3, r2, #1
0049cfea: str          r3, [sp, #0x18]
0049cfec: ldr.w        r3, [r7, #0xf4]
0049cff0: ldrb.w       r8, [r3, r2]
0049cff4: cmp.w        r8, #0x15
0049cff8: beq          #0x49d004
0049cffa: cmp.w        r8, #0x16
0049cffe: it           ne
0049d000: movne        r0, #0
0049d002: bne          #0x49d006
0049d004: movs         r0, #1
0049d006: add.w        r3, r8, r8, lsl #1
0049d00a: add.w        r2, r4, r3, lsl #2
0049d00e: ldr.w        r3, [r4, r3, lsl #2]
0049d012: ldr.w        sb, [r2, #8]
0049d016: str          r0, [sp, #0x20]
0049d018: str          r3, [sp, #0x2c]
0049d01a: ldr          r3, [r2, #4]
0049d01c: str          r3, [sp, #0x30]
0049d01e: ldr.w        r3, [r7, #0xf8]
0049d022: str          r3, [sp, #0x34]
0049d024: cbnz         r0, #0x49d032
0049d026: mov          r4, r6
0049d028: mov.w        lr, #0
0049d02c: sub.w        sl, r6, #1
0049d030: b            #0x49d034
0049d032: mov          r4, r1
0049d034: movs         r2, #0
0049d036: cbz          r4, #0x49d05c
0049d038: ldr          r3, [r5, #0xc]
0049d03a: add.w        r0, r3, lr, lsl #2
0049d03e: ldr          r1, [r0], #4
0049d042: add.w        r6, r2, lr
0049d046: ldrb.w       r3, [r1, #0x24]
0049d04a: cbz          r3, #0x49d08c
0049d04c: ldr          r3, [r1, #0x10]
0049d04e: cmp          sb, r3
0049d050: blt          #0x49d08c
0049d052: adds         r2, r2, #1
0049d054: cmp          r2, r4
0049d056: blt          #0x49d03e
0049d058: ldr          r1, [sp, #8]
0049d05a: ldr          r6, [sp, #0x14]
0049d05c: ldr.w        sl, [sp, #0x18]
0049d060: ldr          r4, [sp, #0xc]
0049d062: ldr          r3, [sp, #0x38]
0049d064: ldr.w        lr, [sp, #0x24]
0049d068: mov          r2, sl
0049d06a: add.w        r4, r4, r3, lsl #2
0049d06e: ldrb         r3, [r5]
0049d070: str          r4, [sp, #0xc]
0049d072: movw         r4, #0x45a0
0049d076: movt         r4, #0x5a
0049d07a: cmp          sl, r3
0049d07c: ldr.w        sl, [sp, #0x28]
0049d080: blt          #0x49cfd6
0049d082: ldr          r4, [sp, #0x10]
0049d084: mov          r0, r4
0049d086: add          sp, #0x3c
0049d088: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0049d08c: cmp          sl, r6
0049d08e: ble.w        #0x49d19e
0049d092: ldr          r3, [r5, #8]
0049d094: add.w        r1, r3, sl
0049d098: ldrb         r2, [r1, #-0x1]
0049d09c: strb.w       r2, [r3, sl]
0049d0a0: ldr          r1, [r5, #0xc]
0049d0a2: add.w        r3, r1, sl, lsl #2
0049d0a6: ldr          r0, [r3, #-0x4]
0049d0aa: ldr.w        r2, [r1, sl, lsl #2]
0049d0ae: ldrb.w       r3, [r0, #0x24]
0049d0b2: strb.w       r3, [r2, #0x24]
0049d0b6: ldr          r2, [r5, #0xc]
0049d0b8: add.w        r1, r2, sl, lsl #2
0049d0bc: ldr          r0, [r1, #-0x4]
0049d0c0: ldr.w        r2, [r2, sl, lsl #2]
0049d0c4: ldrb.w       r3, [r0, #0x25]
0049d0c8: strb.w       r3, [r2, #0x25]
0049d0cc: ldr          r2, [r5, #0xc]
0049d0ce: add.w        r1, r2, sl, lsl #2
0049d0d2: ldr          r0, [r1, #-0x4]
0049d0d6: ldr.w        r2, [r2, sl, lsl #2]
0049d0da: ldrb         r3, [r0, #4]
0049d0dc: strb         r3, [r2, #4]
0049d0de: ldr          r2, [r5, #0xc]
0049d0e0: add.w        r1, r2, sl, lsl #2
0049d0e4: ldr          r0, [r1, #-0x4]
0049d0e8: ldr.w        r2, [r2, sl, lsl #2]
0049d0ec: ldr          r3, [r0, #0x10]
0049d0ee: str          r3, [r2, #0x10]
0049d0f0: ldr          r2, [r5, #0xc]
0049d0f2: add.w        r1, r2, sl, lsl #2
0049d0f6: ldr          r0, [r1, #-0x4]
0049d0fa: ldr.w        r2, [r2, sl, lsl #2]
0049d0fe: ldr          r3, [r0, #8]
0049d100: str          r3, [r2, #8]
0049d102: ldr          r2, [r5, #0xc]
0049d104: add.w        r1, r2, sl, lsl #2
0049d108: ldr          r0, [r1, #-0x4]
0049d10c: ldr.w        r2, [r2, sl, lsl #2]
0049d110: ldr          r3, [r0, #0xc]
0049d112: str          r3, [r2, #0xc]
0049d114: ldr          r2, [r5, #0xc]
0049d116: ldr.w        r4, [r2, sl, lsl #2]
0049d11a: add.w        r0, r2, sl, lsl #2
0049d11e: ldrh         r1, [r4, #2]
0049d120: ldrh         r3, [r4]
0049d122: mul          r2, r1, r3
0049d126: ldr          r1, [r0, #-0x4]
0049d12a: ldr          r0, [r4, #0x18]
0049d12c: lsls         r2, r2, #2
0049d12e: ldr          r1, [r1, #0x18]
0049d130: bl           #0x4010e0
0049d134: ldr          r3, [r5, #0xc]
0049d136: ldr.w        r4, [r3, sl, lsl #2]
0049d13a: add.w        r0, r3, sl, lsl #2
0049d13e: ldrh         r1, [r4, #2]
0049d140: ldrh         r2, [r4]
0049d142: mul          r3, r1, r2
0049d146: ldr          r1, [r0, #-0x4]
0049d14a: ldr          r0, [r4, #0x14]
0049d14c: lsls         r2, r3, #2
0049d14e: ldr          r1, [r1, #0x14]
0049d150: bl           #0x4010e0
0049d154: ldr          r3, [r5, #0xc]
0049d156: ldr.w        r4, [r3, sl, lsl #2]
0049d15a: add.w        r0, r3, sl, lsl #2
0049d15e: ldrh         r1, [r4, #2]
0049d160: ldrh         r2, [r4]
0049d162: mul          r3, r1, r2
0049d166: ldr          r1, [r0, #-0x4]
0049d16a: ldr          r0, [r4, #0x20]
0049d16c: lsls         r2, r3, #2
0049d16e: ldr          r1, [r1, #0x20]
0049d170: bl           #0x4010e0
0049d174: ldr          r3, [r5, #0xc]
0049d176: ldr.w        r4, [r3, sl, lsl #2]
0049d17a: add.w        r0, r3, sl, lsl #2
0049d17e: ldrh         r1, [r4, #2]
0049d180: ldrh         r2, [r4]
0049d182: mul          r3, r1, r2
0049d186: ldr          r1, [r0, #-0x4]
0049d18a: lsls         r2, r3, #2
0049d18c: ldr          r1, [r1, #0x1c]
0049d18e: ldr          r0, [r4, #0x1c]
0049d190: bl           #0x4010e0
0049d194: sub.w        sl, sl, #1
0049d198: cmp          sl, r6
0049d19a: bgt.w        #0x49d092
0049d19e: ldr          r3, [r5, #8]
0049d1a0: ldrd         sl, r2, [sp, #0x18]
0049d1a4: ldr          r4, [sp, #0xc]
0049d1a6: strb         r2, [r3, r6]
0049d1a8: ldr          r2, [r5, #0xc]
0049d1aa: ldr.w        r1, [r2, r6, lsl #2]
0049d1ae: ldr          r2, [sp, #0x20]
0049d1b0: strb.w       sl, [r1, #0x24]
0049d1b4: ldr          r3, [r5, #0xc]
0049d1b6: ldr.w        r0, [r3, r6, lsl #2]
0049d1ba: strb.w       r2, [r0, #0x25]
0049d1be: ldr          r2, [r5, #0xc]
0049d1c0: ldr.w        r1, [r2, r6, lsl #2]
0049d1c4: strb.w       r8, [r1, #4]
0049d1c8: ldr          r3, [r5, #0xc]
0049d1ca: ldr.w        r0, [r3, r6, lsl #2]
0049d1ce: ldr          r3, [sp, #0x2c]
0049d1d0: str.w        sb, [r0, #0x10]
0049d1d4: ldr          r2, [r5, #0xc]
0049d1d6: ldr          r0, [sp, #0x30]
0049d1d8: ldr.w        r1, [r2, r6, lsl #2]
0049d1dc: str          r3, [r1, #8]
0049d1de: ldr          r3, [r5, #0xc]
0049d1e0: ldr.w        r2, [r3, r6, lsl #2]
0049d1e4: str          r0, [r2, #0xc]
0049d1e6: ldr          r0, [sp, #0x34]
0049d1e8: cmn          r4, r0
0049d1ea: beq          #0x49d20a
0049d1ec: ldrb         r3, [r5, #4]
0049d1ee: ldrh.w       r2, [r7, #0xe4]
0049d1f2: ldrh.w       r1, [r7, #0xe2]
0049d1f6: str          r3, [sp, #4]
0049d1f8: ldr          r3, [r5, #0xc]
0049d1fa: add          r0, r4
0049d1fc: ldr.w        r3, [r3, r6, lsl #2]
0049d200: str          r3, [sp]
0049d202: ldrb.w       r3, [r7, #0xf0]
0049d206: bl           #0x49d210
0049d20a: ldr          r1, [sp, #8]
0049d20c: ldr          r6, [sp, #0x14]
0049d20e: b            #0x49d062
