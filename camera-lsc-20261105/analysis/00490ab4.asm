00490ab4: push.w       {r3, r4, fp, lr}
00490ab8: add.w        fp, sp, #8
00490abc: movw         r3, #0x2030
00490ac0: movt         r3, #0x5a
00490ac4: ldr          r2, [pc, #0x4c] ; literal 0x7370694e
00490ac6: movw         r1, #0xbe8
00490aca: ldr          r3, [r3]
00490acc: mov.w        r0, #0x200
00490ad0: blx          r3
00490ad2: cbz          r0, #0x490afc
00490ad4: bl           #0x491da4
00490ad8: mov          r4, r0
00490ada: cbz          r4, #0x490afe
00490adc: bl           #0x4911e0
00490ae0: cbz          r0, #0x490afe
00490ae2: ldr          r3, [r4]
00490ae4: movs         r1, #0
00490ae6: mov          r0, r4
00490ae8: ldr          r3, [r3]
00490aea: blx          r3
00490aec: movw         r3, #0x2148
00490af0: movt         r3, #0x5a
00490af4: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
00490af6: mov          r0, r4
00490af8: ldr          r3, [r3]
00490afa: blx          r3
00490afc: movs         r4, #0
00490afe: movw         r0, #0xe978
00490b02: movt         r0, #0x57
00490b06: mov          r1, r4
00490b08: bl           #0x442b80
00490b0c: mov          r0, r4
00490b0e: pop.w        {r3, r4, fp, pc}
