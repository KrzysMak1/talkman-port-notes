00442c24: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
00442c28: add.w        fp, sp, #0x18
00442c2c: sub          sp, #0x48
00442c2e: movw         r4, #0x2030
00442c32: movt         r4, #0x5a
00442c36: mov          r7, r2
00442c38: ldr          r2, [pc, #0xdc] ; literal 0x7370694e
00442c3a: ldr          r4, [r4]
00442c3c: mov          r8, r1
00442c3e: mov          sb, r0
00442c40: movs         r1, #0x10
00442c42: mov.w        r0, #0x200
00442c46: mov          r6, r3
00442c48: blx          r4
00442c4a: mov          r5, r0
00442c4c: cmp          r5, #0
00442c4e: beq          #0x442cea
00442c50: movw         r4, #0x8ad4
00442c54: movt         r4, #0x5e
00442c58: movs         r3, #0
00442c5a: strd         r4, r3, [r5]
00442c5e: ldr          r4, [sp, #0x84]
00442c60: strd         r4, r3, [r5, #8]
00442c64: ldr          r3, [r6, #4]
00442c66: movw         r4, #0x8a84
00442c6a: movt         r4, #0x5e
00442c6e: add          r2, sp, #0x28
00442c70: strd         r4, r3, [sp, #0x38]
00442c74: ldr          r3, [r6, #8]
00442c76: add          r1, sp, #0x30
00442c78: str          r3, [sp, #0x40]
00442c7a: movw         r3, #0x8b14
00442c7e: movt         r3, #0x5e
00442c82: str          r3, [sp, #0x20]
00442c84: ldr          r3, [r7, #4]
00442c86: str          r3, [sp, #0x24]
00442c88: movw         r3, #0x8b00
00442c8c: movt         r3, #0x5e
00442c90: str          r3, [sp, #0x28]
00442c92: ldr.w        r3, [r8, #4]
00442c96: str          r3, [sp, #0x2c]
00442c98: movw         r3, #0x8b28
00442c9c: movt         r3, #0x5e
00442ca0: str          r3, [sp, #0x30]
00442ca2: ldr.w        r3, [sb, #4]
00442ca6: str          r3, [sp, #0x34]
00442ca8: ldr          r3, [sp, #0x80]
00442caa: str          r3, [sp, #0x1c]
00442cac: ldr          r3, [sp, #0x7c]
00442cae: str          r3, [sp, #0x18]
00442cb0: ldr          r3, [sp, #0x78]
00442cb2: str          r3, [sp, #0x14]
00442cb4: ldr          r3, [sp, #0x74]
00442cb6: str          r3, [sp, #0x10]
00442cb8: ldr          r3, [sp, #0x70]
00442cba: str          r3, [sp, #0xc]
00442cbc: ldr          r3, [sp, #0x6c]
00442cbe: str          r3, [sp, #8]
00442cc0: ldr          r3, [sp, #0x68]
00442cc2: str          r3, [sp, #4]
00442cc4: add          r3, sp, #0x38
00442cc6: str          r3, [sp]
00442cc8: add          r3, sp, #0x20
00442cca: bl           #0x442d1c
00442cce: cbz          r0, #0x442cec
00442cd0: ldr          r3, [r5]
00442cd2: movs         r1, #0
00442cd4: mov          r0, r5
00442cd6: ldr          r3, [r3]
00442cd8: blx          r3
00442cda: movw         r3, #0x2148
00442cde: movt         r3, #0x5a
00442ce2: ldr          r1, [pc, #0x34] ; literal 0x7370694e
00442ce4: mov          r0, r5
00442ce6: ldr          r3, [r3]
00442ce8: blx          r3
00442cea: movs         r5, #0
00442cec: movw         r0, #0x7c6c
00442cf0: movt         r0, #0x57
00442cf4: mov          r1, r5
00442cf6: bl           #0x442b80
00442cfa: movw         r3, #0x8768
00442cfe: movt         r3, #0x5e
00442d02: mov          r0, r5
00442d04: str.w        r3, [sb]
00442d08: str.w        r3, [r8]
00442d0c: str          r3, [r7]
00442d0e: str          r3, [r6]
00442d10: add          sp, #0x48
00442d12: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
