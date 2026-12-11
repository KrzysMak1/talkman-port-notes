00428af4: push.w       {r4, r5, r6, fp, lr}
00428af8: add.w        fp, sp, #0xc
00428afc: sub          sp, #0x14
00428afe: mov          r5, r0
00428b00: ldr          r3, [r5, #0xc]
00428b02: cmp          r3, #2
00428b04: it           ne
00428b06: movne        r4, #0xd
00428b08: bne          #0x428b64
00428b0a: ldr          r3, [r5, #0x10]
00428b0c: ldr          r0, [r5, #8]
00428b0e: add.w        r2, r5, #0x14
00428b12: add.w        r1, r3, r3, lsl #5
00428b16: ldr          r3, [pc, #0x54] ; 0x609eb0
00428b18: ldr.w        r1, [r3, r1, lsl #2]
00428b1c: bl           #0x412154
00428b20: mov          r4, r0
00428b22: movs         r6, #0
00428b24: cbnz         r4, #0x428b52
00428b26: mov          r0, r5
00428b28: bl           #0x42a098
00428b2c: mov          r4, r0
00428b2e: cbnz         r4, #0x428b52
00428b30: ldr          r0, [r5, #0x14]
00428b32: movs         r3, #0
00428b34: movs         r2, #0
00428b36: movs         r1, #0
00428b38: str          r6, [sp, #8]
00428b3a: str          r6, [sp, #4]
00428b3c: str          r6, [sp]
00428b3e: bl           #0x4122cc
00428b42: mov          r4, r0
00428b44: cbnz         r4, #0x428b52
00428b46: ldr          r3, [r5]
00428b48: mov          r0, r5
00428b4a: ldr.w        r3, [r3, #0xe4]
00428b4e: blx          r3
00428b50: mov          r4, r0
00428b52: ldr          r0, [r5, #0x14]
00428b54: cbz          r0, #0x428b5e
00428b56: cbz          r4, #0x428b60
00428b58: bl           #0x412328
00428b5c: str          r6, [r5, #0x14]
00428b5e: cbnz         r4, #0x428b64
00428b60: movs         r3, #3
00428b62: str          r3, [r5, #0xc]
00428b64: mov          r0, r4
00428b66: add          sp, #0x14
00428b68: pop.w        {r4, r5, r6, fp, pc}
