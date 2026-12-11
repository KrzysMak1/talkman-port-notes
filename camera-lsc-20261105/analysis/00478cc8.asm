00478cc8: push.w       {r4, r5, r6, r7, fp, lr}
00478ccc: add.w        fp, sp, #0x10
00478cd0: sub          sp, #0x20
00478cd2: mov          r4, r1
00478cd4: ldr          r0, [r4, #4]
00478cd6: mov          r6, r3
00478cd8: mov          r7, r2
00478cda: orr          r3, r0, #1
00478cde: str          r3, [r4, #4]
00478ce0: cmp          r7, #3
00478ce2: bne          #0x478cf8
00478ce4: ldr          r0, [r6, #4]
00478ce6: cmp          r0, #1
00478ce8: bne          #0x478cf8
00478cea: bic          r3, r3, #1
00478cee: str          r3, [r4, #4]
00478cf0: movs         r0, #0
00478cf2: add          sp, #0x20
00478cf4: pop.w        {r4, r5, r6, r7, fp, pc}
00478cf8: ldr          r5, [r6, #0x58]
00478cfa: cmp          r5, #0
00478cfc: beq          #0x478cf0
00478cfe: ldr          r2, [pc, #0x58] ; literal 0x10500004
00478d00: ldr          r1, [pc, #0x50] ; literal 0x1040000d
00478d02: movs         r3, #0x18
00478d04: mov          r0, r4
00478d06: bl           #0x46bcb4
00478d0a: mov          r4, r0
00478d0c: cbnz         r4, #0x478d18
00478d0e: mvn          r0, #0x106
00478d12: add          sp, #0x20
00478d14: pop.w        {r4, r5, r6, r7, fp, pc}
00478d18: ldrb.w       r3, [r5, #0xbce]
00478d1c: movs         r0, #0
00478d1e: cbz          r3, #0x478d4e
00478d20: ldr          r3, [r6, #0x3c]
00478d22: ldrh.w       r2, [r6, #0x44]
00478d26: addw         r1, r5, #0xbb4
00478d2a: str          r3, [sp, #0x10]
00478d2c: ldr          r3, [r6, #0x40]
00478d2e: str          r2, [sp]
00478d30: mov          r2, r7
00478d32: str          r3, [sp, #0x14]
00478d34: ldr.w        r3, [r6, #0x98]
00478d38: mov          r0, r4
00478d3a: str          r3, [sp, #8]
00478d3c: ldr.w        r3, [r5, #0xbe0]
00478d40: str          r3, [sp, #4]
00478d42: ldrh.w       r3, [sp, #0x16]
00478d46: bl           #0x478b88
00478d4a: cmp          r0, #0
00478d4c: bne          #0x478cf2
00478d4e: add          sp, #0x20
00478d50: pop.w        {r4, r5, r6, r7, fp, pc}
