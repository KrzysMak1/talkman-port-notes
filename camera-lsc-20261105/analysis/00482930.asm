00482930: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00482934: add.w        fp, sp, #0x1c
00482938: sub          sp, #0x14
0048293a: mov          r7, r3
0048293c: movs         r4, #0
0048293e: mov          sb, r2
00482940: mov          r6, r1
00482942: mov          r5, r0
00482944: cbz          r7, #0x48296a
00482946: addw         r0, r0, #0x5cc
0048294a: mov          r1, r3
0048294c: bl           #0x487ae8
00482950: mov          r4, r0
00482952: cmp          r4, #0
00482954: bne.w        #0x482b56
00482958: ldrh.w       r3, [r7, #0x76]
0048295c: cbz          r3, #0x482968
0048295e: movs         r2, #1
00482960: strb.w       r2, [r5, #0x5f8]
00482964: strh.w       r3, [r5, #0x5fa]
00482968: movs         r4, #0
0048296a: mov.w        sl, #0x24c
0048296e: cmp          r6, #0
00482970: beq.w        #0x482ac4
00482974: ldrb.w       r3, [r6, #0x50]
00482978: add.w        r1, r6, #0x6c
0048297c: add.w        r0, r5, #8
00482980: strb         r3, [r5]
00482982: ldrh.w       r3, [r6, #0x52]
00482986: strh         r3, [r5, #2]
00482988: ldrh.w       r3, [r6, #0x54]
0048298c: strh         r3, [r5, #4]
0048298e: bl           #0x482b60
00482992: mov          r4, r0
00482994: cmp          r4, #0
00482996: bne.w        #0x482b56
0048299a: add.w        r0, r5, #0x98
0048299e: add.w        r1, r6, #0x120
004829a2: bl           #0x482f50
004829a6: mov          r4, r0
004829a8: cmp          r4, #0
004829aa: bne.w        #0x482b56
004829ae: movs         r3, #0xa
004829b0: strh.w       r3, [r5, #0x2ec]
004829b4: ldrh.w       r3, [r6, #0x282]
004829b8: add.w        r8, r5, sl
004829bc: mov          r0, r8
004829be: strh.w       r3, [r5, #0x2e8]
004829c2: ldrh.w       r3, [r6, #0x284]
004829c6: strh.w       r3, [r5, #0x2ea]
004829ca: ldrh.w       r3, [r6, #0x27e]
004829ce: strh.w       r3, [r5, #0x2e4]
004829d2: ldrh.w       r3, [r6, #0x280]
004829d6: strh.w       r3, [r5, #0x2e6]
004829da: bl           #0x4a92b8
004829de: add.w        r0, r8, #0x4c
004829e2: bl           #0x4a92b8
004829e6: add.w        r1, r6, #0x120
004829ea: mov          r0, r8
004829ec: bl           #0x484694
004829f0: mov          r4, r0
004829f2: cmp          r4, #0
004829f4: bne.w        #0x482b56
004829f8: ldrb.w       r3, [r8]
004829fc: cbz          r3, #0x482a34
004829fe: mov          r2, r7
00482a00: add.w        r1, r6, #0x120
00482a04: add.w        r0, r8, #0x4c
00482a08: bl           #0x4848dc
00482a0c: mov          r4, r0
00482a0e: cmp          r4, #0
00482a10: bne.w        #0x482b56
00482a14: ldrb.w       r3, [r8, #0x4c]
00482a18: cbnz         r3, #0x482a34
00482a1a: ldrb.w       r3, [r5, #0x5d1]
00482a1e: cbz          r3, #0x482a32
00482a20: add.w        r2, r6, #0x120
00482a24: addw         r1, r5, #0x5cc
00482a28: mov          r0, r8
00482a2a: bl           #0x484a10
00482a2e: mov          r4, r0
00482a30: b            #0x482a34
00482a32: movs         r4, #0
00482a34: cmp          r4, #0
00482a36: bne.w        #0x482b56
00482a3a: add.w        r1, r6, #0x1b0
00482a3e: add.w        r0, r5, #0x168
00482a42: bl           #0x483fec
00482a46: mov          r4, r0
00482a48: cmp          r4, #0
00482a4a: bne.w        #0x482b56
00482a4e: cmp.w        sb, #0
00482a52: beq          #0x482a68
00482a54: add.w        r2, sb, #8
00482a58: add.w        r0, r5, #0x1f4
00482a5c: mov          r3, r7
00482a5e: bl           #0x4877c0
00482a62: mov          r4, r0
00482a64: cmp          r4, #0
00482a66: bne          #0x482b56
00482a68: add.w        r0, r5, #0x2f0
00482a6c: add.w        r1, r6, #0x478
00482a70: bl           #0x486ba0
00482a74: mov          r4, r0
00482a76: cmp          r4, #0
00482a78: bne          #0x482b56
00482a7a: addw         r0, r5, #0x4f4
00482a7e: add.w        r1, r6, #0x478
00482a82: bl           #0x486f74
00482a86: mov          r4, r0
00482a88: cmp          r4, #0
00482a8a: bne          #0x482b56
00482a8c: ldr          r3, [r6, #0x64]
00482a8e: add.w        r1, r6, #0x510
00482a92: addw         r0, r5, #0x4fc
00482a96: str          r3, [sp, #8]
00482a98: ldrb.w       r3, [r6, #0x5a]
00482a9c: add.w        r2, r6, #0x120
00482aa0: str          r3, [sp, #4]
00482aa2: ldr          r3, [r6, #0x60]
00482aa4: str          r3, [sp]
00482aa6: ldrb.w       r3, [r6, #0x59]
00482aaa: bl           #0x486ff4
00482aae: mov          r4, r0
00482ab0: cmp          r4, #0
00482ab2: bne          #0x482b56
00482ab4: ldrb.w       r3, [r6, #0x4a0]
00482ab8: strb.w       r3, [r5, #0x5fc]
00482abc: ldrh.w       r3, [r6, #0x496]
00482ac0: strh.w       r3, [r5, #0x5fe]
00482ac4: ldr          r1, [sp, #0x3c]
00482ac6: mov.w        r8, #0x308
00482aca: cbz          r1, #0x482ada
00482acc: add.w        r0, r5, r8
00482ad0: bl           #0x486c24
00482ad4: mov          r4, r0
00482ad6: cbnz         r4, #0x482b56
00482ad8: b            #0x482ae0
00482ada: movs         r3, #0
00482adc: str.w        r3, [r5, #0x4f0]
00482ae0: ldr          r6, [sp, #0x38]
00482ae2: cbz          r6, #0x482b20
00482ae4: ldrb         r3, [r6, #1]
00482ae6: cbz          r3, #0x482b20
00482ae8: ldrh         r3, [r6, #2]
00482aea: adds         r7, r3, r6
00482aec: beq          #0x482b20
00482aee: mov          r0, r7
00482af0: bl           #0x4ac528
00482af4: cbnz         r0, #0x482b20
00482af6: ldrb         r3, [r6]
00482af8: cmp          r3, #1
00482afa: beq          #0x482b0c
00482afc: cmp          r3, #2
00482afe: bne          #0x482b20
00482b00: add.w        r0, r5, r8
00482b04: mov          r1, r7
00482b06: bl           #0x486e38
00482b0a: b            #0x482b16
00482b0c: add.w        r0, r5, r8
00482b10: mov          r1, r7
00482b12: bl           #0x486ecc
00482b16: mvn          r3, #0x102
00482b1a: mov          r4, r0
00482b1c: cmp          r4, r3
00482b1e: beq          #0x482b56
00482b20: ldrb.w       r3, [r5, #0x295]
00482b24: add.w        r0, r5, sl
00482b28: add.w        r1, r5, #0x98
00482b2c: cbnz         r3, #0x482b46
00482b2e: bl           #0x485858
00482b32: orrs         r4, r0
00482b34: add.w        r0, r5, #0x98
00482b38: bl           #0x483780
00482b3c: orrs         r4, r0
00482b3e: mov          r0, r4
00482b40: add          sp, #0x14
00482b42: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00482b46: bl           #0x484cd0
00482b4a: orrs         r4, r0
00482b4c: add.w        r0, r5, #0x98
00482b50: bl           #0x483780
00482b54: orrs         r4, r0
00482b56: mov          r0, r4
00482b58: add          sp, #0x14
00482b5a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
