00530ba4: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
00530ba8: add.w        fp, sp, #0x20
00530bac: mov          r5, r0
00530bae: ldr          r6, [r5, #4]
00530bb0: movw         r3, #0x4fd4
00530bb4: movs         r4, #0
00530bb6: ldrb         r3, [r6, r3]
00530bb8: mov          sb, r4
00530bba: movw         r8, #0x4fd0
00530bbe: cmp          r3, #0
00530bc0: beq          #0x530c80
00530bc2: movs         r3, #0
00530bc4: ldr          r0, [pc, #0xf4]
00530bc6: strb.w       r3, [sp]
00530bca: ldr.w        r2, [r6, r8]
00530bce: mov          r1, sp
00530bd0: bl           #0x43c318
00530bd4: mov          r4, r0
00530bd6: cbz          r4, #0x530be4
00530bd8: ldr          r1, [pc, #0xf8]
00530bda: ldr          r0, [pc, #0xf4]
00530bdc: mov          r2, r4
00530bde: bl           #0x426700
00530be2: b            #0x530cb6
00530be4: ldrb.w       r3, [sp]
00530be8: cbz          r3, #0x530bfc
00530bea: ldr          r3, [r5, #4]
00530bec: cbz          r3, #0x530bf2
00530bee: adds         r1, r3, #4
00530bf0: b            #0x530bf4
00530bf2: movs         r1, #0
00530bf4: mov          r0, r5
00530bf6: bl           #0x530cd8
00530bfa: b            #0x530c76
00530bfc: ldr          r3, [r5]
00530bfe: mov          r0, r5
00530c00: ldr          r3, [r3, #0x18]
00530c02: blx          r3
00530c04: mov          r4, r0
00530c06: cbz          r4, #0x530c0e
00530c08: ldr          r1, [pc, #0xc0]
00530c0a: ldr          r0, [pc, #0xbc]
00530c0c: b            #0x530bdc
00530c0e: movw         r3, #0x4fd6
00530c12: ldrb         r3, [r6, r3]
00530c14: cbz          r3, #0x530c78
00530c16: ldr          r3, [r5, #4]
00530c18: mov          r0, r5
00530c1a: adds         r1, r3, #4
00530c1c: bl           #0x530dfc
00530c20: ldr          r3, [r5, #4]
00530c22: ldr          r7, [pc, #0xa0]
00530c24: ldr.w        r1, [r6, r8]
00530c28: mov          r0, r5
00530c2a: adds         r2, r3, r7
00530c2c: ldr          r3, [r5]
00530c2e: ldr          r3, [r3, #0xc]
00530c30: blx          r3
00530c32: mov          r4, r0
00530c34: cbnz         r4, #0x530c78
00530c36: ldr          r3, [r5, #4]
00530c38: mov          r0, r5
00530c3a: adds         r1, r3, r7
00530c3c: bl           #0x5319f4
00530c40: mov          r4, r0
00530c42: cbnz         r4, #0x530c78
00530c44: ldr          r1, [r5, #4]
00530c46: movw         r3, #0xc91c
00530c4a: mov          r0, r5
00530c4c: adds         r2, r1, #4
00530c4e: add          r1, r3
00530c50: ldr          r3, [r5]
00530c52: ldr          r3, [r3, #0x10]
00530c54: blx          r3
00530c56: mov          r4, r0
00530c58: cbnz         r4, #0x530c78
00530c5a: movw         r3, #0x4fcc
00530c5e: ldr          r3, [r6, r3]
00530c60: ldr          r2, [r3, #0x20]
00530c62: ldr          r3, [pc, #0x5c]
00530c64: ldrb         r3, [r2, r3]
00530c66: cbz          r3, #0x530c78
00530c68: ldr          r2, [r5, #4]
00530c6a: movw         r3, #0x27e8
00530c6e: mov          r0, r5
00530c70: adds         r1, r2, r3
00530c72: bl           #0x530d68
00530c76: mov          r4, r0
00530c78: mov          r0, r5
00530c7a: bl           #0x530688
00530c7e: b            #0x530c8c
00530c80: movw         r3, #0x27e8
00530c84: strb.w       sb, [r6, r3]
00530c88: strb.w       sb, [r6, #4]
00530c8c: movw         r3, #0x4fd5
00530c90: strb.w       sb, [r6, r3]
00530c94: adds         r3, r3, #2
00530c96: ldr.w        r1, [r6, r8]
00530c9a: strb.w       sb, [r6, r3]
00530c9e: movs         r3, #0
00530ca0: add          r0, sp, #4
00530ca2: str          r3, [sp, #4]
00530ca4: bl           #0x43c2b0
00530ca8: ldr          r3, [sp, #4]
00530caa: ldr          r1, [pc, #0x10]
00530cac: movs         r2, #0
00530cae: mov          r0, r3
00530cb0: ldr          r3, [r3]
00530cb2: ldr          r3, [r3, #0xc]
00530cb4: blx          r3
00530cb6: mov          r0, r4
00530cb8: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
