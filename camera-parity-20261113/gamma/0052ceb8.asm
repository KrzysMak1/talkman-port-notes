0052ceb8: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0052cebc: add.w        fp, sp, #0x1c
0052cec0: sub          sp, #0x24
0052cec2: mov          r6, r0
0052cec4: ldr          r4, [r6, #4]
0052cec6: mov          sl, r1
0052cec8: add          r0, sp, #0x10
0052ceca: ldr          r1, [r4, #0x20]
0052cecc: mov          r8, r3
0052cece: mov          sb, r2
0052ced0: bl           #0x43c27c
0052ced4: mov          r4, r0
0052ced6: cmp          r4, #0
0052ced8: bne          #0x52cfc6
0052ceda: ldr          r3, [sp, #0x10]
0052cedc: add          r1, sp, #0x14
0052cede: mov          r0, r3
0052cee0: ldr          r3, [r3]
0052cee2: ldr          r3, [r3, #4]
0052cee4: blx          r3
0052cee6: mov          r4, r0
0052cee8: cmp          r4, #0
0052ceea: bne          #0x52cfc6
0052ceec: ldr          r2, [sp, #0x14]
0052ceee: movw         r3, #0x3cd0
0052cef2: adds         r7, r2, r3
0052cef4: movw         r3, #0x3ccc
0052cef8: ldrb         r3, [r2, r3]
0052cefa: cmp          r3, #0
0052cefc: ldr          r3, [r6, #8]
0052cefe: mov          r0, r3
0052cf00: ldr          r3, [r3]
0052cf02: beq          #0x52cf34
0052cf04: ldr          r3, [r3, #0x3c]
0052cf06: add          r1, sp, #0x18
0052cf08: blx          r3
0052cf0a: cbz          r0, #0x52cf12
0052cf0c: movs         r3, #0
0052cf0e: strd         r3, r3, [sp, #0x18]
0052cf12: ldr          r3, [sp, #0x1c]
0052cf14: add          r1, sp, #8
0052cf16: mov          r2, r7
0052cf18: str          r3, [sp, #0xc]
0052cf1a: ldrb.w       r3, [sp, #0x18]
0052cf1e: mov          r0, r6
0052cf20: str.w        r8, [sp, #4]
0052cf24: strb.w       r3, [sp, #8]
0052cf28: mov          r3, sl
0052cf2a: str.w        sb, [sp]
0052cf2e: bl           #0x52cfd0
0052cf32: b            #0x52cf9c
0052cf34: ldr.w        r3, [r3, #0x9c]
0052cf38: add          r1, sp, #8
0052cf3a: blx          r3
0052cf3c: cbz          r0, #0x52cf42
0052cf3e: movs         r5, #0
0052cf40: b            #0x52cf44
0052cf42: ldr          r5, [sp, #8]
0052cf44: ldr          r3, [r6, #4]
0052cf46: add          r0, sp, #0x18
0052cf48: ldr          r1, [r3, #0x20]
0052cf4a: bl           #0x43c27c
0052cf4e: mov          r4, r0
0052cf50: cbnz         r4, #0x52cfc6
0052cf52: ldr          r3, [sp, #0x18]
0052cf54: add          r1, sp, #8
0052cf56: mov          r0, r3
0052cf58: ldr          r3, [r3]
0052cf5a: ldr          r3, [r3, #4]
0052cf5c: blx          r3
0052cf5e: mov          r4, r0
0052cf60: cbnz         r4, #0x52cfc6
0052cf62: ldr          r1, [r7, #8]
0052cf64: cmp          r5, r1
0052cf66: bgt          #0x52cf84
0052cf68: ldr          r2, [sp, #8]
0052cf6a: movw         r3, #0x3ce1
0052cf6e: ldrb         r3, [r2, r3]
0052cf70: strh.w       r3, [sb]
0052cf74: movw         r3, #0x3ce0
0052cf78: ldrb         r3, [r2, r3]
0052cf7a: strh.w       r3, [r8]
0052cf7e: movw         r3, #0x3ce4
0052cf82: b            #0x52cfba
0052cf84: ldr          r2, [r7, #0xc]
0052cf86: cmp          r5, r2
0052cf88: bge          #0x52cfa0
0052cf8a: mov          r0, r5
0052cf8c: bl           #0x502d7c
0052cf90: mov          r3, r8
0052cf92: mov          r2, sb
0052cf94: mov          r1, sl
0052cf96: mov          r0, r6
0052cf98: bl           #0x52cc44
0052cf9c: mov          r4, r0
0052cf9e: b            #0x52cfc6
0052cfa0: ldr          r2, [sp, #8]
0052cfa2: movw         r3, #0x3ce3
0052cfa6: ldrb         r3, [r2, r3]
0052cfa8: strh.w       r3, [sb]
0052cfac: movw         r3, #0x3ce2
0052cfb0: ldrb         r3, [r2, r3]
0052cfb2: strh.w       r3, [r8]
0052cfb6: movw         r3, #0x3cf4
0052cfba: add          r2, r3
0052cfbc: movs         r3, #0x10
0052cfbe: movs         r1, #0x10
0052cfc0: mov          r0, sl
0052cfc2: bl           #0x55ae54
0052cfc6: mov          r0, r4
0052cfc8: add          sp, #0x24
0052cfca: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
