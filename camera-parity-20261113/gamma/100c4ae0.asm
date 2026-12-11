100c4ae0: push.w       {r3, r4, r5, r6, fp, lr}
100c4ae4: add.w        fp, sp, #0x10
100c4ae8: movw         r3, #0x60e0
100c4aec: movt         r3, #0x1024
100c4af0: mov          r5, r0
100c4af2: movs         r0, #0x1c
100c4af4: ldr          r3, [r3]
100c4af6: blx          r3
100c4af8: mov          r4, r0
100c4afa: cbz          r4, #0x100c4b42
100c4afc: movw         r3, #0x89ac
100c4b00: movt         r3, #0x102d
100c4b04: str          r3, [r4]
100c4b06: movs         r3, #0
100c4b08: strd         r3, r3, [r4, #4]
100c4b0c: strd         r3, r3, [r4, #0xc]
100c4b10: strd         r3, r3, [r4, #0x14]
100c4b14: bl           #0x100c4b74
100c4b18: mov          r6, r0
100c4b1a: cbz          r6, #0x100c4b3a
100c4b1c: ldr          r3, [r4]
100c4b1e: movs         r1, #0
100c4b20: mov          r0, r4
100c4b22: ldr          r3, [r3]
100c4b24: blx          r3
100c4b26: movw         r3, #0x6010
100c4b2a: movt         r3, #0x1024
100c4b2e: mov          r0, r4
100c4b30: ldr          r3, [r3]
100c4b32: blx          r3
100c4b34: mov          r0, r6
100c4b36: pop.w        {r3, r4, r5, r6, fp, pc}
100c4b3a: str          r4, [r5]
100c4b3c: movs         r0, #0
100c4b3e: pop.w        {r3, r4, r5, r6, fp, pc}
100c4b42: mvn          r0, #0x102
100c4b46: pop.w        {r3, r4, r5, r6, fp, pc}
