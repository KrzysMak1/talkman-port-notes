00492c98: push.w       {r2, r3, r4, r5, fp, lr}
00492c9c: add.w        fp, sp, #0x10
00492ca0: ldr.w        r3, [r1, #0x94]
00492ca4: mov          r5, r2
00492ca6: cbnz         r3, #0x492ce2
00492ca8: ldr.w        r4, [r1, #0x9c]
00492cac: cbz          r4, #0x492cc0
00492cae: ldr.w        r3, [r1, #0xa0]
00492cb2: cbz          r3, #0x492cc0
00492cb4: ldr.w        r3, [r1, #0xac]
00492cb8: cbz          r3, #0x492cc0
00492cba: ldr.w        r3, [r1, #0xb0]
00492cbe: cbnz         r3, #0x492d04
00492cc0: ldr.w        r3, [r1, #0xb0]
00492cc4: ldr.w        r2, [r1, #0xa0]
00492cc8: movw         r0, #0xec98
00492ccc: movt         r0, #0x57
00492cd0: str          r3, [sp]
00492cd2: ldr.w        r3, [r1, #0xac]
00492cd6: mov          r1, r4
00492cd8: bl           #0x442b80
00492cdc: movs         r0, #0
00492cde: pop.w        {r2, r3, r4, r5, fp, pc}
00492ce2: cmp          r3, #1
00492ce4: bne          #0x492d36
00492ce6: ldr.w        r4, [r1, #0x9c]
00492cea: cbz          r4, #0x492d14
00492cec: ldr.w        r3, [r1, #0xa4]
00492cf0: cbz          r3, #0x492d14
00492cf2: ldr.w        r3, [r1, #0xa8]
00492cf6: cbz          r3, #0x492d14
00492cf8: ldr.w        r3, [r1, #0xac]
00492cfc: cbz          r3, #0x492d14
00492cfe: ldr.w        r3, [r1, #0xb0]
00492d02: cbz          r3, #0x492d14
00492d04: bl           #0x493a2c
00492d08: cbz          r0, #0x492d36
00492d0a: movs         r3, #1
00492d0c: strb         r3, [r5]
00492d0e: movs         r0, #0
00492d10: pop.w        {r2, r3, r4, r5, fp, pc}
00492d14: ldr.w        r3, [r1, #0xb0]
00492d18: ldr.w        r2, [r1, #0xa4]
00492d1c: movw         r0, #0xecf0
00492d20: movt         r0, #0x57
00492d24: str          r3, [sp, #4]
00492d26: ldr.w        r3, [r1, #0xac]
00492d2a: str          r3, [sp]
00492d2c: ldr.w        r3, [r1, #0xa8]
00492d30: mov          r1, r4
00492d32: bl           #0x442b80
00492d36: movs         r0, #0
00492d38: pop.w        {r2, r3, r4, r5, fp, pc}
