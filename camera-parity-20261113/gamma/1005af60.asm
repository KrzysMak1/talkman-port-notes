1005af60: push.w       {r4, r5, fp, lr}
1005af64: add.w        fp, sp, #8
1005af68: ldr          r2, [r0, #0x3c]
1005af6a: mov          r4, r1
1005af6c: movs         r1, #1
1005af6e: movs         r5, #0
1005af70: cmp          r2, #7
1005af72: strb.w       r1, [r0, #0xa4]
1005af76: strb.w       r1, [r0, #0xa5]
1005af7a: strb.w       r1, [r0, #0xa6]
1005af7e: strb.w       r1, [r0, #0xa7]
1005af82: strb.w       r1, [r0, #0xa8]
1005af86: strb.w       r1, [r0, #0xa9]
1005af8a: bhi          #0x1005afd0
1005af8c: tbb          [pc, r2]
1005af90: asrs         r1, r1, #4
1005af92: adds         r5, r2, r4
1005af94: lsrs         r4, r0, #0x14
1005af96: lsls         r4, r0, #0x10
1005af98: movs         r3, #6
1005af9a: str          r3, [r0, #0x48]
1005af9c: strb.w       r1, [r0, #0x3a]
1005afa0: b            #0x1005afe8
1005afa2: mov          r1, r4
1005afa4: bl           #0x1005b128
1005afa8: b            #0x1005afe8
1005afaa: mov          r1, r4
1005afac: bl           #0x1005b4e0
1005afb0: b            #0x1005afe8
1005afb2: mov          r1, r4
1005afb4: bl           #0x1005b1d0
1005afb8: b            #0x1005afe8
1005afba: mov          r1, r4
1005afbc: bl           #0x1005b41c
1005afc0: b            #0x1005afe8
1005afc2: ldr          r3, [r0, #0x40]
1005afc4: mov          r1, r4
1005afc6: cmp          r3, #1
1005afc8: bne          #0x1005afbc
1005afca: bl           #0x1005b1d0
1005afce: b            #0x1005afe8
1005afd0: strb.w       r5, [r0, #0xa4]
1005afd4: strb.w       r5, [r0, #0xa5]
1005afd8: strb.w       r5, [r0, #0xa6]
1005afdc: strb.w       r5, [r0, #0xa7]
1005afe0: strb.w       r5, [r0, #0xa8]
1005afe4: strb.w       r5, [r0, #0xa9]
1005afe8: ldrb.w       r3, [r0, #0x35]
1005afec: cbz          r3, #0x1005aff4
1005afee: ldrb.w       r3, [r4, #0xb55]
1005aff2: cbz          r3, #0x1005b000
1005aff4: ldrb.w       r3, [r0, #0x38]
1005aff8: cbnz         r3, #0x1005b000
1005affa: ldrb.w       r3, [r0, #0xaa]
1005affe: cbnz         r3, #0x1005b004
1005b000: strb.w       r5, [r0, #0xa4]
1005b004: ldrb.w       r3, [r0, #0xb2]
1005b008: cbz          r3, #0x1005b014
1005b00a: ldr          r3, [r0, #0x44]
1005b00c: cmp          r3, #0
1005b00e: it           eq
1005b010: moveq        r2, #1
1005b012: beq          #0x1005b016
1005b014: movs         r2, #0
1005b016: ldrb.w       r3, [r0, #0x37]
1005b01a: cbnz         r3, #0x1005b02e
1005b01c: ldrb.w       r3, [r0, #0x3a]
1005b020: cbnz         r3, #0x1005b02e
1005b022: ldrb.w       r3, [r0, #0xac]
1005b026: cbz          r3, #0x1005b02e
1005b028: ldrb         r3, [r0, #4]
1005b02a: cbz          r3, #0x1005b02e
1005b02c: cbz          r2, #0x1005b032
1005b02e: strb.w       r5, [r0, #0xa6]
1005b032: ldrb.w       r3, [r0, #0x36]
1005b036: cbnz         r3, #0x1005b044
1005b038: ldrb.w       r3, [r0, #0xab]
1005b03c: cbz          r3, #0x1005b044
1005b03e: ldrb.w       r3, [r0, #0xb0]
1005b042: cbz          r3, #0x1005b054
1005b044: strb.w       r5, [r0, #0xa5]
1005b048: strb.w       r5, [r0, #0xa7]
1005b04c: strb.w       r5, [r0, #0xa8]
1005b050: strb.w       r5, [r0, #0xa9]
1005b054: ldrb.w       r3, [r0, #0xb7]
1005b058: cbz          r3, #0x1005b066
1005b05a: strb.w       r5, [r0, #0xa7]
1005b05e: strb.w       r5, [r0, #0xa8]
1005b062: strb.w       r5, [r0, #0xa9]
1005b066: ldrb.w       r3, [r0, #0xa9]
1005b06a: cbz          r3, #0x1005b07c
1005b06c: ldrb.w       r3, [r0, #0x3b]
1005b070: cbz          r3, #0x1005b07c
1005b072: movs         r3, #1
1005b074: strb.w       r3, [r0, #0xa9]
1005b078: pop.w        {r4, r5, fp, pc}
1005b07c: movs         r3, #0
1005b07e: strb.w       r3, [r0, #0xa9]
1005b082: pop.w        {r4, r5, fp, pc}
