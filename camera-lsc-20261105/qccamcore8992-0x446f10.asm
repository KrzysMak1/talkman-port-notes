00446f10: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
00446f14: add.w        fp, sp, #0x18
00446f18: ldr          r5, [sp, #0x24]
00446f1a: mov          r6, r3
00446f1c: movs         r3, #0
00446f1e: mov          r7, r2
00446f20: mov          r4, r0
00446f22: strb.w       r3, [r0, #0x344]
00446f26: cbz          r5, #0x446f66
00446f28: adds         r0, #0x20
00446f2a: mov.w        r2, #0x308
00446f2e: bl           #0x4010e0
00446f32: ldr          r3, [sp, #0x20]
00446f34: strd         r6, r3, [r4, #0x330]
00446f38: ldrb.w       r3, [sp, #0x28]
00446f3c: str.w        r7, [r4, #0x338]
00446f40: str.w        r5, [r4, #0x340]
00446f44: strb.w       r3, [r4, #0x33c]
00446f48: ldr.w        r3, [r4, #0x32c]
00446f4c: ldr          r0, [r3, #0x10]
00446f4e: cbz          r0, #0x446f60
00446f50: movw         r3, #0x2054
00446f54: movt         r3, #0x5a
00446f58: movs         r2, #0
00446f5a: movs         r1, #0
00446f5c: ldr          r3, [r3]
00446f5e: blx          r3
00446f60: movs         r0, #0
00446f62: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
00446f66: ldrb.w       r3, [sp, #0x28]
00446f6a: mov          r2, r7
00446f6c: mov          r0, r4
00446f6e: str          r3, [sp, #4]
00446f70: ldr          r3, [sp, #0x20]
00446f72: str          r3, [sp]
00446f74: mov          r3, r6
00446f76: bl           #0x447018
00446f7a: cmp          r0, #0
00446f7c: beq          #0x446f60
00446f7e: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
