101e3c3c: push.w       {r2, r3, r4, r5, r6, r7, fp, lr}
101e3c40: add.w        fp, sp, #0x18
101e3c44: ldr          r5, [sp, #0x24]
101e3c46: mov          r6, r3
101e3c48: movs         r3, #0
101e3c4a: mov          r7, r2
101e3c4c: mov          r4, r0
101e3c4e: strb.w       r3, [r0, #0x344]
101e3c52: cbz          r5, #0x101e3c90
101e3c54: adds         r0, #0x20
101e3c56: mov.w        r2, #0x308
101e3c5a: bl           #0x102453ec
101e3c5e: ldr          r3, [sp, #0x20]
101e3c60: strd         r6, r3, [r4, #0x330]
101e3c64: ldrb.w       r3, [sp, #0x28]
101e3c68: str.w        r7, [r4, #0x338]
101e3c6c: str.w        r5, [r4, #0x340]
101e3c70: strb.w       r3, [r4, #0x33c]
101e3c74: ldr.w        r3, [r4, #0x32c]
101e3c78: ldr          r3, [r3, #0x10]
101e3c7a: cbz          r3, #0x101e3c8a
101e3c7c: ldr          r0, [r3]
101e3c7e: movw         r3, #0x6178
101e3c82: movt         r3, #0x1024
101e3c86: ldr          r3, [r3]
101e3c88: blx          r3
101e3c8a: movs         r0, #0
101e3c8c: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
101e3c90: ldrb.w       r3, [sp, #0x28]
101e3c94: mov          r2, r7
101e3c96: mov          r0, r4
101e3c98: str          r3, [sp, #4]
101e3c9a: ldr          r3, [sp, #0x20]
101e3c9c: str          r3, [sp]
101e3c9e: mov          r3, r6
101e3ca0: bl           #0x101e3d50
101e3ca4: cmp          r0, #0
101e3ca6: beq          #0x101e3c8a
101e3ca8: pop.w        {r2, r3, r4, r5, r6, r7, fp, pc}
