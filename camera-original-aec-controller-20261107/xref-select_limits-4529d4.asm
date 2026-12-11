0045299c: ldr.w        r3, [r2, #0x80]
004529a0: str.w        r7, [r2, #0x9c]
004529a4: adds         r3, r3, #1
004529a6: str.w        r3, [r2, #0x80]
004529aa: ldr.w        r3, [r8, #0x14]
004529ae: ldr.w        r0, [r8, #4]
004529b2: add.w        r1, r3, #8
004529b6: bl           #0x4960f0
004529ba: ldr.w        r2, [r8, #4]
004529be: ldrb.w       r3, [r2, #0xb1]
004529c2: cbnz         r3, #0x4529ce
004529c4: ldrb.w       r3, [r2, #0xaf]
004529c8: cmp          r3, #0
004529ca: beq.w        #0x452afc
004529ce: ldr          r1, [r2, #0x3c]
004529d0: ldr.w        r0, [r8, #0x18]
004529d4: bl           #0x48cc5c
004529d8: ldr.w        r3, [r8, #4]
004529dc: ldrd         r0, r1, [r8, #0x10]
004529e0: ldr          r2, [r3, #0x3c]
004529e2: bl           #0x4953ec
004529e6: ldr.w        r0, [r8, #0x10]
004529ea: bl           #0x494104
004529ee: ldr.w        r4, [r8, #0x18]
