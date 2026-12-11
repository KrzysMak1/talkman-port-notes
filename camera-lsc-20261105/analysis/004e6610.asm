004e6610: push.w       {r3, r4, fp, lr}
004e6614: add.w        fp, sp, #8
004e6618: movw         r3, #0x2030
004e661c: movt         r3, #0x5a
004e6620: ldr          r2, [pc, #0x6c] ; literal 0x7370694e
004e6622: movs         r1, #0x10
004e6624: ldr          r3, [r3]
004e6626: mov.w        r0, #0x200
004e662a: blx          r3
004e662c: mov          r4, r0
004e662e: cbz          r4, #0x4e6678
004e6630: movw         r3, #0xb120
004e6634: movt         r3, #0x5e
004e6638: ldr          r2, [pc, #0x54] ; literal 0x7370694e
004e663a: mov.w        r1, #0x400
004e663e: str          r3, [r4]
004e6640: movs         r3, #1
004e6642: strb         r3, [r4, #4]
004e6644: movs         r3, #0
004e6646: strd         r3, r3, [r4, #8]
004e664a: movw         r3, #0x2030
004e664e: movt         r3, #0x5a
004e6652: mov.w        r0, #0x200
004e6656: ldr          r3, [r3]
004e6658: blx          r3
004e665a: str          r0, [r4, #0xc]
004e665c: cbnz         r0, #0x4e667a
004e665e: ldr          r3, [r4]
004e6660: movs         r1, #0
004e6662: mov          r0, r4
004e6664: ldr          r3, [r3]
004e6666: blx          r3
004e6668: movw         r3, #0x2148
004e666c: movt         r3, #0x5a
004e6670: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
004e6672: mov          r0, r4
004e6674: ldr          r3, [r3]
004e6676: blx          r3
004e6678: movs         r4, #0
004e667a: movw         r0, #0x13d8
004e667e: movt         r0, #0x58
004e6682: mov          r1, r4
004e6684: bl           #0x442b80
004e6688: mov          r0, r4
004e668a: pop.w        {r3, r4, fp, pc}
