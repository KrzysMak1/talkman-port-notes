101e1f14: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
101e1f18: add.w        fp, sp, #0x18
101e1f1c: sub          sp, #0x28
101e1f1e: ldr          r4, [r0, #0x34]
101e1f20: movs         r6, #0
101e1f22: mov          r7, r2
101e1f24: mov          sb, r1
101e1f26: mov          r8, r0
101e1f28: cbz          r4, #0x101e1f42
101e1f2a: movs         r1, #1
101e1f2c: mov          r0, r4
101e1f2e: bl           #0x100a7ef8
101e1f32: cbz          r0, #0x101e1f42
101e1f34: ldrb.w       r3, [r4, #0x28]
101e1f38: mov          r6, r4
101e1f3a: cbz          r3, #0x101e1f42
101e1f3c: ldr          r3, [r4, #0x10]
101e1f3e: adds         r3, r3, #1
101e1f40: str          r3, [r4, #0x10]
101e1f42: cmp.w        sb, #0
101e1f46: beq          #0x101e1fe4
101e1f48: cmp          r7, #0
101e1f4a: beq          #0x101e1fe4
101e1f4c: ldr.w        r3, [r8, #0x130]
101e1f50: cbz          r3, #0x101e1f56
101e1f52: ldr          r5, [pc, #0xd8] ; 0xfffffefe
101e1f54: b            #0x101e1fe6
101e1f56: cmp          r7, #0
101e1f58: beq          #0x101e1fde
101e1f5a: movw         r3, #0x60e0
101e1f5e: movt         r3, #0x1024
101e1f62: mov          r0, r7
101e1f64: ldr          r3, [r3]
101e1f66: blx          r3
101e1f68: mov          r4, r0
101e1f6a: cbz          r4, #0x101e1fde
101e1f6c: movw         r3, #0x60bc
101e1f70: movt         r3, #0x1024
101e1f74: mov          r2, r7
101e1f76: mov          r1, sb
101e1f78: ldr          r3, [r3]
101e1f7a: blx          r3
101e1f7c: str.w        r4, [r8, #0x130]
101e1f80: ldr.w        r3, [r8, #0x30]
101e1f84: movw         r1, #0x79e8
101e1f88: movt         r1, #0x102d
101e1f8c: add          r2, sp, #0x20
101e1f8e: ldr.w        r3, [r3, #0x348]
101e1f92: movs         r5, #0
101e1f94: mov          r0, r3
101e1f96: ldr          r3, [r3]
101e1f98: ldr          r3, [r3, #0x14]
101e1f9a: blx          r3
101e1f9c: cbnz         r0, #0x101e1fba
101e1f9e: ldr          r4, [sp, #0x20]
101e1fa0: movw         r1, #0x93e8
101e1fa4: movt         r1, #0x102d
101e1fa8: mov.w        r3, #0x20000
101e1fac: mov          r0, r4
101e1fae: ldr          r4, [r4]
101e1fb0: str          r3, [sp]
101e1fb2: mov          r3, r7
101e1fb4: ldr          r4, [r4, #0x74]
101e1fb6: mov          r2, sb
101e1fb8: blx          r4
101e1fba: ldr.w        r3, [r8, #0x30]
101e1fbe: ldr          r2, [r3, #8]
101e1fc0: ldr          r3, [r2, #0xc]
101e1fc2: cbz          r3, #0x101e1fc8
101e1fc4: cmp          r3, #1
101e1fc6: bne          #0x101e1fe6
101e1fc8: movw         r0, #0xab38
101e1fcc: movt         r0, #0x102e
101e1fd0: ldr          r3, [r2, #4]
101e1fd2: add.w        r1, r8, #0x12c
101e1fd6: bl           #0x1003fda0
101e1fda: str          r1, [r3, #0x7c]
101e1fdc: b            #0x101e1fe6
101e1fde: mvn          r5, #0x102
101e1fe2: b            #0x101e1fe6
101e1fe4: ldr          r5, [pc, #0x40] ; 0xfffffefa
101e1fe6: ldr.w        r0, [r8, #0x34]
101e1fea: cbz          r0, #0x101e2010
101e1fec: ldrb.w       r3, [r0, #0x28]
101e1ff0: cbz          r3, #0x101e2010
101e1ff2: movs         r2, #2
101e1ff4: movs         r3, #0xc
101e1ff6: str          r2, [sp, #0x14]
101e1ff8: str          r3, [sp, #8]
101e1ffa: str          r2, [sp]
101e1ffc: movs         r3, #3
101e1ffe: movs         r2, #6
101e2000: movs         r1, #1
101e2002: str          r5, [sp, #0x18]
101e2004: str.w        sb, [sp, #0x10]
101e2008: str          r7, [sp, #0xc]
101e200a: str          r7, [sp, #4]
101e200c: bl           #0x100a6ed8
101e2010: mov          r0, r5
101e2012: cbz          r6, #0x101e2020
101e2014: ldrb.w       r3, [r6, #0x28]
101e2018: cbz          r3, #0x101e2020
101e201a: ldr          r3, [r6, #0x10]
101e201c: subs         r3, r3, #1
101e201e: str          r3, [r6, #0x10]
101e2020: add          sp, #0x28
101e2022: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
