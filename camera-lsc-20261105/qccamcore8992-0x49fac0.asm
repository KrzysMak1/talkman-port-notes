0049fac0: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0049fac4: add.w        fp, sp, #0x28
0049fac8: movw         r4, #0x2030
0049facc: movt         r4, #0x5a
0049fad0: mov          r7, r2
0049fad2: ldr          r2, [pc, #0x78]
0049fad4: ldr          r4, [r4]
0049fad6: mov          r8, r1
0049fad8: mov          sb, r0
0049fada: movs         r1, #0xc
0049fadc: mov.w        r0, #0x200
0049fae0: mov          r6, r3
0049fae2: blx          r4
0049fae4: mov          r5, r0
0049fae6: cbz          r5, #0x49fb32
0049fae8: movs         r3, #0
0049faea: strd         r3, r3, [r5, #4]
0049faee: ldr          r3, [sp, #0x38]
0049faf0: movw         r4, #0x8b78
0049faf4: movt         r4, #0x5e
0049faf8: mov          r2, r6
0049fafa: str          r3, [sp, #4]
0049fafc: ldr          r3, [sp, #0x34]
0049fafe: str          r4, [r5]
0049fb00: ldr          r4, [sp, #0x3c]
0049fb02: str          r3, [sp]
0049fb04: ldr          r3, [sp, #0x30]
0049fb06: mov          r1, r7
0049fb08: mov          r0, sb
0049fb0a: str.w        r8, [sp, #0xc]
0049fb0e: str          r4, [sp, #8]
0049fb10: bl           #0x4d4d94
0049fb14: str          r0, [r5, #4]
0049fb16: cbnz         r0, #0x49fb34
0049fb18: ldr          r3, [r5]
0049fb1a: movs         r1, #0
0049fb1c: mov          r0, r5
0049fb1e: ldr          r3, [r3]
0049fb20: blx          r3
0049fb22: movw         r3, #0x2148
0049fb26: movt         r3, #0x5a
0049fb2a: ldr          r1, [pc, #0x20]
0049fb2c: mov          r0, r5
0049fb2e: ldr          r3, [r3]
0049fb30: blx          r3
0049fb32: movs         r5, #0
0049fb34: movw         r0, #0x140
0049fb38: movt         r0, #0x58
0049fb3c: mov          r1, r5
0049fb3e: bl           #0x442b80
0049fb42: mov          r0, r5
0049fb44: add          sp, #0x10
0049fb46: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
