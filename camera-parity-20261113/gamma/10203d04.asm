10203d04: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, fp, lr}
10203d08: add.w        fp, sp, #0x20
10203d0c: mov          r7, r2
10203d0e: cmp          r7, #0
10203d10: mov          r6, r3
10203d12: mov          r8, r1
10203d14: mov          r5, r0
10203d16: beq          #0x10203dba
10203d18: cmp          r6, #0
10203d1a: beq          #0x10203dba
10203d1c: ldr          r4, [r5, #0x2c]
10203d1e: cbnz         r4, #0x10203d26
10203d20: ldr          r0, [pc, #0xa0] ; 0xfffffefe
10203d22: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
10203d26: ldr          r3, [r5, #0x30]
10203d28: ldr          r0, [r3]
10203d2a: movw         r3, #0x6168
10203d2e: movt         r3, #0x1024
10203d32: ldr          r3, [r3]
10203d34: blx          r3
10203d36: ldrb.w       r3, [sp, #0x28]
10203d3a: cbz          r3, #0x10203d7c
10203d3c: mov          r0, r5
10203d3e: bl           #0x10203e8c
10203d42: mov          r4, r0
10203d44: cbz          r4, #0x10203d5c
10203d46: ldr          r3, [r5, #0x30]
10203d48: ldr          r0, [r3]
10203d4a: movw         r3, #0x616c
10203d4e: movt         r3, #0x1024
10203d52: ldr          r3, [r3]
10203d54: blx          r3
10203d56: mov          r0, r4
10203d58: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
10203d5c: ldr          r3, [r5, #0xc]
10203d5e: mov          r2, r7
10203d60: mov          r1, r8
10203d62: str          r3, [sp, #4]
10203d64: ldr          r3, [r5, #8]
10203d66: mov          r0, r5
10203d68: str          r3, [sp]
10203d6a: mov          r3, r6
10203d6c: bl           #0x10203ef4
10203d70: mov          r4, r0
10203d72: cmp          r4, #0
10203d74: bne          #0x10203d46
10203d76: movs         r3, #1
10203d78: strb         r3, [r5, #0x18]
10203d7a: b            #0x10203d9c
10203d7c: ldrb         r3, [r5, #0x10]
10203d7e: movs         r4, #0
10203d80: cbz          r3, #0x10203d96
10203d82: ldr          r0, [r5, #8]
10203d84: cbz          r0, #0x10203d92
10203d86: movw         r3, #0x6010
10203d8a: movt         r3, #0x1024
10203d8e: ldr          r3, [r3]
10203d90: blx          r3
10203d92: str          r4, [r5, #8]
10203d94: strb         r4, [r5, #0x10]
10203d96: strd         r7, r6, [r5, #8]
10203d9a: strb         r4, [r5, #0x18]
10203d9c: movs         r3, #2
10203d9e: str          r3, [r5, #0x2c]
10203da0: ldr          r3, [r5, #0x30]
10203da2: str.w        r8, [r5, #0x14]
10203da6: ldr          r0, [r3]
10203da8: movw         r3, #0x616c
10203dac: movt         r3, #0x1024
10203db0: ldr          r3, [r3]
10203db2: blx          r3
10203db4: movs         r0, #0
10203db6: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
10203dba: ldr          r0, [pc, #4] ; 0xfffffefa
10203dbc: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
