==== func 00419c70 len 116
00419c70: push.w     {fp, lr}
00419c74: mov        fp, sp
00419c76: ldrb       r3, [r1]
00419c78: strb.w     r3, [r0, #0x698]
00419c7c: ldrb       r2, [r1, #2]
00419c7e: ldrb       r3, [r1, #4]
00419c80: orr.w      r2, r3, r2, lsl #8
00419c84: ldr        r3, [r0, #0x44]
00419c86: str.w      r2, [r3, #0x444]
00419c8a: ldrh       r2, [r1, #0xc]
00419c8c: ldrh       r3, [r1, #6]
00419c8e: bfc        r2, #0xa, #0x16
00419c92: bfc        r3, #0xa, #0x16
00419c96: orr.w      r2, r3, r2, lsl #10
00419c9a: ldrh       r3, [r1, #8]
00419c9c: bfc        r3, #0xa, #0x16
00419ca0: orr.w      r2, r3, r2, lsl #10
00419ca4: ldr        r3, [r0, #0x44]
00419ca6: str.w      r2, [r3, #0x448]
00419caa: ldrh       r2, [r1, #0xa]
00419cac: ldrh       r3, [r1, #0xe]
00419cae: bfc        r2, #0xa, #0x16
00419cb2: bfc        r3, #0xa, #0x16
00419cb6: orr.w      r2, r3, r2, lsl #10
00419cba: ldrh       r3, [r1, #0x10]
00419cbc: bfc        r3, #0xa, #0x16
00419cc0: orr.w      r2, r3, r2, lsl #10
00419cc4: ldr        r3, [r0, #0x44]
00419cc6: str.w      r2, [r3, #0x44c]
00419cca: ldrh       r2, [r1, #0x12]
00419ccc: ldrh       r3, [r1, #0x14]
00419cce: bfc        r2, #0xa, #0x16
00419cd2: bfc        r3, #0xa, #0x16
00419cd6: orr.w      r2, r3, r2, lsl #10
00419cda: ldr        r3, [r0, #0x44]
00419cdc: str.w      r2, [r3, #0x450]
00419ce0: pop.w      {fp, pc}
