0049fc98: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0049fc9c: add.w        fp, sp, #0x20
0049fca0: movw         r4, #0x2030
0049fca4: movt         r4, #0x5a
0049fca8: mov          r6, r2
0049fcaa: ldr          r2, [pc, #0x80]
0049fcac: ldr          r4, [r4]
0049fcae: mov          r7, r1
0049fcb0: mov          sb, r0
0049fcb2: movs         r1, #0xc
0049fcb4: mov.w        r0, #0x200
0049fcb8: mov          r8, r3
0049fcba: blx          r4
0049fcbc: mov          r5, r0
0049fcbe: cbz          r5, #0x49fd16
0049fcc0: movw         r4, #0xa26c
0049fcc4: movt         r4, #0x5e
0049fcc8: movs         r3, #0
0049fcca: strd         r4, r3, [r5]
0049fcce: str          r3, [r5, #8]
0049fcd0: bl           #0x49fd60
0049fcd4: mov          r1, r6
0049fcd6: mov          r0, r7
0049fcd8: bl           #0x4da4f4
0049fcdc: ldr          r3, [sp, #0x28]
0049fcde: str          r0, [r5, #4]
0049fce0: mov          r2, r6
0049fce2: str          r3, [sp]
0049fce4: mov          r3, r8
0049fce6: mov          r1, r7
0049fce8: mov          r0, sb
0049fcea: bl           #0x4d7388
0049fcee: ldr          r3, [r5, #4]
0049fcf0: str          r0, [r5, #8]
0049fcf2: cbz          r3, #0x49fcf6
0049fcf4: cbnz         r0, #0x49fd18
0049fcf6: mov          r0, r5
0049fcf8: bl           #0x49fd60
0049fcfc: ldr          r3, [r5]
0049fcfe: movs         r1, #0
0049fd00: mov          r0, r5
0049fd02: ldr          r3, [r3]
0049fd04: blx          r3
0049fd06: movw         r3, #0x2148
0049fd0a: movt         r3, #0x5a
0049fd0e: ldr          r1, [pc, #0x1c]
0049fd10: mov          r0, r5
0049fd12: ldr          r3, [r3]
0049fd14: blx          r3
0049fd16: movs         r5, #0
0049fd18: movw         r0, #0x1c8
0049fd1c: movt         r0, #0x58
0049fd20: mov          r1, r5
0049fd22: bl           #0x442b80
0049fd26: mov          r0, r5
0049fd28: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
