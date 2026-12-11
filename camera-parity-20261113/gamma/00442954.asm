00442954: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
00442958: add.w        fp, sp, #0x18
0044295c: ldr          r7, [pc, #0x208] ; 0x10100003
0044295e: mov          r4, r2
00442960: mov          r5, r3
00442962: cmp          r4, r7
00442964: mov          r8, r1
00442966: bhi          #0x442a56
00442968: beq          #0x442a22
0044296a: ldr          r7, [pc, #0x1f8] ; 0x1100002
0044296c: cmp          r4, r7
0044296e: bhi          #0x4429e0
00442970: beq          #0x4429ac
00442972: ldr          r7, [pc, #0x1ec] ; 0x1100001
00442974: cmp          r4, r7
00442976: bne          #0x442a68
00442978: movw         r3, #0x2030
0044297c: movt         r3, #0x5a
00442980: ldr          r2, [pc, #0x1c8] ; 0x7370694e
00442982: movs         r1, #0x20
00442984: ldr          r3, [r3]
00442986: mov.w        r0, #0x200
0044298a: blx          r3
0044298c: mov          r6, r0
0044298e: cmp          r6, #0
00442990: beq.w        #0x442b42
00442994: movs         r3, #0
00442996: strd         r3, r3, [r6, #4]
0044299a: strd         r3, r3, [r6, #0x10]
0044299e: strd         r3, r3, [r6, #0x18]
004429a2: movw         r3, #0x90b4
004429a6: movt         r3, #0x5e
004429aa: b            #0x442b04
004429ac: movw         r3, #0x2030
004429b0: movt         r3, #0x5a
004429b4: ldr          r2, [pc, #0x194] ; 0x7370694e
004429b6: movs         r1, #0x20
004429b8: ldr          r3, [r3]
004429ba: mov.w        r0, #0x200
004429be: blx          r3
004429c0: mov          r6, r0
004429c2: cmp          r6, #0
004429c4: beq.w        #0x442b42
004429c8: movs         r3, #0
004429ca: strd         r3, r3, [r6, #4]
004429ce: strd         r3, r3, [r6, #0x10]
004429d2: strd         r3, r3, [r6, #0x18]
004429d6: movw         r3, #0x9090
004429da: movt         r3, #0x5e
004429de: b            #0x442b04
004429e0: ldr          r3, [pc, #0x178] ; 0x10100001
004429e2: subs         r3, r4, r3
004429e4: cmp          r3, #1
004429e6: bhi          #0x442a68
004429e8: movw         r3, #0x2030
004429ec: movt         r3, #0x5a
004429f0: ldr          r2, [pc, #0x158] ; 0x7370694e
004429f2: movs         r1, #0x20
004429f4: ldr          r3, [r3]
004429f6: mov.w        r0, #0x200
004429fa: blx          r3
004429fc: mov          r6, r0
004429fe: cmp          r6, #0
00442a00: beq.w        #0x442b42
00442a04: movs         r3, #0
00442a06: movs         r2, #1
00442a08: strb         r2, [r6, #0xc]
00442a0a: strd         r3, r3, [r6, #4]
00442a0e: strd         r3, r3, [r6, #0x10]
00442a12: strd         r3, r3, [r6, #0x18]
00442a16: movw         r3, #0x9070
00442a1a: movt         r3, #0x5e
00442a1e: mov          r2, r4
00442a20: b            #0x442b0a
00442a22: movw         r3, #0x2030
00442a26: movt         r3, #0x5a
00442a2a: ldr          r2, [pc, #0x120] ; 0x7370694e
00442a2c: movs         r1, #0x20
00442a2e: ldr          r3, [r3]
00442a30: mov.w        r0, #0x200
00442a34: blx          r3
00442a36: mov          r6, r0
00442a38: cmp          r6, #0
00442a3a: beq.w        #0x442b42
00442a3e: movs         r3, #0
00442a40: strd         r3, r3, [r6, #4]
00442a44: strd         r3, r3, [r6, #0x10]
00442a48: strd         r3, r3, [r6, #0x18]
00442a4c: movw         r3, #0x90a8
00442a50: movt         r3, #0x5e
00442a54: b            #0x442b04
00442a56: ldr          r7, [pc, #0x100] ; 0x10100004
00442a58: cmp          r4, r7
00442a5a: beq          #0x442ad6
00442a5c: ldr          r7, [pc, #0xf4] ; 0x10100005
00442a5e: cmp          r4, r7
00442a60: beq          #0x442aa4
00442a62: ldr          r7, [pc, #0xec] ; 0x10100006
00442a64: cmp          r4, r7
00442a66: beq          #0x442a72
00442a68: mvn          r4, #0x106
00442a6c: mov          r0, r4
00442a6e: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
00442a72: movw         r3, #0x2030
00442a76: movt         r3, #0x5a
00442a7a: ldr          r2, [pc, #0xd0] ; 0x7370694e
00442a7c: movs         r1, #0x20
00442a7e: ldr          r3, [r3]
00442a80: mov.w        r0, #0x200
00442a84: blx          r3
00442a86: mov          r6, r0
00442a88: cmp          r6, #0
00442a8a: beq          #0x442b42
00442a8c: movs         r3, #0
00442a8e: strd         r3, r3, [r6, #4]
00442a92: strd         r3, r3, [r6, #0x10]
00442a96: strd         r3, r3, [r6, #0x18]
00442a9a: movw         r3, #0x9084
00442a9e: movt         r3, #0x5e
00442aa2: b            #0x442b04
00442aa4: movw         r3, #0x2030
00442aa8: movt         r3, #0x5a
00442aac: ldr          r2, [pc, #0x9c] ; 0x7370694e
00442aae: movs         r1, #0x20
00442ab0: ldr          r3, [r3]
00442ab2: mov.w        r0, #0x200
00442ab6: blx          r3
00442ab8: mov          r6, r0
00442aba: cmp          r6, #0
00442abc: beq          #0x442b42
00442abe: movs         r3, #0
00442ac0: strd         r3, r3, [r6, #4]
00442ac4: strd         r3, r3, [r6, #0x10]
00442ac8: strd         r3, r3, [r6, #0x18]
00442acc: movw         r3, #0x909c
00442ad0: movt         r3, #0x5e
00442ad4: b            #0x442b04
00442ad6: movw         r3, #0x2030
00442ada: movt         r3, #0x5a
00442ade: ldr          r2, [pc, #0x6c] ; 0x7370694e
00442ae0: movs         r1, #0x20
00442ae2: ldr          r3, [r3]
00442ae4: mov.w        r0, #0x200
00442ae8: blx          r3
00442aea: mov          r6, r0
00442aec: cbz          r6, #0x442b42
00442aee: movs         r3, #0
00442af0: strd         r3, r3, [r6, #4]
00442af4: strd         r3, r3, [r6, #0x10]
00442af8: strd         r3, r3, [r6, #0x18]
00442afc: movw         r3, #0x9064
00442b00: movt         r3, #0x5e
00442b04: movs         r2, #1
00442b06: strb         r2, [r6, #0xc]
00442b08: mov          r2, r7
00442b0a: str          r3, [r6]
00442b0c: ldr          r3, [r3]
00442b0e: mov          r1, r8
00442b10: mov          r0, r6
00442b12: blx          r3
00442b14: mov          r4, r0
00442b16: cbz          r4, #0x442b38
00442b18: ldr          r3, [r6]
00442b1a: movs         r1, #0
00442b1c: mov          r0, r6
00442b1e: ldr          r3, [r3, #4]
00442b20: blx          r3
00442b22: movw         r3, #0x2148
00442b26: movt         r3, #0x5a
00442b2a: ldr          r1, [pc, #0x20] ; 0x7370694e
00442b2c: mov          r0, r6
00442b2e: ldr          r3, [r3]
00442b30: blx          r3
00442b32: mov          r0, r4
00442b34: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
00442b38: movs         r4, #0
00442b3a: mov          r0, r4
00442b3c: str          r6, [r5]
00442b3e: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
00442b42: mvn          r4, #0x102
00442b46: mov          r0, r4
00442b48: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
