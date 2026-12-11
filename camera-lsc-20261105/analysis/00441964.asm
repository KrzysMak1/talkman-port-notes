00441964: push.w       {r3, r4, r5, r6, fp, lr}
00441968: add.w        fp, sp, #0x10
0044196c: mov          r4, r0
0044196e: ldr          r5, [r4, #0x34]
00441970: movs         r6, #0
00441972: cbz          r5, #0x44198c
00441974: movs         r1, #1
00441976: mov          r0, r5
00441978: bl           #0x4458b8
0044197c: cbz          r0, #0x44198c
0044197e: ldrb.w       r3, [r5, #0x28]
00441982: mov          r6, r5
00441984: cbz          r3, #0x44198c
00441986: ldr          r3, [r5, #0x10]
00441988: adds         r3, r3, #1
0044198a: str          r3, [r5, #0x10]
0044198c: add.w        r0, r4, #0xc
00441990: bl           #0x44687c
00441994: cmp          r0, #0
00441996: bne.w        #0x441aa0
0044199a: ldr          r3, [r4, #0xc]
0044199c: cbnz         r3, #0x4419a4
0044199e: mvn          r0, #0x104
004419a2: b            #0x441aa0
004419a4: movw         r0, #0x7c60
004419a8: movt         r0, #0x57
004419ac: bl           #0x444798
004419b0: str          r0, [r4, #0x34]
004419b2: cbnz         r0, #0x4419ba
004419b4: mvn          r0, #0x102
004419b8: b            #0x441aa0
004419ba: movw         r3, #0x2030
004419be: movt         r3, #0x5a
004419c2: ldr          r2, [pc, #0xf4] ; literal 0x7370694e
004419c4: movs         r1, #4
004419c6: ldr          r3, [r3]
004419c8: mov.w        r0, #0x200
004419cc: blx          r3
004419ce: cbz          r0, #0x4419dc
004419d0: movw         r3, #0x8a68
004419d4: movt         r3, #0x5e
004419d8: str          r3, [r0]
004419da: b            #0x4419de
004419dc: movs         r0, #0
004419de: str          r0, [r4, #0x18]
004419e0: cbnz         r0, #0x4419e8
004419e2: mvn          r0, #0x102
004419e6: b            #0x441aa0
004419e8: add.w        r0, r4, #0x10
004419ec: bl           #0x446170
004419f0: cmp          r0, #0
004419f2: bne          #0x441aa0
004419f4: ldr          r1, [r4, #0x10]
004419f6: ldr          r2, [r4, #0x18]
004419f8: ldr          r3, [r1, #4]
004419fa: cbz          r3, #0x441a00
004419fc: ldr          r0, [pc, #0xc0] ; literal 0xfffffefe
004419fe: b            #0x441aa0
00441a00: cbnz         r2, #0x441a06
00441a02: ldr          r0, [pc, #0xb8] ; literal 0xfffffefa
00441a04: b            #0x441aa0
00441a06: movw         r3, #0x2030
00441a0a: movt         r3, #0x5a
00441a0e: str          r2, [r1, #4]
00441a10: ldr          r2, [pc, #0xa4] ; literal 0x7370694e
00441a12: ldr          r3, [r3]
00441a14: movs         r1, #0xb8
00441a16: mov.w        r0, #0x200
00441a1a: blx          r3
00441a1c: cbz          r0, #0x441a24
00441a1e: bl           #0x44f6a4
00441a22: b            #0x441a26
00441a24: movs         r0, #0
00441a26: str          r0, [r4, #0x14]
00441a28: cbnz         r0, #0x441a30
00441a2a: mvn          r0, #0x102
00441a2e: b            #0x441aa0
00441a30: ldr          r3, [r4, #0x10]
00441a32: ldr          r2, [pc, #0x80] ; literal 0x1100002
00441a34: movs         r1, #1
00441a36: mov          r0, r3
00441a38: ldr          r3, [r3]
00441a3a: lsls         r5, r1, #0x18
00441a3c: adds         r1, r5, #2
00441a3e: ldr          r3, [r3]
00441a40: blx          r3
00441a42: cbnz         r0, #0x441aa0
00441a44: movs         r3, #0
00441a46: str          r3, [sp]
00441a48: ldr          r3, [r4, #0x10]
00441a4a: mov          r2, sp
00441a4c: adds         r1, r5, #2
00441a4e: mov          r0, r3
00441a50: ldr          r3, [r3]
00441a52: ldr          r3, [r3, #0x10]
00441a54: blx          r3
00441a56: cbnz         r0, #0x441aa0
00441a58: ldr          r2, [r4, #0x34]
00441a5a: ldr          r1, [sp]
00441a5c: add.w        r0, r4, #0x38
00441a60: bl           #0x44d634
00441a64: str          r0, [r4, #0x1c]
00441a66: cbnz         r0, #0x441a6e
00441a68: mvn          r0, #0x102
00441a6c: b            #0x441aa0
00441a6e: add.w        r0, r4, #0x2c
00441a72: bl           #0x44c328
00441a76: cbnz         r0, #0x441aa0
00441a78: ldr          r2, [r4, #0x2c]
00441a7a: cbnz         r2, #0x441a82
00441a7c: mvn          r0, #0x104
00441a80: b            #0x441aa0
00441a82: ldr          r3, [r4, #0x1c]
00441a84: add.w        r1, r4, #0x30
00441a88: add.w        r0, r4, #0x38
00441a8c: str          r2, [r3, #8]
00441a8e: ldr          r3, [r4, #0x1c]
00441a90: ldr          r2, [r4, #0x2c]
00441a92: ldr          r3, [r3, #0x20]
00441a94: str          r3, [r2, #8]
00441a96: bl           #0x446c60
00441a9a: cmp          r0, #0
00441a9c: it           eq
00441a9e: moveq        r0, #0
00441aa0: cbz          r6, #0x441aae
00441aa2: ldrb.w       r3, [r6, #0x28]
00441aa6: cbz          r3, #0x441aae
00441aa8: ldr          r3, [r6, #0x10]
00441aaa: subs         r3, r3, #1
00441aac: str          r3, [r6, #0x10]
00441aae: pop.w        {r3, r4, r5, r6, fp, pc}
