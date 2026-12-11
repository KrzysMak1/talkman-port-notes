0049c9a0: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0049c9a4: add.w        fp, sp, #0x18
0049c9a8: sub          sp, #0x30
0049c9aa: mov          r5, r0
0049c9ac: ldr          r4, [r5, #0x10]
0049c9ae: mov          sb, r3
0049c9b0: mov          r6, r2
0049c9b2: mov          r7, r1
0049c9b4: cbnz         r4, #0x49c9be
0049c9b6: ldr          r0, [pc, #0x1fc] ; literal 0xfffffefe
0049c9b8: add          sp, #0x30
0049c9ba: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0049c9be: ldr          r3, [r5, #4]
0049c9c0: mov          r0, r3
0049c9c2: ldr          r3, [r3]
0049c9c4: ldr          r3, [r3, #8]
0049c9c6: blx          r3
0049c9c8: mov          r4, r0
0049c9ca: ldr          r4, [r4]
0049c9cc: movs         r3, #0
0049c9ce: movs         r2, #0
0049c9d0: ldr          r4, [r4, #0x2c]
0049c9d2: movs         r1, #0
0049c9d4: str          r3, [sp, #4]
0049c9d6: str          r3, [sp]
0049c9d8: blx          r4
0049c9da: ldrd         r0, r3, [r5, #0x14]
0049c9de: movs         r2, #0
0049c9e0: mov          r1, r5
0049c9e2: strd         r6, r3, [sp, #0x1c]
0049c9e6: ldr          r3, [r5, #0x20]
0049c9e8: mov.w        r8, #0
0049c9ec: str          r7, [sp, #0x18]
0049c9ee: str          r3, [sp, #0x24]
0049c9f0: ldr          r3, [r5, #0x1c]
0049c9f2: str          r3, [sp, #0x28]
0049c9f4: add          r3, sp, #0x18
0049c9f6: bl           #0x4d2ce0
0049c9fa: mov          r6, r0
0049c9fc: cbnz         r6, #0x49ca60
0049c9fe: ldr          r3, [r5, #0x10]
0049ca00: mov          r0, r3
0049ca02: ldr          r3, [r3]
0049ca04: ldr          r3, [r3, #0x1c]
0049ca06: blx          r3
0049ca08: cbz          r0, #0x49ca60
0049ca0a: movs         r3, #0
0049ca0c: str          r3, [sp, #8]
0049ca0e: ldr          r3, [r5, #4]
0049ca10: mov.w        r8, #1
0049ca14: mov          r0, r3
0049ca16: ldr          r3, [r3]
0049ca18: ldr          r3, [r3, #8]
0049ca1a: blx          r3
0049ca1c: mov          r3, r0
0049ca1e: ldr          r3, [r3]
0049ca20: add          r1, sp, #8
0049ca22: ldr          r3, [r3, #0x48]
0049ca24: blx          r3
0049ca26: mov          r6, r0
0049ca28: cbz          r6, #0x49ca54
0049ca2a: movw         r3, #0xfe90
0049ca2e: movt         r3, #0x57
0049ca32: movw         r2, #0xfdac
0049ca36: movt         r2, #0x57
0049ca3a: mvn          r1, #0
0049ca3e: str          r3, [sp]
0049ca40: mov.w        r3, #0x1da
0049ca44: movs         r0, #0
0049ca46: str          r6, [sp, #4]
0049ca48: bl           #0x456f28
0049ca4c: mov          r0, r6
0049ca4e: add          sp, #0x30
0049ca50: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0049ca54: ldr          r1, [sp, #8]
0049ca56: add.w        r0, r5, #0x24
0049ca5a: movs         r2, #0xec
0049ca5c: bl           #0x4010e0
0049ca60: ldr          r3, [r5, #4]
0049ca62: mov          r0, r3
0049ca64: ldr          r3, [r3]
0049ca66: ldr          r3, [r3, #8]
0049ca68: blx          r3
0049ca6a: mov          r3, r0
0049ca6c: ldr          r3, [r3]
0049ca6e: ldr          r3, [r3, #8]
0049ca70: blx          r3
0049ca72: cmp          r0, #0
0049ca74: beq          #0x49cb42
0049ca76: cmp.w        r8, #0
0049ca7a: bne          #0x49cb48
0049ca7c: movs         r3, #0
0049ca7e: str          r3, [sp, #8]
0049ca80: ldr          r3, [r5, #4]
0049ca82: mov          r0, r3
0049ca84: ldr          r3, [r3]
0049ca86: ldr          r3, [r3, #8]
0049ca88: blx          r3
0049ca8a: mov          r3, r0
0049ca8c: ldr          r3, [r3]
0049ca8e: add          r1, sp, #8
0049ca90: ldr          r3, [r3, #0x48]
0049ca92: blx          r3
0049ca94: mov          r4, r0
0049ca96: cbnz         r4, #0x49cb18
0049ca98: ldr          r1, [sp, #8]
0049ca9a: add.w        r0, r5, #0x24
0049ca9e: movs         r2, #0xec
0049caa0: bl           #0x4010e0
0049caa4: ldrd         r3, r2, [r5, #0x24]
0049caa8: cmp          r2, r3
0049caaa: bne          #0x49caea
0049caac: ldr          r3, [r5, #0x10]
0049caae: add.w        r1, r5, #0x24
0049cab2: mov          r0, r3
0049cab4: ldr          r3, [r3]
0049cab6: ldr          r3, [r3, #0xc]
0049cab8: blx          r3
0049caba: mov          r6, r0
0049cabc: cmp          r6, #0
0049cabe: beq          #0x49cb48
0049cac0: movw         r3, #0xff00
0049cac4: movt         r3, #0x57
0049cac8: movw         r2, #0xfdac
0049cacc: movt         r2, #0x57
0049cad0: mvn          r1, #0
0049cad4: str          r3, [sp]
0049cad6: movw         r3, #0x1f5
0049cada: movs         r0, #0
0049cadc: str          r6, [sp, #4]
0049cade: bl           #0x456f28
0049cae2: mov          r0, r6
0049cae4: add          sp, #0x30
0049cae6: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0049caea: movw         r3, #0xff58
0049caee: movt         r3, #0x57
0049caf2: movw         r2, #0xfdac
0049caf6: movt         r2, #0x57
0049cafa: mvn          r4, #0x104
0049cafe: str          r3, [sp]
0049cb00: movw         r3, #0x1fd
0049cb04: mvn          r1, #0
0049cb08: movs         r0, #0
0049cb0a: str          r4, [sp, #4]
0049cb0c: bl           #0x456f28
0049cb10: mov          r0, r4
0049cb12: add          sp, #0x30
0049cb14: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0049cb18: movw         r3, #0xfe90
0049cb1c: movt         r3, #0x57
0049cb20: movw         r2, #0xfdac
0049cb24: movt         r2, #0x57
0049cb28: mvn          r1, #0
0049cb2c: str          r3, [sp]
0049cb2e: mov.w        r3, #0x204
0049cb32: movs         r0, #0
0049cb34: str          r4, [sp, #4]
0049cb36: bl           #0x456f28
0049cb3a: mov          r0, r4
0049cb3c: add          sp, #0x30
0049cb3e: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
0049cb42: cmp.w        r8, #0
0049cb46: beq          #0x49cb9e
0049cb48: ldr          r4, [r5, #0x10]
0049cb4a: movs         r3, #0
0049cb4c: strd         r3, r3, [sp, #0xc]
0049cb50: mov          r0, r4
0049cb52: str          r3, [sp, #8]
0049cb54: ldr          r4, [r4]
0049cb56: add          r3, sp, #8
0049cb58: add          r2, sp, #0xc
0049cb5a: ldr          r4, [r4, #0x20]
0049cb5c: add          r1, sp, #0x10
0049cb5e: blx          r4
0049cb60: cbnz         r0, #0x49cb9e
0049cb62: ldr          r3, [r5, #0x30]
0049cb64: cmp          r3, #1
0049cb66: beq          #0x49cb74
0049cb68: cmp          r3, #2
0049cb6a: beq          #0x49cb70
0049cb6c: movs         r7, #2
0049cb6e: b            #0x49cb76
0049cb70: movs         r7, #4
0049cb72: b            #0x49cb76
0049cb74: movs         r7, #3
0049cb76: cmp.w        r8, #0
0049cb7a: beq          #0x49cb7e
0049cb7c: movs         r7, #1
0049cb7e: ldr          r3, [r5, #4]
0049cb80: mov          r0, r3
0049cb82: ldr          r3, [r3]
0049cb84: ldr          r3, [r3, #8]
0049cb86: blx          r3
0049cb88: ldr.w        r3, [r5, #0xfc]
0049cb8c: mov          r4, r0
0049cb8e: ldr          r4, [r4]
0049cb90: ldrd         r2, r1, [sp, #0xc]
0049cb94: str          r3, [sp]
0049cb96: ldr          r4, [r4, #0x2c]
0049cb98: ldr          r3, [sp, #8]
0049cb9a: str          r7, [sp, #4]
0049cb9c: blx          r4
0049cb9e: ldr          r3, [r5, #0x10]
0049cba0: mov          r1, sb
0049cba2: mov          r0, r3
0049cba4: ldr          r3, [r3]
0049cba6: ldr          r3, [r3, #0x24]
0049cba8: blx          r3
0049cbaa: mov          r0, r6
0049cbac: add          sp, #0x30
0049cbae: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
