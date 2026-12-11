00008f3c: push.w       {r4, r5, r6, r7, r8, lr}
00008f40: sub          sp, #0x18
00008f42: mov          r4, r0
00008f44: ldr          r0, [pc, #0x188] ; 0x35b1e
00008f46: add          r0, pc
00008f48: ldr          r0, [r0]
00008f4a: ldr          r0, [r0]
00008f4c: str          r0, [sp, #0x14]
00008f4e: movs         r0, #0
00008f50: strd         r0, r0, [sp, #8]
00008f54: movw         r0, #0x3d10
00008f58: ldr          r1, [r4, r0]
00008f5a: cmp          r1, #0
00008f5c: beq.w        #0x90a8
00008f60: add.w        r8, r4, r0
00008f64: movw         r0, #0x3d20
00008f68: adds         r1, r4, r0
00008f6a: add          r2, sp, #8
00008f6c: mov          r0, r4
00008f6e: blx          #0x5f90
00008f72: ldr          r1, [pc, #0x160] ; 0x269ad
00008f74: movs         r0, #4
00008f76: ldr          r2, [pc, #0x160] ; 0x26994
00008f78: add          r1, pc
00008f7a: ldrd         r5, r6, [sp, #8]
00008f7e: add          r2, pc
00008f80: blx          #0x5e58
00008f84: ldrd         r0, r1, [sp, #8]
00008f88: movw         r2, #0x3c24
00008f8c: str          r1, [r4, r2]
00008f8e: movw         r1, #0x3c20
00008f92: movw         r2, #0x5a28
00008f96: str          r0, [r4, r1]
00008f98: movw         r1, #0x3c1c
00008f9c: movs         r0, #1
00008f9e: str          r0, [r4, r1]
00008fa0: ldrb         r2, [r4, r2]
00008fa2: tst.w        r2, #2
00008fa6: beq          #0x8fba
00008fa8: add          r1, r4
00008faa: movs         r2, #3
00008fac: str          r2, [r1]
00008fae: movw         r1, #0x3c94
00008fb2: str          r6, [r4, r1]
00008fb4: movw         r1, #0x3c90
00008fb8: str          r5, [r4, r1]
00008fba: movw         r3, #0x5984
00008fbe: movw         r1, #0x4ca0
00008fc2: ldr          r2, [pc, #0x11c] ; 0x26dc6
00008fc4: movw         r5, #0x3c18
00008fc8: ldr          r6, [r4, r1]
00008fca: movw         r7, #0x877c
00008fce: ldr          r1, [pc, #0x10c] ; 0x26d96
00008fd0: ldr          r3, [r4, r3]
00008fd2: add          r2, pc
00008fd4: str          r3, [r4, r5]
00008fd6: add          r1, pc
00008fd8: str          r0, [r4, r7]
00008fda: movw         r0, #0x8778
00008fde: movs         r7, #0
00008fe0: str          r7, [r4, r0]
00008fe2: movs         r0, #4
00008fe4: str          r3, [sp]
00008fe6: blx          #0x5e58
00008fea: ldrh.w       r0, [r6, #0xe4c]
00008fee: mov.w        r1, #0x3c80
00008ff2: str          r0, [r4, r1]
00008ff4: movw         r1, #0x3c84
00008ff8: movw         r2, #0x3cf4
00008ffc: ldrh.w       r0, [r6, #0xe4c]
00009000: add          r5, r4
00009002: str          r0, [r4, r1]
00009004: movw         r1, #0x3c88
00009008: ldrh.w       r0, [r6, #0xe4c]
0000900c: str          r0, [r4, r1]
0000900e: movw         r1, #0x3c8c
00009012: ldrh.w       r0, [r6, #0xe4c]
00009016: str          r0, [r4, r1]
00009018: movw         r0, #0x10b8
0000901c: ldrh         r1, [r6, r0]
0000901e: str          r1, [r4, r2]
00009020: movw         r2, #0x3cf8
00009024: ldrh         r1, [r6, r0]
00009026: str          r1, [r4, r2]
00009028: movw         r2, #0x3cfc
0000902c: ldrh         r1, [r6, r0]
0000902e: str          r1, [r4, r2]
00009030: mov.w        r1, #0x3d00
00009034: ldrh         r0, [r6, r0]
00009036: str          r0, [r4, r1]
00009038: movw         r0, #0xf4cc
0000903c: ldr          r3, [r4, r0]
0000903e: movw         r0, #0x3cf0
00009042: cmp          r3, #0
00009044: it           eq
00009046: moveq        r3, #1
00009048: str          r3, [r4, r0]
0000904a: cmp          r3, #1
0000904c: beq          #0x905c
0000904e: ldr          r1, [pc, #0x94] ; 0x26d5e
00009050: movs         r0, #4
00009052: ldr          r2, [pc, #0x94] ; 0x26d42
00009054: add          r1, pc
00009056: add          r2, pc
00009058: blx          #0x5e58
0000905c: mov          r0, r4
0000905e: blx          #0x5f9c
00009062: ldr          r1, [pc, #0x88] ; 0x26528
00009064: movs         r0, #4
00009066: ldr          r2, [pc, #0x88] ; 0x26549
00009068: mov.w        r3, #0x100
0000906c: add          r1, pc
0000906e: add          r2, pc
00009070: blx          #0x5e58
00009074: movw         r0, #0x4cb8
00009078: movs         r2, #0xf8
0000907a: ldr          r1, [r4, r0]
0000907c: orr          r1, r1, #0x100
00009080: str          r1, [r4, r0]
00009082: movw         r0, #0x54ec
00009086: add          r0, r4
00009088: mov          r1, r5
0000908a: blx          #0x5e7c
0000908e: movw         r0, #0x4cb4
00009092: movs         r1, #1
00009094: str          r1, [r4, r0]
00009096: mov.w        r0, #0x10a0
0000909a: movw         r1, #0x5690
0000909e: ldr          r0, [r4, r0]
000090a0: str          r0, [r4, r1]
000090a2: str.w        r7, [r8]
000090a6: b            #0x90b6
000090a8: ldr          r1, [pc, #0x48] ; 0x26840
000090aa: movs         r0, #4
000090ac: ldr          r2, [pc, #0x48] ; 0x26862
000090ae: add          r1, pc
000090b0: add          r2, pc
000090b2: blx          #0x5e58
000090b6: ldr          r0, [pc, #0x44] ; 0x359aa
000090b8: ldr          r1, [sp, #0x14]
000090ba: add          r0, pc
000090bc: ldr          r0, [r0]
000090be: ldr          r0, [r0]
000090c0: subs         r0, r0, r1
000090c2: itt          eq
000090c4: addeq        sp, #0x18
000090c6: popeq.w      {r4, r5, r6, r7, r8, pc}
000090ca: blx          #0x5e34
000090ce: nop          
000090d0: ldrh         r6, [r3, r4]
000090d2: movs         r3, r0
000090d4: ldr          r5, [r5, #0x18]
000090d6: movs         r2, r0
000090d8: ldr          r4, [r2, #0x18]
000090da: movs         r2, r0
000090dc: ldr          r6, [r2, #0x58]
000090de: movs         r2, r0
000090e0: ldr          r6, [r0, #0x5c]
000090e2: movs         r2, r0
000090e4: ldr          r6, [r3, #0x54]
000090e6: movs         r2, r0
000090e8: ldr          r2, [r0, #0x54]
000090ea: movs         r2, r0
000090ec: str          r0, [r5, #0x50]
000090ee: movs         r2, r0
000090f0: str          r1, [r1, #0x54]
000090f2: movs         r2, r0
000090f4: ldr          r0, [r0, #4]
000090f6: movs         r2, r0
000090f8: ldr          r2, [r4, #4]
000090fa: movs         r2, r0
000090fc: ldr          r2, [r5, r6]
000090fe: movs         r3, r0
