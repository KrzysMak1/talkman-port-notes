0050dc54: push.w       {r4, r5, r6, r7, fp, lr}
0050dc58: add.w        fp, sp, #0x10
0050dc5c: mov          r6, r1
0050dc5e: mov          r5, r0
0050dc60: movs         r0, #0
0050dc62: mov          r7, r3
0050dc64: cbnz         r6, #0x50dc6a
0050dc66: movs         r0, #0xe
0050dc68: b            #0x50dd18
0050dc6a: ldrb         r3, [r5, #8]
0050dc6c: movs         r4, #0
0050dc6e: cmp          r3, #1
0050dc70: bne          #0x50dc78
0050dc72: movs         r3, #4
0050dc74: str          r3, [r6]
0050dc76: movs         r4, #1
0050dc78: ldrb.w       r3, [r5, #0x3c8]
0050dc7c: cmp          r3, #1
0050dc7e: bne          #0x50dc88
0050dc80: movs         r3, #3
0050dc82: str.w        r3, [r6, r4, lsl #2]
0050dc86: adds         r4, r4, #1
0050dc88: ldrb.w       r3, [r5, #0x80]
0050dc8c: cmp          r3, #1
0050dc8e: bne          #0x50dc98
0050dc90: movs         r3, #0
0050dc92: str.w        r3, [r6, r4, lsl #2]
0050dc96: adds         r4, r4, #1
0050dc98: ldrb.w       r3, [r5, #0xf8]
0050dc9c: cmp          r3, #1
0050dc9e: bne          #0x50dca8
0050dca0: movs         r3, #1
0050dca2: str.w        r3, [r6, r4, lsl #2]
0050dca6: adds         r4, r4, #1
0050dca8: ldrb.w       r3, [r5, #0x170]
0050dcac: cmp          r3, #1
0050dcae: bne          #0x50dcbc
0050dcb0: cmp          r4, #8
0050dcb2: bhs          #0x50dcbc
0050dcb4: movs         r3, #2
0050dcb6: str.w        r3, [r6, r4, lsl #2]
0050dcba: adds         r4, r4, #1
0050dcbc: ldrb.w       r3, [r5, #0x260]
0050dcc0: cmp          r3, #1
0050dcc2: bne          #0x50dcd8
0050dcc4: cmp          r4, #8
0050dcc6: bhs          #0x50dcd8
0050dcc8: add.w        r2, r6, r4, lsl #2
0050dccc: movs         r1, #5
0050dcce: mov          r0, r5
0050dcd0: bl           #0x50db44
0050dcd4: cbnz         r0, #0x50dcd8
0050dcd6: adds         r4, r4, #1
0050dcd8: ldrb.w       r3, [r5, #0x2d8]
0050dcdc: cmp          r3, #1
0050dcde: bne          #0x50dcf6
0050dce0: cmp          r4, #8
0050dce2: bhs          #0x50dcf6
0050dce4: cbnz         r0, #0x50dcf6
0050dce6: add.w        r2, r6, r4, lsl #2
0050dcea: movs         r1, #6
0050dcec: mov          r0, r5
0050dcee: bl           #0x50db44
0050dcf2: cbnz         r0, #0x50dcf6
0050dcf4: adds         r4, r4, #1
0050dcf6: ldrb.w       r3, [r5, #0x350]
0050dcfa: cmp          r3, #1
0050dcfc: bne          #0x50dd14
0050dcfe: cmp          r4, #8
0050dd00: bhs          #0x50dd14
0050dd02: cbnz         r0, #0x50dd18
0050dd04: add.w        r2, r6, r4, lsl #2
0050dd08: movs         r1, #7
0050dd0a: mov          r0, r5
0050dd0c: bl           #0x50db44
0050dd10: cbnz         r0, #0x50dd18
0050dd12: adds         r4, r4, #1
0050dd14: cbnz         r0, #0x50dd18
0050dd16: strb         r4, [r7]
0050dd18: pop.w        {r4, r5, r6, r7, fp, pc}
