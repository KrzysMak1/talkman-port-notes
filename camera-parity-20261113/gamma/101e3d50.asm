101e3d50: push.w       {r2, r3, r4, r5, r6, r7, r8, sb, fp, lr}
101e3d54: add.w        fp, sp, #0x20
101e3d58: mov          r8, r2
101e3d5a: mov          sb, r0
101e3d5c: adds         r0, #0x20
101e3d5e: mov.w        r2, #0x308
101e3d62: mov          r7, r3
101e3d64: mov          r6, r1
101e3d66: bl           #0x102453ec
101e3d6a: ldr.w        r1, [sb, #8]
101e3d6e: movs         r0, #1
101e3d70: strb.w       r0, [sb, #0x328]
101e3d74: ldr          r5, [r1, #0x18]
101e3d76: ldr          r4, [r6, #0x10]
101e3d78: str.w        r4, [r5, #0x80]
101e3d7c: ldr          r3, [r1, #0xc]
101e3d7e: cbnz         r3, #0x101e3d86
101e3d80: ldr          r0, [pc, #0x60] ; 0xfffffefe
101e3d82: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
101e3d86: cmp          r3, #1
101e3d88: bne          #0x101e3d98
101e3d8a: ldr          r0, [r1, #4]
101e3d8c: mov          r1, r6
101e3d8e: bl           #0x101abf24
101e3d92: cbz          r0, #0x101e3dae
101e3d94: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
101e3d98: ldr          r2, [r1, #8]
101e3d9a: ldrb         r3, [r6, #0x14]
101e3d9c: strb.w       r3, [r2, #0x28]
101e3da0: ldr          r3, [r6]
101e3da2: str          r3, [r2, #0x1c]
101e3da4: ldr          r3, [r6, #4]
101e3da6: str          r3, [r2, #0x20]
101e3da8: ldr          r3, [r6, #8]
101e3daa: str          r0, [r2, #0x2c]
101e3dac: str          r3, [r2, #0x24]
101e3dae: ldr.w        r2, [sb, #8]
101e3db2: ldr          r3, [r2, #0xc]
101e3db4: cmp          r3, #0
101e3db6: beq          #0x101e3d80
101e3db8: cmp          r3, #1
101e3dba: mov          r1, r8
101e3dbc: bne          #0x101e3dca
101e3dbe: ldr          r0, [r2, #4]
101e3dc0: ldr          r3, [sp, #0x28]
101e3dc2: mov          r2, r7
101e3dc4: bl           #0x101ac0e4
101e3dc8: b            #0x101e3dda
101e3dca: ldrb.w       r3, [sp, #0x2c]
101e3dce: ldr          r0, [r2, #8]
101e3dd0: mov          r2, r7
101e3dd2: str          r3, [sp]
101e3dd4: ldr          r3, [sp, #0x28]
101e3dd6: bl           #0x10203d04
101e3dda: cmp          r0, #0
101e3ddc: bne          #0x101e3d94
101e3dde: movs         r0, #0
101e3de0: pop.w        {r2, r3, r4, r5, r6, r7, r8, sb, fp, pc}
