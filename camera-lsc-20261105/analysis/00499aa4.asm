00499aa4: push.w       {r4, r5, r6, r7, r8, fp, lr}
00499aa8: add.w        fp, sp, #0x14
00499aac: sub          sp, #0x14
00499aae: movw         r4, #0x2030
00499ab2: movt         r4, #0x5a
00499ab6: mov          r6, r2
00499ab8: ldr          r2, [pc, #0x6c] ; literal 0x7370694e
00499aba: ldr          r4, [r4]
00499abc: mov          r7, r1
00499abe: mov          r8, r0
00499ac0: movs         r1, #0xf8
00499ac2: mov.w        r0, #0x200
00499ac6: mov          r5, r3
00499ac8: blx          r4
00499aca: cbz          r0, #0x499b10
00499acc: ldr          r4, [sp, #0x34]
00499ace: mov          r3, r6
00499ad0: mov          r2, r7
00499ad2: str          r4, [sp, #8]
00499ad4: ldr          r4, [sp, #0x30]
00499ad6: mov          r1, r8
00499ad8: str          r5, [sp]
00499ada: str          r4, [sp, #4]
00499adc: bl           #0x499be0
00499ae0: mov          r4, r0
00499ae2: cbz          r4, #0x499b12
00499ae4: bl           #0x4be638
00499ae8: cbz          r0, #0x499af6
00499aea: str          r0, [r4, #0x6c]
00499aec: bl           #0x45a040
00499af0: str.w        r0, [r4, #0x84]
00499af4: cbnz         r0, #0x499b12
00499af6: ldr          r3, [r4]
00499af8: movs         r1, #0
00499afa: mov          r0, r4
00499afc: ldr          r3, [r3]
00499afe: blx          r3
00499b00: movw         r3, #0x2148
00499b04: movt         r3, #0x5a
00499b08: ldr          r1, [pc, #0x1c] ; literal 0x7370694e
00499b0a: mov          r0, r4
00499b0c: ldr          r3, [r3]
00499b0e: blx          r3
00499b10: movs         r4, #0
00499b12: movw         r0, #0xf94c
00499b16: movt         r0, #0x57
00499b1a: mov          r1, r4
00499b1c: bl           #0x442b80
00499b20: mov          r0, r4
00499b22: add          sp, #0x14
00499b24: pop.w        {r4, r5, r6, r7, r8, fp, pc}
