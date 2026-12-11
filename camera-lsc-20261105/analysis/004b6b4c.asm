004b6b4c: push.w       {r3, r4, r5, r6, fp, lr}
004b6b50: add.w        fp, sp, #0x10
004b6b54: movw         r3, #0x2030
004b6b58: movt         r3, #0x5a
004b6b5c: ldr          r2, [pc, #0x54] ; literal 0x7370694e
004b6b5e: mov          r5, r1
004b6b60: ldr          r3, [r3]
004b6b62: mov          r6, r0
004b6b64: mov.w        r1, #0x160
004b6b68: mov.w        r0, #0x200
004b6b6c: blx          r3
004b6b6e: cbz          r0, #0x4b6b9c
004b6b70: bl           #0x4b6bb8
004b6b74: mov          r4, r0
004b6b76: cbz          r4, #0x4b6b9e
004b6b78: mov          r2, r5
004b6b7a: mov          r1, r6
004b6b7c: bl           #0x4b6cfc
004b6b80: cbz          r0, #0x4b6b9e
004b6b82: ldr          r3, [r4]
004b6b84: movs         r1, #0
004b6b86: mov          r0, r4
004b6b88: ldr          r3, [r3]
004b6b8a: blx          r3
004b6b8c: movw         r3, #0x2148
004b6b90: movt         r3, #0x5a
004b6b94: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
004b6b96: mov          r0, r4
004b6b98: ldr          r3, [r3]
004b6b9a: blx          r3
004b6b9c: movs         r4, #0
004b6b9e: movw         r0, #0x454
004b6ba2: movt         r0, #0x58
004b6ba6: mov          r1, r4
004b6ba8: bl           #0x442b80
004b6bac: mov          r0, r4
004b6bae: pop.w        {r3, r4, r5, r6, fp, pc}
