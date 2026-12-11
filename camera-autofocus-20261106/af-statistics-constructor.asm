004b6140: push.w       {r3, r4, fp, lr}
004b6144: add.w        fp, sp, #8
004b6148: movw         r3, #0x2030
004b614c: movt         r3, #0x5a
004b6150: ldr          r2, [pc, #0x54] ; literal 0x7370694e
004b6152: movs         r1, #0x18
004b6154: ldr          r3, [r3]
004b6156: mov.w        r0, #0x200
004b615a: blx          r3
004b615c: mov          r4, r0
004b615e: cbz          r4, #0x4b61a0
004b6160: movw         r3, #0xaa40
004b6164: movt         r3, #0x5e
004b6168: movs         r2, #0
004b616a: strd         r3, r2, [r4]
004b616e: movs         r3, #1
004b6170: strd         r3, r3, [r4, #0xc]
004b6174: str          r2, [r4, #8]
004b6176: strb         r2, [r4, #0x14]
004b6178: bl           #0x4b61ac
004b617c: cmp          r0, #0
004b617e: mov          r0, r4
004b6180: beq          #0x4b619c
004b6182: ldr          r3, [r4]
004b6184: movs         r1, #0
004b6186: ldr          r3, [r3]
004b6188: blx          r3
004b618a: movw         r3, #0x2148
004b618e: movt         r3, #0x5a
004b6192: ldr          r1, [pc, #0x14] ; literal 0x7370694e
004b6194: mov          r0, r4
004b6196: ldr          r3, [r3]
004b6198: blx          r3
004b619a: movs         r0, #0
004b619c: pop.w        {r3, r4, fp, pc}
004b61a0: movs         r0, #0
004b61a2: pop.w        {r3, r4, fp, pc}
