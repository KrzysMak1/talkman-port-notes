00493e64: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00493e68: add.w        fp, sp, #0x18
00493e6c: movw         r0, #0xf550
00493e70: movt         r0, #0x57
00493e74: mov          r7, r2
00493e76: mov          r5, r1
00493e78: bl           #0x442b80
00493e7c: mvn          r2, #0xff000000
00493e80: movs         r4, #0
00493e82: cmp          r7, r2
00493e84: mov.w        r8, #0
00493e88: mov          sb, r1
00493e8a: bls          #0x493e96
00493e8c: adds         r4, r4, #1
00493e8e: lsr.w        r3, r7, r4
00493e92: cmp          r3, r2
00493e94: bhi          #0x493e8c
00493e96: ldr          r1, [pc, #0x6c] ; literal 0x3ffff00
00493e98: lsr.w        r0, r7, r4
00493e9c: cbnz         r0, #0x493ea0
00493e9e: .byte        0xf9, 0xde
00493ea0: bl           #0x401484
00493ea4: cbnz         r0, #0x493eba
00493ea6: ldr          r1, [pc, #0x5c] ; literal 0x3ffff00
00493ea8: adds         r4, r4, #1
00493eaa: lsr.w        r0, r7, r4
00493eae: cbnz         r0, #0x493eb2
00493eb0: .byte        0xf9, 0xde
00493eb2: bl           #0x401484
00493eb6: cmp          r0, #0
00493eb8: beq          #0x493ea6
00493eba: mov.w        r6, #0x100
00493ebe: cbz          r4, #0x493ed4
00493ec0: mov          r2, r6
00493ec2: ldr          r3, [sb], #4
00493ec6: lsrs         r3, r4
00493ec8: str          r3, [sb, #-0x4]
00493ecc: add          r8, r3
00493ece: subs         r2, r2, #1
00493ed0: bne          #0x493ec2
00493ed2: b            #0x493ed6
00493ed4: mov          r8, r7
00493ed6: mov.w        r3, #0x40000
00493eda: subs         r3, r3, #1
00493edc: cmp          r8, r3
00493ede: bls          #0x493f00
00493ee0: ldr          r1, [pc, #0x20] ; literal 0x3ffff00
00493ee2: mov          r0, r8
00493ee4: cbnz         r0, #0x493ee8
00493ee6: .byte        0xf9, 0xde
00493ee8: bl           #0x401484
00493eec: ldr          r3, [r5], #4
00493ef0: mul          r3, r3, r0
00493ef4: adds         r3, #0x80
00493ef6: lsrs         r3, r3, #8
00493ef8: str          r3, [r5, #-0x4]
00493efc: subs         r6, r6, #1
00493efe: bne          #0x493eec
00493f00: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
