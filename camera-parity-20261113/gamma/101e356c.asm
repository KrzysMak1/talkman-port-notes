101e356c: push         {r0, r1, r2, r3}
101e356e: push.w       {r3, r4, r5, r6, fp, lr}
101e3572: add.w        fp, sp, #0x10
101e3576: mov          r6, r0
101e3578: ldr          r4, [r6, #8]
101e357a: mov          r5, r2
101e357c: cmp          r4, #0
101e357e: beq          #0x101e361c
101e3580: ldr          r3, [r6, #4]
101e3582: cmp          r3, #0
101e3584: beq          #0x101e361c
101e3586: ldr          r3, [r4, #0x14]
101e3588: add          r1, sp, #0x1c
101e358a: add.w        r0, r4, #0x14
101e358e: ldr          r3, [r3, #8]
101e3590: blx          r3
101e3592: cmp          r0, #1
101e3594: bne          #0x101e35a0
101e3596: ldr          r0, [pc, #0x94] ; 0xfffffefa
101e3598: pop.w        {r3, r4, r5, r6, fp}
101e359c: ldr          pc, [sp], #0x14
101e35a0: ldr          r4, [r6, #4]
101e35a2: movs         r3, #0
101e35a4: str          r3, [sp]
101e35a6: mov          r0, r4
101e35a8: ldr          r4, [r4]
101e35aa: ldr          r1, [sp, #0x1c]
101e35ac: mov          r3, sp
101e35ae: ldr          r4, [r4]
101e35b0: mov          r2, r5
101e35b2: blx          r4
101e35b4: cmp          r0, #0
101e35b6: bne          #0x101e3598
101e35b8: ldr          r4, [sp]
101e35ba: ldr          r3, [r4, #0x10]
101e35bc: cbz          r3, #0x101e360a
101e35be: ldr          r3, [r4, #0x1c]
101e35c0: cbz          r3, #0x101e360a
101e35c2: mov          r0, r4
101e35c4: bl           #0x101eb47c
101e35c8: ldr          r3, [r4]
101e35ca: mov          r0, r4
101e35cc: ldr          r3, [r3, #8]
101e35ce: blx          r3
101e35d0: mov          r5, r0
101e35d2: cbnz         r5, #0x101e360c
101e35d4: add.w        r1, r4, #0x14
101e35d8: mov          r0, r4
101e35da: bl           #0x101eb9c8
101e35de: mov          r5, r0
101e35e0: cbnz         r5, #0x101e360c
101e35e2: ldr          r0, [r6, #8]
101e35e4: mov          r2, sp
101e35e6: add          r1, sp, #0x1c
101e35e8: bl           #0x10070210
101e35ec: mov          r4, r0
101e35ee: cbz          r4, #0x101e3600
101e35f0: mov          r0, sp
101e35f2: bl           #0x101aab18
101e35f6: mov          r0, r4
101e35f8: pop.w        {r3, r4, r5, r6, fp}
101e35fc: ldr          pc, [sp], #0x14
101e3600: movs         r0, #0
101e3602: pop.w        {r3, r4, r5, r6, fp}
101e3606: ldr          pc, [sp], #0x14
101e360a: ldr          r5, [pc, #0x1c] ; 0xfffffefe
101e360c: mov          r0, sp
101e360e: bl           #0x101aab18
101e3612: mov          r0, r5
101e3614: pop.w        {r3, r4, r5, r6, fp}
101e3618: ldr          pc, [sp], #0x14
101e361c: ldr          r0, [pc, #8] ; 0xfffffefe
101e361e: pop.w        {r3, r4, r5, r6, fp}
101e3622: ldr          pc, [sp], #0x14
