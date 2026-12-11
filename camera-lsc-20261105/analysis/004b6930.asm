004b6930: push.w       {r3, r4, fp, lr}
004b6934: add.w        fp, sp, #8
004b6938: movw         r3, #0x2030
004b693c: movt         r3, #0x5a
004b6940: ldr          r2, [pc, #0x54] ; literal 0x7370694e
004b6942: movs         r1, #8
004b6944: ldr          r3, [r3]
004b6946: mov.w        r0, #0x200
004b694a: blx          r3
004b694c: mov          r4, r0
004b694e: cbz          r4, #0x4b6980
004b6950: movw         r3, #0x8b78
004b6954: movt         r3, #0x5e
004b6958: str          r3, [r4]
004b695a: movs         r3, #0
004b695c: str          r3, [r4, #4]
004b695e: bl           #0x4e6610
004b6962: str          r0, [r4, #4]
004b6964: cbnz         r0, #0x4b6982
004b6966: ldr          r3, [r4]
004b6968: movs         r1, #0
004b696a: mov          r0, r4
004b696c: ldr          r3, [r3]
004b696e: blx          r3
004b6970: movw         r3, #0x2148
004b6974: movt         r3, #0x5a
004b6978: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
004b697a: mov          r0, r4
004b697c: ldr          r3, [r3]
004b697e: blx          r3
004b6980: movs         r4, #0
004b6982: movw         r0, #0x420
004b6986: movt         r0, #0x58
004b698a: mov          r1, r4
004b698c: bl           #0x442b80
004b6990: mov          r0, r4
004b6992: pop.w        {r3, r4, fp, pc}
