101e2ca4: push.w       {r4, r5, fp, lr}
101e2ca8: add.w        fp, sp, #8
101e2cac: mov          r5, r0
101e2cae: cbz          r1, #0x101e2d02
101e2cb0: cbz          r2, #0x101e2d02
101e2cb2: ldr.w        r3, [r0, #0xe8]
101e2cb6: cbz          r3, #0x101e2cbe
101e2cb8: ldr          r0, [pc, #0x50] ; 0xfffffefe
101e2cba: pop.w        {r4, r5, fp, pc}
101e2cbe: movw         r0, #0x8198
101e2cc2: movt         r0, #0x102d
101e2cc6: ldr.w        r4, [r5, #0xdc]
101e2cca: movs         r3, #0
101e2ccc: bl           #0x1003fda0
101e2cd0: ldr          r0, [r4, #4]
101e2cd2: bl           #0x100ca9a4
101e2cd6: mov          r2, r0
101e2cd8: cbnz         r2, #0x101e2cfc
101e2cda: ldr.w        r3, [r5, #0xdc]
101e2cde: movw         r0, #0x8eb4
101e2ce2: movt         r0, #0x102d
101e2ce6: ldr          r3, [r3, #4]
101e2ce8: add.w        r1, r3, #0x18
101e2cec: bl           #0x1003fda0
101e2cf0: cmn.w        r3, #0x18
101e2cf4: beq          #0x101e2cfc
101e2cf6: ldr          r3, [r3, #0x1c]
101e2cf8: str.w        r3, [r5, #0xe8]
101e2cfc: mov          r0, r2
101e2cfe: pop.w        {r4, r5, fp, pc}
101e2d02: ldr          r0, [pc, #4] ; 0xfffffefa
101e2d04: pop.w        {r4, r5, fp, pc}
