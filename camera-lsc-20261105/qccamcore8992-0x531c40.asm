00531c40: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
00531c44: add.w        fp, sp, #0x20
00531c48: ldr          r4, [r0, #4]
00531c4a: ldr          r3, [pc, #0x9c]
00531c4c: mov          r6, r2
00531c4e: mov          r7, r1
00531c50: ldrb         r3, [r4, r3]
00531c52: movs         r5, #0
00531c54: adds         r0, r3, #1
00531c56: ldr          r3, [pc, #0x8c]
00531c58: ldrb         r3, [r4, r3]
00531c5a: adds         r3, r3, #1
00531c5c: mul          r3, r0, r3
00531c60: uxth         r3, r3
00531c62: strh         r3, [r6]
00531c64: ldrh         r2, [r7]
00531c66: cbnz         r2, #0x531c74
00531c68: ldr          r1, [pc, #0x74]
00531c6a: ldr          r0, [pc, #0x70]
00531c6c: bl           #0x426700
00531c70: movs         r5, #0xe
00531c72: b            #0x531cd4
00531c74: cmp          r2, #0xdd
00531c76: bne          #0x531cc6
00531c78: cmp          r3, #0xdd
00531c7a: beq          #0x531cc6
00531c7c: adds         r3, r6, #4
00531c7e: adds         r1, r7, #4
00531c80: str          r3, [sp]
00531c82: bl           #0x531cec
00531c86: mov          r5, r0
00531c88: cbnz         r5, #0x531cd4
00531c8a: add.w        r3, r6, #0x378
00531c8e: add.w        r1, r7, #0x378
00531c92: str          r3, [sp]
00531c94: bl           #0x531cec
00531c98: mov          r5, r0
00531c9a: cbnz         r5, #0x531cd4
00531c9c: add.w        r3, r6, #0xa60
00531ca0: add.w        r1, r7, #0xa60
00531ca4: str          r3, [sp]
00531ca6: bl           #0x531cec
00531caa: mov          r5, r0
00531cac: cbnz         r5, #0x531cd4
00531cae: addw         r3, r6, #0x6ec
00531cb2: addw         r1, r7, #0x6ec
00531cb6: str          r3, [sp]
00531cb8: bl           #0x531cec
00531cbc: mov          r5, r0
00531cbe: cbnz         r5, #0x531cd4
00531cc0: movs         r3, #0xdd
00531cc2: strh         r3, [r6]
00531cc4: b            #0x531cd4
00531cc6: movw         r3, #0xdd4
00531cca: mov          r1, r3
00531ccc: mov          r2, r7
00531cce: mov          r0, r6
00531cd0: bl           #0x55ae54
00531cd4: mov          r0, r5
00531cd6: add          sp, #0x10
00531cd8: pop.w        {r4, r5, r6, r7, fp, pc}
