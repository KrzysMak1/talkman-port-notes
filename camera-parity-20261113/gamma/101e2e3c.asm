101e2e3c: push.w       {r4, r5, fp, lr}
101e2e40: add.w        fp, sp, #8
101e2e44: movw         r3, #0x60e0
101e2e48: movt         r3, #0x1024
101e2e4c: mov          r5, r0
101e2e4e: movs         r0, #0x70
101e2e50: ldr          r3, [r3]
101e2e52: blx          r3
101e2e54: mov          r4, r0
101e2e56: cbz          r4, #0x101e2eb0
101e2e58: movw         r3, #0xc548
101e2e5c: movt         r3, #0x102e
101e2e60: ldr          r2, [r5, #0x1c]
101e2e62: ldr          r1, [r5, #0x34]
101e2e64: str          r3, [r4]
101e2e66: movs         r0, #0
101e2e68: movs         r3, #1
101e2e6a: strd         r2, r0, [r4, #0xc]
101e2e6e: str          r0, [r4, #0x14]
101e2e70: strh         r3, [r4, #0x30]
101e2e72: mvns         r3, r0
101e2e74: strd         r3, r3, [r4, #0x40]
101e2e78: strb.w       r0, [r4, #0x38]
101e2e7c: str          r0, [r4, #0x3c]
101e2e7e: str          r1, [r4, #0x48]
101e2e80: strb.w       r0, [r4, #0x4c]
101e2e84: strd         r0, r0, [r4, #0x50]
101e2e88: strd         r0, r0, [r4, #0x58]
101e2e8c: strb.w       r0, [r4, #0x60]
101e2e90: strb.w       r0, [r4, #0x64]
101e2e94: strd         r0, r0, [r4, #0x68]
101e2e98: movs         r2, #0
101e2e9a: adds         r3, r4, r2
101e2e9c: adds         r2, r2, #1
101e2e9e: cmp          r2, #5
101e2ea0: strb         r0, [r3, #4]
101e2ea2: blt          #0x101e2e9a
101e2ea4: strd         r0, r0, [r4, #0x18]
101e2ea8: strd         r0, r0, [r4, #0x20]
101e2eac: str          r0, [r4, #0x28]
101e2eae: b            #0x101e2eb2
101e2eb0: movs         r4, #0
101e2eb2: str          r4, [r5, #0x28]
101e2eb4: cbnz         r4, #0x101e2ebe
101e2eb6: mvn          r0, #0x102
101e2eba: pop.w        {r4, r5, fp, pc}
101e2ebe: ldr          r3, [r4]
101e2ec0: mov          r0, r4
101e2ec2: ldr          r3, [r3, #4]
101e2ec4: blx          r3
101e2ec6: pop.w        {r4, r5, fp, pc}
