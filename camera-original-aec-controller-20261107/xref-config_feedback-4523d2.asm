004523aa: adds         r3, r3, #1
004523ac: movs         r4, #0
004523ae: str.w        r4, [r2, #0x90]
004523b2: str          r3, [r2, #0x74]
004523b4: b            #0x4523c6
004523b6: trap         
004523b8: movs         r0, r0
004523ba: bics         r0, r0
004523bc: movs         r0, r0
004523be: movs         r0, r0
004523c0: movs         r0, r0
004523c2: subs         r7, #0x70
004523c4: movs         r4, #0
004523c6: ldr.w        r3, [r8, #0x14]
004523ca: ldr.w        r0, [r8, #4]
004523ce: add.w        r1, r3, #8
004523d2: bl           #0x4960f0
004523d6: ldr.w        r2, [r8, #4]
004523da: ldrb.w       r3, [r2, #0xa8]
004523de: cmp          r3, #0
004523e0: beq.w        #0x452506
004523e4: ldr          r3, [r2, #0x4c]
004523e6: cmp          r3, #5
004523e8: beq.w        #0x452506
