00452de4: mov          r1, sb
00452de6: bl           #0x495f8c
00452dea: cmp.w        sb, #2
00452dee: bne          #0x452dfe
00452df0: ldr.w        r3, [r8, #0x44]
00452df4: strb         r4, [r3, #0x12]
00452df6: ldr.w        r3, [r8, #0x10]
00452dfa: strb.w       sl, [r3, #0x9c9]
00452dfe: ldr.w        r3, [r8, #0x14]
00452e02: ldr.w        r3, [r3, #0xbe8]
00452e06: cmp          r3, #6
00452e08: bne          #0x452ece
00452e0a: cmp.w        sb, #0
00452e0e: bne          #0x452ec6
00452e10: ldr.w        r0, [r8, #0x18]
00452e14: movs         r1, #0
00452e16: bl           #0x48cc5c
00452e1a: ldr.w        r3, [r8, #0x18]
00452e1e: movw         r0, #0xe670
00452e22: movt         r0, #0x57
00452e26: adds         r1, r3, #4
00452e28: bl           #0x442b80
00452e2c: ldr.w        r2, [r8, #0x18]
00452e30: movw         r0, #0xe670
