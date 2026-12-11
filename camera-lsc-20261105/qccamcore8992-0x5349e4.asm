005349e4: push.w       {r0, r1, r2, r3, r4, r5, r6, r7, fp, lr}
005349e8: add.w        fp, sp, #0x20
005349ec: mov          r6, r1
005349ee: ldr          r1, [pc, #0x138]
005349f0: mov          r4, r0
005349f2: ldr          r0, [pc, #0x130]
005349f4: movs         r5, #0
005349f6: bl           #0x426700
005349fa: ldr          r3, [r4, #4]
005349fc: mov          r0, r3
005349fe: ldr          r3, [r3]
00534a00: ldr.w        r3, [r3, #0x3e0]
00534a04: blx          r3
00534a06: cmp          r0, #0
00534a08: bne          #0x534ae0
00534a0a: ldr          r1, [pc, #0x114]
00534a0c: ldr          r0, [pc, #0x10c]
00534a0e: bl           #0x426700
00534a12: movw         r3, #0x7658
00534a16: ldrb         r3, [r4, r3]
00534a18: cbz          r3, #0x534a24
00534a1a: ldr          r1, [pc, #0xfc]
00534a1c: ldr          r0, [pc, #0xf4]
00534a1e: bl           #0x426700
00534a22: b            #0x534af2
00534a24: ldr          r3, [r4]
00534a26: mov          r1, r6
00534a28: mov          r0, r4
00534a2a: ldr.w        r3, [r3, #0xb8]
00534a2e: blx          r3
00534a30: mov          r5, r0
00534a32: cmp          r5, #0
00534a34: bne          #0x534af2
00534a36: ldr          r2, [r4, #0x68]
00534a38: cbz          r2, #0x534a42
00534a3a: ldr          r3, [r4, #0x64]
00534a3c: subs         r3, r3, r2
00534a3e: cmp          r3, #1
00534a40: blt          #0x534af2
00534a42: movw         r3, #0x37cc
00534a46: adds         r6, r4, r3
00534a48: movw         r3, #0x6148
00534a4c: adds         r7, r4, r3
00534a4e: movw         r3, #0x45a0
00534a52: add          r3, r4
00534a54: str          r3, [sp, #8]
00534a56: movw         r0, #0x6f1c
00534a5a: ldr          r0, [r4, r0]
00534a5c: add.w        r3, r4, #0x28
00534a60: str          r3, [sp]
00534a62: add.w        r3, r4, #0x50
00534a66: add.w        r2, r4, #0x3c
00534a6a: add.w        r1, r4, #0x14
00534a6e: str          r6, [sp, #0xc]
00534a70: str          r7, [sp, #4]
00534a72: bl           #0x5416d0
00534a76: mov          r5, r0
00534a78: cbz          r5, #0x534a86
00534a7a: ldr          r1, [pc, #0x94]
00534a7c: ldr          r0, [pc, #0x8c]
00534a7e: mov          r2, r5
00534a80: bl           #0x426700
00534a84: b            #0x534af2
00534a86: movw         r3, #0x29f8
00534a8a: adds         r0, r4, r3
00534a8c: movw         r3, #0xdd4
00534a90: mov          r1, r3
00534a92: mov          r2, r6
00534a94: bl           #0x55ae54
00534a98: mov          r0, r4
00534a9a: bl           #0x535374
00534a9e: mov          r5, r0
00534aa0: cbnz         r5, #0x534af2
00534aa2: ldr          r3, [r4, #4]
00534aa4: mov          r1, r6
00534aa6: mov          r0, r3
00534aa8: ldr          r3, [r3]
00534aaa: ldr.w        r3, [r3, #0x3ec]
00534aae: blx          r3
00534ab0: ldr          r1, [pc, #0x54]
00534ab2: mov          r5, r0
00534ab4: ldr          r0, [pc, #0x4c]
00534ab6: bl           #0x426700
00534aba: cbnz         r5, #0x534af2
00534abc: ldr          r3, [r4, #0x64]
00534abe: movs         r1, #0
00534ac0: mov          r0, r4
00534ac2: str          r3, [r4, #0x68]
00534ac4: bl           #0x534f04
00534ac8: ldr          r1, [r4, #0x64]
00534aca: mov          r0, r4
00534acc: bl           #0x534b2c
00534ad0: movw         r3, #0xdd4
00534ad4: mov          r1, r3
00534ad6: mov          r2, r6
00534ad8: mov          r0, r7
00534ada: bl           #0x55ae54
00534ade: b            #0x534af2
00534ae0: movw         r2, #0x7660
00534ae4: ldr          r3, [r4, r2]
00534ae6: ldr          r1, [pc, #0x18]
00534ae8: ldr          r0, [pc, #0x10]
00534aea: adds         r3, r3, #1
00534aec: str          r3, [r4, r2]
00534aee: bl           #0x426700
00534af2: mov          r0, r5
00534af4: add          sp, #0x10
00534af6: pop.w        {r4, r5, r6, r7, fp, pc}
