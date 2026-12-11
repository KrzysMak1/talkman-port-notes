0044cddc: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0044cde0: add.w        fp, sp, #0x20
0044cde4: mov          r6, r0
0044cde6: ldr          r2, [r6, #8]
0044cde8: cbnz         r2, #0x44cdf0
0044cdea: ldr          r0, [pc, #0x15c] ; literal 0xfffffefe
0044cdec: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
0044cdf0: ldr.w        r3, [r2, #0x154]
0044cdf4: ldr          r3, [r3, #4]
0044cdf6: cbz          r3, #0x44ce0c
0044cdf8: ldrb.w       r3, [r3, #0x684]
0044cdfc: cbz          r3, #0x44ce0c
0044cdfe: movw         r3, #0x1a74
0044ce02: ldr          r3, [r2, r3]
0044ce04: cmp          r3, #1
0044ce06: bne          #0x44ce0c
0044ce08: movs         r1, #1
0044ce0a: b            #0x44ce0e
0044ce0c: movs         r1, #0
0044ce0e: ldr          r4, [r6, #4]
0044ce10: movw         r3, #0x9d80
0044ce14: movt         r3, #0x57
0044ce18: movw         r2, #0x9d94
0044ce1c: movt         r2, #0x57
0044ce20: mov          r0, r4
0044ce22: ldr          r4, [r4]
0044ce24: ldr          r4, [r4, #0x28]
0044ce26: blx          r4
0044ce28: ldrd         r4, r1, [r6, #4]
0044ce2c: mov          r5, r0
0044ce2e: movw         r3, #0x9d80
0044ce32: movt         r3, #0x57
0044ce36: mov          r0, r4
0044ce38: ldr          r4, [r4]
0044ce3a: movw         r2, #0x9db0
0044ce3e: movt         r2, #0x57
0044ce42: add.w        r1, r1, #0x1c80
0044ce46: ldr          r4, [r4, #0x3c]
0044ce48: ldr          r1, [r1]
0044ce4a: blx          r4
0044ce4c: and.w        r3, r0, r5
0044ce50: and          r5, r3, #1
0044ce54: ldr          r3, [r6, #8]
0044ce56: movw         r4, #0x1c70
0044ce5a: ldr          r3, [r3, r4]
0044ce5c: cmp          r3, #0
0044ce5e: ble          #0x44cf0e
0044ce60: mul          r3, r3, r3
0044ce64: lsls         r7, r3, #3
0044ce66: adds.w       r8, r7, #0x10
0044ce6a: beq          #0x44cf32
0044ce6c: movw         r3, #0x2030
0044ce70: movt         r3, #0x5a
0044ce74: ldr          r2, [pc, #0xcc] ; literal 0x7370694e
0044ce76: mov          r1, r8
0044ce78: ldr          r3, [r3]
0044ce7a: mov.w        r0, #0x200
0044ce7e: blx          r3
0044ce80: mov          sb, r0
0044ce82: cmp          r0, #0
0044ce84: beq          #0x44cf32
0044ce86: ldr          r3, [r6, #8]
0044ce88: movs         r2, #4
0044ce8a: adds         r1, r3, r4
0044ce8c: bl           #0x4010e0
0044ce90: ldr          r1, [r6, #8]
0044ce92: adds         r3, r4, #4
0044ce94: movs         r2, #4
0044ce96: add          r1, r3
0044ce98: add.w        r0, sb, r2
0044ce9c: bl           #0x4010e0
0044cea0: ldr          r1, [r6, #8]
0044cea2: movw         r3, #0x1c78
0044cea6: movs         r2, #4
0044cea8: add          r1, r3
0044ceaa: add.w        r0, sb, #8
0044ceae: bl           #0x4010e0
0044ceb2: ldr          r4, [r6, #8]
0044ceb4: movw         r3, #0x1c7c
0044ceb8: movs         r2, #4
0044ceba: adds         r1, r4, r3
0044cebc: add.w        r0, sb, #0xc
0044cec0: bl           #0x4010e0
0044cec4: ldr          r3, [r6, #8]
0044cec6: add.w        r0, sb, #0x10
0044ceca: mov          r2, r7
0044cecc: add.w        r1, r3, #0x1ae0
0044ced0: bl           #0x4010e0
0044ced4: ldr          r4, [r6, #4]
0044ced6: movw         r3, #0x9dc0
0044ceda: movt         r3, #0x57
0044cede: uxth.w       r2, r8
0044cee2: mov          r0, r4
0044cee4: ldr          r4, [r4]
0044cee6: str          r3, [sp, #4]
0044cee8: movw         r3, #0x9dd0
0044ceec: movt         r3, #0x57
0044cef0: ldr          r4, [r4, #0x5c]
0044cef2: mov          r1, sb
0044cef4: str          r3, [sp]
0044cef6: movs         r3, #4
0044cef8: blx          r4
0044cefa: movw         r3, #0x2148
0044cefe: movt         r3, #0x5a
0044cf02: ldr          r1, [pc, #0x40] ; literal 0x7370694e
0044cf04: ands         r5, r0
0044cf06: ldr          r3, [r3]
0044cf08: mov          r0, sb
0044cf0a: blx          r3
0044cf0c: b            #0x44cf32
0044cf0e: ldr          r4, [r6, #4]
0044cf10: movw         r3, #0x9dc0
0044cf14: movt         r3, #0x57
0044cf18: movw         r2, #0x23c8
0044cf1c: movt         r2, #0x56
0044cf20: mov          r0, r4
0044cf22: ldr          r4, [r4]
0044cf24: movw         r1, #0x9dd8
0044cf28: movt         r1, #0x57
0044cf2c: ldr          r4, [r4, #0x54]
0044cf2e: blx          r4
0044cf30: ands         r5, r0
0044cf32: cbnz         r5, #0x44cf3c
0044cf34: mvn          r0, #0x104
0044cf38: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
0044cf3c: movs         r0, #0
0044cf3e: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
