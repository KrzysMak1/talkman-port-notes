0052b66c: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0052b670: add.w        fp, sp, #0x1c
0052b674: sub          sp, #0x14
0052b676: ldr          r7, [r0, #4]
0052b678: movs         r3, #0
0052b67a: str          r3, [sp, #8]
0052b67c: ldr.w        r1, [r7, #0xd90]
0052b680: mov          sb, r0
0052b682: add          r0, sp, #8
0052b684: bl           #0x43c27c
0052b688: mov          r8, r0
0052b68a: cmp          r0, #0
0052b68c: bne          #0x52b776
0052b68e: ldr          r3, [sp, #8]
0052b690: cmp          r3, #0
0052b692: beq          #0x52b776
0052b694: movs         r2, #0
0052b696: str          r2, [sp, #4]
0052b698: mov          r0, r3
0052b69a: ldr          r3, [r3]
0052b69c: add          r1, sp, #4
0052b69e: ldr          r3, [r3, #4]
0052b6a0: blx          r3
0052b6a2: mov          r8, r0
0052b6a4: cmp          r0, #0
0052b6a6: bne          #0x52b776
0052b6a8: ldr          r3, [sp, #4]
0052b6aa: cmp          r3, #0
0052b6ac: beq          #0x52b776
0052b6ae: ldrb.w       r3, [r7, #0xd96]
0052b6b2: cmp          r3, #0
0052b6b4: beq          #0x52b776
0052b6b6: ldr.w        r3, [sb, #8]
0052b6ba: add          r1, sp, #0xc
0052b6bc: mov          r0, r3
0052b6be: ldr          r3, [r3]
0052b6c0: ldr.w        r3, [r3, #0x49c]
0052b6c4: blx          r3
0052b6c6: cmp          r0, #0
0052b6c8: bne          #0x52b776
0052b6ca: ldr          r3, [sp, #0xc]
0052b6cc: cmp          r3, #0
0052b6ce: bne          #0x52b776
0052b6d0: ldr.w        r3, [sb, #8]
0052b6d4: mov          r2, sp
0052b6d6: add          r1, sp, #0xc
0052b6d8: mov          r0, r3
0052b6da: ldr          r3, [r3]
0052b6dc: ldr          r3, [r3]
0052b6de: blx          r3
0052b6e0: cbz          r0, #0x52b6ee
0052b6e2: movs         r2, #0
0052b6e4: movs         r3, #0
0052b6e6: strb.w       r3, [sp]
0052b6ea: str          r2, [sp, #0xc]
0052b6ec: b            #0x52b6f4
0052b6ee: ldrb.w       r3, [sp]
0052b6f2: ldr          r2, [sp, #0xc]
0052b6f4: cmp          r2, #0x14
0052b6f6: blo          #0x52b6fa
0052b6f8: cbz          r3, #0x52b776
0052b6fa: movw         r3, #0x1614
0052b6fe: movs         r2, #6
0052b700: str          r2, [r7, r3]
0052b702: ldr          r1, [sp, #4]
0052b704: movw         r3, #0x1610
0052b708: movs         r2, #1
0052b70a: movw         sl, #0x2398
0052b70e: strb         r2, [r7, r3]
0052b710: add.w        r2, r7, sl
0052b714: mov          r0, r7
0052b716: bl           #0x52c4e0
0052b71a: mov          r8, r0
0052b71c: cbnz         r0, #0x52b776
0052b71e: ldr.w        r3, [sb]
0052b722: add.w        r1, r7, sl
0052b726: mov          r0, sb
0052b728: ldr          r3, [r3, #0xc]
0052b72a: blx          r3
0052b72c: movw         r6, #0x1e18
0052b730: adds         r1, r7, r6
0052b732: mov          r0, r7
0052b734: bl           #0x52c1d4
0052b738: movw         r5, #0x1618
0052b73c: adds         r1, r7, r5
0052b73e: mov          r0, r7
0052b740: bl           #0x52c1d4
0052b744: movw         r4, #0x1a18
0052b748: adds         r1, r7, r4
0052b74a: mov          r0, r7
0052b74c: bl           #0x52c1d4
0052b750: adds         r1, r7, r6
0052b752: mov          r0, r7
0052b754: bl           #0x52c9b4
0052b758: adds         r1, r7, r5
0052b75a: mov          r0, r7
0052b75c: bl           #0x52c9b4
0052b760: adds         r1, r7, r4
0052b762: mov          r0, r7
0052b764: bl           #0x52c9b4
0052b768: ldr.w        r3, [sb]
0052b76c: add.w        r1, r7, sl
0052b770: mov          r0, sb
0052b772: ldr          r3, [r3, #0x10]
0052b774: blx          r3
0052b776: mov          r0, r8
0052b778: add          sp, #0x14
0052b77a: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
