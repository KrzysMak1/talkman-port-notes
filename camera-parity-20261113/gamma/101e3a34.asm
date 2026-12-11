101e3a34: push.w       {r3, r4, fp, lr}
101e3a38: add.w        fp, sp, #8
101e3a3c: mov          r4, r0
101e3a3e: bl           #0x100bb824
101e3a42: mov          r1, r0
101e3a44: str.w        r0, [r4, #0x348]
101e3a48: cbnz         r1, #0x101e3a52
101e3a4a: mvn          r0, #0x102
101e3a4e: pop.w        {r3, r4, fp, pc}
101e3a52: ldr          r0, [r4, #0xc]
101e3a54: bl           #0x101ec028
101e3a58: str          r0, [r4, #8]
101e3a5a: cmp          r0, #0
101e3a5c: beq          #0x101e3a4a
101e3a5e: movw         r3, #0x60e0
101e3a62: movt         r3, #0x1024
101e3a66: movs         r0, #0x24
101e3a68: ldr          r3, [r3]
101e3a6a: blx          r3
101e3a6c: cbz          r0, #0x101e3a92
101e3a6e: movw         r3, #0xc57c
101e3a72: movt         r3, #0x102e
101e3a76: adds         r2, r4, #4
101e3a78: strd         r3, r2, [r0]
101e3a7c: movs         r2, #0
101e3a7e: mvns         r3, r2
101e3a80: str          r2, [r0, #8]
101e3a82: strd         r2, r3, [r0, #0x1c]
101e3a86: str          r2, [r0, #0x14]
101e3a88: strb         r2, [r0, #0x18]
101e3a8a: strb         r2, [r0, #0x19]
101e3a8c: strd         r2, r2, [r0, #0xc]
101e3a90: b            #0x101e3a94
101e3a92: movs         r0, #0
101e3a94: str.w        r0, [r4, #0x32c]
101e3a98: cmp          r0, #0
101e3a9a: beq          #0x101e3a4a
101e3a9c: bl           #0x101ec374
101e3aa0: pop.w        {r3, r4, fp, pc}
