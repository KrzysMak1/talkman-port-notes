00531b54: push.w       {r4, r5, r6, r7, fp, lr}
00531b58: add.w        fp, sp, #0x10
00531b5c: ldr          r4, [r1]
00531b5e: ldr          r5, [r0, #4]
00531b60: mov          r7, r3
00531b62: cmp          r4, #0
00531b64: mov          r6, r2
00531b66: beq          #0x531bf4
00531b68: cmp          r4, #0xb
00531b6a: beq          #0x531bf4
00531b6c: cmp          r4, #0xc
00531b6e: beq          #0x531bce
00531b70: cmp          r4, #0xd
00531b72: beq          #0x531bbe
00531b74: cmp          r4, #0xe
00531b76: beq          #0x531b98
00531b78: cmp          r4, #0xf
00531b7a: beq          #0x531b88
00531b7c: ldr          r1, [pc, #0xbc]
00531b7e: ldr          r0, [pc, #0xb8]
00531b80: bl           #0x426700
00531b84: movs         r4, #1
00531b86: b            #0x531c0a
00531b88: ldr          r2, [sp, #0x18]
00531b8a: mov          r1, r7
00531b8c: bl           #0x531c40
00531b90: ldr          r1, [pc, #0xa0]
00531b92: mov          r4, r0
00531b94: ldr          r0, [pc, #0x98]
00531b96: b            #0x531c06
00531b98: movw         r0, #0xbb48
00531b9c: ldrh         r3, [r5, r0]
00531b9e: ldrh         r2, [r7]
00531ba0: vldr         d0, [r1, #8]
00531ba4: cmp          r3, r2
00531ba6: bne          #0x531bb6
00531ba8: ldr          r2, [sp, #0x18]
00531baa: mov          r1, r7
00531bac: add          r0, r5
00531bae: bl           #0x5315fc
00531bb2: mov          r4, r0
00531bb4: b            #0x531bb8
00531bb6: movs         r4, #0xe
00531bb8: ldr          r1, [pc, #0x70]
00531bba: ldr          r0, [pc, #0x6c]
00531bbc: b            #0x531c06
00531bbe: ldr          r2, [sp, #0x18]
00531bc0: mov          r1, r6
00531bc2: bl           #0x531c40
00531bc6: ldr          r1, [pc, #0x5c]
00531bc8: mov          r4, r0
00531bca: ldr          r0, [pc, #0x54]
00531bcc: b            #0x531c06
00531bce: movw         r0, #0xbb48
00531bd2: ldrh         r3, [r5, r0]
00531bd4: ldrh         r2, [r6]
00531bd6: vldr         d0, [r1, #8]
00531bda: cmp          r3, r2
00531bdc: bne          #0x531bec
00531bde: ldr          r2, [sp, #0x18]
00531be0: mov          r1, r6
00531be2: add          r0, r5
00531be4: bl           #0x5315fc
00531be8: mov          r4, r0
00531bea: b            #0x531bee
00531bec: movs         r4, #0xe
00531bee: ldr          r1, [pc, #0x2c]
00531bf0: ldr          r0, [pc, #0x24]
00531bf2: b            #0x531c06
00531bf4: ldr          r2, [sp, #0x18]
00531bf6: movw         r3, #0xbb48
00531bfa: adds         r1, r5, r3
00531bfc: bl           #0x531c40
00531c00: ldr          r1, [pc, #0x10]
00531c02: mov          r4, r0
00531c04: ldr          r0, [pc, #8]
00531c06: bl           #0x426700
00531c0a: mov          r0, r4
00531c0c: pop.w        {r4, r5, r6, r7, fp, pc}
