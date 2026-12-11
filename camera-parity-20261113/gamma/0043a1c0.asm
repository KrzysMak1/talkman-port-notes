0043a1c0: push.w       {r3, r4, fp, lr}
0043a1c4: add.w        fp, sp, #8
0043a1c8: ldr          r3, [pc, #0xa8] ; 0x228f0
0043a1ca: mov          r4, r0
0043a1cc: movs         r0, #0xe
0043a1ce: ldr          r3, [r4, r3]
0043a1d0: cbnz         r3, #0x43a1d6
0043a1d2: movs         r0, #0xd
0043a1d4: b            #0x43a23a
0043a1d6: cbnz         r2, #0x43a1dc
0043a1d8: movs         r0, #0x1d
0043a1da: b            #0x43a23a
0043a1dc: ldr          r3, [pc, #0x90] ; 0x80c00302
0043a1de: cmp          r1, r3
0043a1e0: bhi          #0x43a218
0043a1e2: beq          #0x43a214
0043a1e4: ldr          r3, [pc, #0x84] ; 0x80700000
0043a1e6: cmp          r1, r3
0043a1e8: beq          #0x43a20c
0043a1ea: ldr          r3, [pc, #0x7c] ; 0x80700001
0043a1ec: cmp          r1, r3
0043a1ee: beq          #0x43a206
0043a1f0: ldr          r3, [pc, #0x70] ; 0x80700002
0043a1f2: cmp          r1, r3
0043a1f4: beq          #0x43a200
0043a1f6: ldr          r3, [pc, #0x68] ; 0x80c00301
0043a1f8: cmp          r1, r3
0043a1fa: bne          #0x43a23a
0043a1fc: ldr          r3, [pc, #0x5c] ; 0x23841
0043a1fe: b            #0x43a234
0043a200: movw         r3, #0xe7c5
0043a204: b            #0x43a234
0043a206: movw         r3, #0xe7c4
0043a20a: b            #0x43a234
0043a20c: movw         r3, #0xe7b0
0043a210: ldr          r3, [r4, r3]
0043a212: b            #0x43a236
0043a214: ldr          r3, [pc, #0x40] ; 0x23842
0043a216: b            #0x43a234
0043a218: ldr          r3, [pc, #0x38] ; 0x80e00013
0043a21a: cmp          r1, r3
0043a21c: beq          #0x43a232
0043a21e: ldr          r3, [pc, #0x30] ; 0x81100025
0043a220: cmp          r1, r3
0043a222: beq          #0x43a22e
0043a224: ldr          r3, [pc, #0x24] ; 0x81100026
0043a226: cmp          r1, r3
0043a228: bne          #0x43a23a
0043a22a: ldr          r3, [pc, #0x1c] ; 0x23856
0043a22c: b            #0x43a234
0043a22e: ldr          r3, [pc, #0x14] ; 0x23855
0043a230: b            #0x43a234
0043a232: ldr          r3, [pc, #0xc] ; 0x27528
0043a234: ldrb         r3, [r4, r3]
0043a236: movs         r0, #0
0043a238: str          r3, [r2]
0043a23a: pop.w        {r3, r4, fp, pc}
