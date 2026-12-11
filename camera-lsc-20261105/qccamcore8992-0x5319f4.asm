005319f4: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
005319f8: add.w        fp, sp, #0x28
005319fc: ldr          r5, [r0, #4]
005319fe: movs         r3, #0
00531a00: movw         r6, #0x4fd0
00531a04: str          r3, [sp, #8]
00531a06: ldr          r2, [r5, r6]
00531a08: mov          sl, r1
00531a0a: mov          sb, r0
00531a0c: cbz          r2, #0x531a20
00531a0e: ldr          r3, [r2]
00531a10: add          r1, sp, #8
00531a12: mov          r0, r2
00531a14: ldr.w        r3, [r3, #0x3fc]
00531a18: blx          r3
00531a1a: ldr          r3, [sp, #8]
00531a1c: mov          r4, r0
00531a1e: b            #0x531a22
00531a20: movs         r4, #0x1d
00531a22: cbnz         r3, #0x531a26
00531a24: movs         r4, #1
00531a26: cmp          r4, #0
00531a28: bne          #0x531b24
00531a2a: mov          r0, r3
00531a2c: ldr          r3, [r3]
00531a2e: ldr          r3, [r3, #0x18]
00531a30: blx          r3
00531a32: movw         r3, #0xe794
00531a36: ldr          r3, [r0, r3]
00531a38: cmp          r3, #1
00531a3a: ldr          r3, [pc, #0x114]
00531a3c: it           eq
00531a3e: moveq        r2, #1
00531a40: it           ne
00531a42: movne        r2, #0
00531a44: str          r2, [r5, r3]
00531a46: cbz          r2, #0x531a66
00531a48: ldr          r2, [r5, r6]
00531a4a: movw         r3, #0xbb48
00531a4e: adds         r1, r5, r3
00531a50: ldr          r3, [r2]
00531a52: mov          r0, r2
00531a54: ldr.w        r3, [r3, #0x3e8]
00531a58: blx          r3
00531a5a: ldr          r1, [pc, #0xf0]
00531a5c: mov          r4, r0
00531a5e: ldr          r0, [pc, #0xe8]
00531a60: bl           #0x426700
00531a64: b            #0x531b06
00531a66: ldr          r1, [pc, #0xdc]
00531a68: ldr          r0, [pc, #0xd4]
00531a6a: bl           #0x426700
00531a6e: ldr          r2, [pc, #0xcc]
00531a70: movw         r8, #0x9fa0
00531a74: add.w        r3, r5, r8
00531a78: ldr          r2, [r5, r2]
00531a7a: mov          r1, sl
00531a7c: mov          r0, sb
00531a7e: bl           #0x533168
00531a82: mov          r4, r0
00531a84: cmp          r4, #0
00531a86: bne          #0x531b24
00531a88: ldr.w        r3, [sl, #0x10]
00531a8c: movw         r6, #0xad74
00531a90: cbz          r3, #0x531aa6
00531a92: ldr          r2, [pc, #0xa4]
00531a94: adds         r3, r5, r6
00531a96: add.w        r1, sl, #0x10
00531a9a: ldr          r2, [r5, r2]
00531a9c: mov          r0, sb
00531a9e: bl           #0x533168
00531aa2: mov          r4, r0
00531aa4: cbnz         r4, #0x531b24
00531aa6: ldr.w        r3, [sl, #0x20]
00531aaa: ldr.w        r0, [sb, #4]
00531aae: movs         r4, #0
00531ab0: movw         r7, #0xbb48
00531ab4: cbz          r3, #0x531af8
00531ab6: cmp          r3, #8
00531ab8: beq          #0x531af8
00531aba: cmp          r3, #9
00531abc: beq          #0x531ad6
00531abe: cmp          r3, #0xa
00531ac0: it           ne
00531ac2: movne        r4, #1
00531ac4: bne          #0x531b06
00531ac6: movw         r3, #0xdd4
00531aca: adds         r2, r0, r6
00531acc: mov          r1, r3
00531ace: adds         r0, r5, r7
00531ad0: bl           #0x55ae54
00531ad4: b            #0x531b06
00531ad6: ldr          r3, [pc, #0x5c]
00531ad8: ldrh.w       r2, [r0, r8]
00531adc: add          r3, r0
00531ade: vldr         d0, [r3]
00531ae2: ldrh         r3, [r0, r6]
00531ae4: cmp          r2, r3
00531ae6: bne          #0x531af4
00531ae8: adds         r2, r5, r7
00531aea: adds         r1, r0, r6
00531aec: add          r0, r8
00531aee: bl           #0x5315fc
00531af2: b            #0x531b04
00531af4: movs         r4, #0xe
00531af6: b            #0x531b06
00531af8: add.w        r1, r0, r8
00531afc: mov          r0, sb
00531afe: adds         r2, r5, r7
00531b00: bl           #0x531c40
00531b04: mov          r4, r0
00531b06: cbnz         r4, #0x531b24
00531b08: movw         r3, #0xc91c
00531b0c: add          r3, r5
00531b0e: ldr          r2, [pc, #0x20]
00531b10: str          r3, [sp]
00531b12: ldr          r3, [pc, #0x18]
00531b14: ldr          r2, [r5, r2]
00531b16: add.w        r1, sl, #0x30
00531b1a: ldr          r3, [r5, r3]
00531b1c: mov          r0, sb
00531b1e: bl           #0x531b54
00531b22: mov          r4, r0
00531b24: mov          r0, r4
00531b26: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
