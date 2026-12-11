00479a70: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
00479a74: add.w        fp, sp, #0x1c
00479a78: sub          sp, #0x14
00479a7a: mov          r5, r1
00479a7c: ldr          r4, [r5, #4]
00479a7e: mov          r8, r2
00479a80: movs         r2, #1
00479a82: mov          r6, r3
00479a84: orr.w        r3, r4, r2
00479a88: str          r3, [r5, #4]
00479a8a: mov          r7, r0
00479a8c: cmp.w        r8, #3
00479a90: bne          #0x479aa4
00479a92: ldr          r4, [r6, #4]
00479a94: cmp          r4, #1
00479a96: bne          #0x479aa4
00479a98: bics         r3, r2
00479a9a: str          r3, [r5, #4]
00479a9c: movs         r0, #0
00479a9e: add          sp, #0x14
00479aa0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00479aa4: ldr          r4, [r6, #0x58]
00479aa6: cmp          r4, #0
00479aa8: beq          #0x479a9c
00479aaa: ldr          r2, [pc, #0xc4] ; literal 0x10500001
00479aac: ldr          r1, [pc, #0xbc] ; literal 0x10400009
00479aae: movs         r3, #0x1c
00479ab0: mov          r0, r5
00479ab2: bl           #0x46bcb4
00479ab6: mov          sl, r0
00479ab8: cbnz         r0, #0x479ac4
00479aba: mvn          r0, #0x106
00479abe: add          sp, #0x14
00479ac0: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
00479ac4: ldr          r2, [pc, #0xa0] ; literal 0x10500002
00479ac6: ldr          r1, [pc, #0x9c] ; literal 0x1040000a
00479ac8: movs         r3, #0xa
00479aca: mov          r0, r5
00479acc: bl           #0x46bcb4
00479ad0: mov          sb, r0
00479ad2: cmp          r0, #0
00479ad4: beq          #0x479aba
00479ad6: ldr          r3, [r6, #0x3c]
00479ad8: ldrh.w       r2, [r6, #0x5c]
00479adc: addw         r1, r4, #0xb58
00479ae0: str          r3, [sp, #8]
00479ae2: ldr          r3, [r6, #0x40]
00479ae4: mov          r0, sl
00479ae6: str          r3, [sp, #0xc]
00479ae8: ldrh.w       r3, [r6, #0x44]
00479aec: strh.w       r3, [sp, #0x10]
00479af0: ldrh.w       r3, [sp, #0xc]
00479af4: str          r3, [sp, #4]
00479af6: ldrh.w       r3, [sp, #0xa]
00479afa: str          r3, [sp]
00479afc: ldrh.w       r3, [r6, #0x5e]
00479b00: bl           #0x47988c
00479b04: mvn          r3, #7
00479b08: strb.w       r3, [sb]
00479b0c: mvn          r3, #4
00479b10: strb.w       r3, [sb, #1]
00479b14: mvn          r3, #2
00479b18: strb.w       r3, [sb, #2]
00479b1c: mvn          r3, #1
00479b20: strb.w       r3, [sb, #3]
00479b24: mvn          r3, #0
00479b28: strb.w       r3, [sb, #4]
00479b2c: movs         r3, #1
00479b2e: strb.w       r3, [sb, #5]
00479b32: movs         r3, #2
00479b34: strb.w       r3, [sb, #6]
00479b38: movs         r3, #3
00479b3a: strb.w       r3, [sb, #7]
00479b3e: movs         r3, #5
00479b40: strb.w       r3, [sb, #8]
00479b44: movs         r3, #8
00479b46: strb.w       r3, [sb, #9]
00479b4a: cmp          r0, #0
00479b4c: bge          #0x479b5a
00479b4e: ldr          r3, [r7]
00479b50: mov          r2, r8
00479b52: mov          r1, r5
00479b54: ldr          r3, [r3, #0x10]
00479b56: mov          r0, r7
00479b58: blx          r3
00479b5a: movs         r0, #0
00479b5c: add          sp, #0x14
00479b5e: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
