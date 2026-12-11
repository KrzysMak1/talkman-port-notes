101e3e2c: push.w       {r3, r4, fp, lr}
101e3e30: add.w        fp, sp, #8
101e3e34: ldrb.w       r3, [r0, #0x344]
101e3e38: mov          r4, r2
101e3e3a: cbnz         r3, #0x101e3e42
101e3e3c: ldr          r0, [pc, #0x40] ; 0xfffffefe
101e3e3e: pop.w        {r3, r4, fp, pc}
101e3e42: ldr          r2, [r0, #8]
101e3e44: ldr          r3, [r2, #0xc]
101e3e46: cmp          r3, #0
101e3e48: beq          #0x101e3e3c
101e3e4a: cmp          r3, #1
101e3e4c: bne          #0x101e3e58
101e3e4e: ldr          r0, [r2, #4]
101e3e50: mov          r2, r4
101e3e52: bl           #0x101ac054
101e3e56: b            #0x101e3e76
101e3e58: ldr          r2, [r2, #8]
101e3e5a: ldr          r3, [r2, #0x2c]
101e3e5c: cmp          r3, #2
101e3e5e: beq          #0x101e3e68
101e3e60: cmp          r3, #3
101e3e62: beq          #0x101e3e68
101e3e64: ldr          r0, [pc, #0x18] ; 0xfffffefe
101e3e66: b            #0x101e3e76
101e3e68: ldr          r3, [r2, #8]
101e3e6a: str          r3, [r1]
101e3e6c: ldr          r3, [r2, #0xc]
101e3e6e: str          r3, [r4]
101e3e70: movs         r3, #3
101e3e72: str          r3, [r2, #0x2c]
101e3e74: movs         r0, #0
101e3e76: cmp          r0, #0
101e3e78: bne          #0x101e3e3e
101e3e7a: movs         r0, #0
101e3e7c: pop.w        {r3, r4, fp, pc}
