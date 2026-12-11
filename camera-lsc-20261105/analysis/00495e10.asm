00495e10: push.w       {r3, r4, fp, lr}
00495e14: add.w        fp, sp, #8
00495e18: movw         r3, #0x2030
00495e1c: movt         r3, #0x5a
00495e20: ldr          r2, [pc, #0x50] ; literal 0x7370694e
00495e22: mov          r4, r0
00495e24: ldr          r3, [r3]
00495e26: movs         r1, #0xb8
00495e28: mov.w        r0, #0x200
00495e2c: blx          r3
00495e2e: cbz          r0, #0x495e5e
00495e30: mov          r1, r4
00495e32: bl           #0x495e78
00495e36: mov          r4, r0
00495e38: cbz          r4, #0x495e60
00495e3a: bl           #0x496218
00495e3e: ldrb         r3, [r4, #0x16]
00495e40: cbz          r3, #0x495e60
00495e42: movs         r3, #1
00495e44: strb.w       r3, [r0, #0xaf]
00495e48: movw         r0, #0xf7f8
00495e4c: movt         r0, #0x57
00495e50: mov          r1, r4
00495e52: strb         r3, [r4, #0x13]
00495e54: bl           #0x442b80
00495e58: mov          r0, r4
00495e5a: pop.w        {r3, r4, fp, pc}
00495e5e: movs         r4, #0
00495e60: movw         r0, #0xf7f8
00495e64: movt         r0, #0x57
00495e68: mov          r1, r4
00495e6a: bl           #0x442b80
00495e6e: mov          r0, r4
00495e70: pop.w        {r3, r4, fp, pc}
