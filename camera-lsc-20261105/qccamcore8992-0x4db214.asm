004db214: push.w       {r4, r5, fp, lr}
004db218: add.w        fp, sp, #8
004db21c: mov          r4, r0
004db21e: ldr          r0, [r4, #4]
004db220: movw         r3, #0xabb4
004db224: movt         r3, #0x5e
004db228: mov          r5, r1
004db22a: str          r3, [r4]
004db22c: cbz          r0, #0x4db23c
004db22e: movw         r3, #0x2148
004db232: movt         r3, #0x5a
004db236: ldr          r1, [pc, #0x20]
004db238: ldr          r3, [r3]
004db23a: blx          r3
004db23c: movs         r3, #0
004db23e: str          r3, [r4, #4]
004db240: tst.w        r5, #1
004db244: mov          r0, r4
004db246: beq          #0x4db252
004db248: bl           #0x402260
004db24c: mov          r0, r4
004db24e: pop.w        {r4, r5, fp, pc}
004db252: pop.w        {r4, r5, fp, pc}
