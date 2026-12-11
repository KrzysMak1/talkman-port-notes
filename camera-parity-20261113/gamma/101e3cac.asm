101e3cac: push.w       {r0, r1, r2, r3, r4, r5, fp, lr}
101e3cb0: add.w        fp, sp, #0x18
101e3cb4: ldrb.w       r3, [r0, #0x344]
101e3cb8: mov          r5, r0
101e3cba: cbz          r3, #0x101e3cc4
101e3cbc: movs         r0, #0
101e3cbe: add          sp, #0x10
101e3cc0: pop.w        {r4, r5, fp, pc}
101e3cc4: ldr          r3, [r5, #0x10]
101e3cc6: cbnz         r3, #0x101e3cd0
101e3cc8: ldr          r0, [pc, #0x80] ; 0xfffffefe
101e3cca: add          sp, #0x10
101e3ccc: pop.w        {r4, r5, fp, pc}
101e3cd0: movs         r2, #0
101e3cd2: strd         r2, r2, [sp, #8]
101e3cd6: mov          r0, r3
101e3cd8: ldr          r3, [r3]
101e3cda: add          r1, sp, #8
101e3cdc: ldr.w        r3, [r3, #0x90]
101e3ce0: blx          r3
101e3ce2: cmp          r0, #0
101e3ce4: bne          #0x101e3cbe
101e3ce6: ldr          r2, [r5, #8]
101e3ce8: ldr          r3, [r2, #0xc]
101e3cea: cbnz         r3, #0x101e3cf4
101e3cec: ldr          r0, [pc, #0x5c] ; 0xfffffefe
101e3cee: add          sp, #0x10
101e3cf0: pop.w        {r4, r5, fp, pc}
101e3cf4: cmp          r3, #1
101e3cf6: bne          #0x101e3d06
101e3cf8: ldr          r0, [r2, #4]
101e3cfa: ldrd         r2, r1, [sp, #8]
101e3cfe: bl           #0x101ac780
101e3d02: cmp          r0, #0
101e3d04: bne          #0x101e3cbe
101e3d06: movs         r3, #0
101e3d08: str          r3, [sp]
101e3d0a: ldr.w        r3, [r5, #0x348]
101e3d0e: movw         r1, #0x79e8
101e3d12: movt         r1, #0x102d
101e3d16: mov          r2, sp
101e3d18: mov          r0, r3
101e3d1a: ldr          r3, [r3]
101e3d1c: ldr          r3, [r3, #0x14]
101e3d1e: blx          r3
101e3d20: cmp          r0, #0
101e3d22: bne          #0x101e3cbe
101e3d24: ldr          r4, [sp]
101e3d26: ldrd         r3, r2, [sp, #8]
101e3d2a: movw         r1, #0x75a0
101e3d2e: movt         r1, #0x102d
101e3d32: mov          r0, r4
101e3d34: ldr          r4, [r4]
101e3d36: ldr          r4, [r4, #0x70]
101e3d38: blx          r4
101e3d3a: cmp          r0, #0
101e3d3c: bne          #0x101e3cbe
101e3d3e: movs         r3, #1
101e3d40: strb.w       r3, [r5, #0x344]
101e3d44: movs         r0, #0
101e3d46: add          sp, #0x10
101e3d48: pop.w        {r4, r5, fp, pc}
