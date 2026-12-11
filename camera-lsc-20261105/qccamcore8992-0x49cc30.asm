0049cc30: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
0049cc34: add.w        fp, sp, #0x20
0049cc38: mov          r8, r3
0049cc3a: mov          r6, r0
0049cc3c: movw         r0, #0xffc8
0049cc40: movt         r0, #0x57
0049cc44: str          r3, [sp]
0049cc46: mov          r3, r2
0049cc48: mov          sb, r2
0049cc4a: mov          r2, r1
0049cc4c: mov          r7, r1
0049cc4e: mov          r1, r6
0049cc50: bl           #0x442b80
0049cc54: movw         r4, #0x2030
0049cc58: movt         r4, #0x5a
0049cc5c: ldr          r2, [pc, #0xd0]
0049cc5e: movs         r1, #0x74
0049cc60: ldr          r4, [r4]
0049cc62: mov.w        r0, #0x200
0049cc66: blx          r4
0049cc68: mov          r5, r0
0049cc6a: cmp          r5, #0
0049cc6c: beq          #0x49cd18
0049cc6e: movw         r4, #0xa264
0049cc72: movt         r4, #0x5e
0049cc76: movs         r3, #0
0049cc78: movs         r2, #0x70
0049cc7a: strd         r4, r3, [r5]
0049cc7e: strd         r3, r3, [r5, #8]
0049cc82: strd         r3, r3, [r5, #0x10]
0049cc86: strd         r3, r3, [r5, #0x18]
0049cc8a: strd         r3, r3, [r5, #0x20]
0049cc8e: strd         r3, r3, [r5, #0x28]
0049cc92: strd         r3, r3, [r5, #0x30]
0049cc96: strd         r3, r3, [r5, #0x38]
0049cc9a: strd         r3, r3, [r5, #0x40]
0049cc9e: strd         r3, r3, [r5, #0x48]
0049cca2: strd         r3, r3, [r5, #0x50]
0049cca6: strd         r3, r3, [r5, #0x58]
0049ccaa: strd         r3, r3, [r5, #0x60]
0049ccae: strd         r3, r3, [r5, #0x68]
0049ccb2: movs         r1, #0
0049ccb4: adds         r0, r5, #4
0049ccb6: str          r3, [r5, #0x70]
0049ccb8: bl           #0x401040
0049ccbc: movw         r0, #0x58
0049ccc0: movt         r0, #0x58
0049ccc4: mov          r3, sb
0049ccc6: mov          r2, r7
0049ccc8: mov          r1, r6
0049ccca: str.w        r8, [sp]
0049ccce: bl           #0x442b80
0049ccd2: cbz          r6, #0x49cce4
0049ccd4: adds         r0, r5, #4
0049ccd6: bl           #0x49cd90
0049ccda: mvn          r3, #0x102
0049ccde: cmp          r0, r3
0049cce0: beq          #0x49ccfe
0049cce2: cbz          r0, #0x49cd1a
0049cce4: adds         r0, r5, #4
0049cce6: bl           #0x4d37a0
0049ccea: movw         r0, #0x1c
0049ccee: movt         r0, #0x58
0049ccf2: mov          r1, r5
0049ccf4: bl           #0x442b80
0049ccf8: mov          r0, r5
0049ccfa: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
0049ccfe: ldr          r3, [r5]
0049cd00: movs         r1, #0
0049cd02: mov          r0, r5
0049cd04: ldr          r3, [r3]
0049cd06: blx          r3
0049cd08: movw         r3, #0x2148
0049cd0c: movt         r3, #0x5a
0049cd10: ldr          r1, [pc, #0x1c]
0049cd12: mov          r0, r5
0049cd14: ldr          r3, [r3]
0049cd16: blx          r3
0049cd18: movs         r5, #0
0049cd1a: movw         r0, #0x1c
0049cd1e: movt         r0, #0x58
0049cd22: mov          r1, r5
0049cd24: bl           #0x442b80
0049cd28: mov          r0, r5
0049cd2a: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
