004b57a4: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
004b57a8: add.w        fp, sp, #0x18
004b57ac: movw         r3, #0x2030
004b57b0: movt         r3, #0x5a
004b57b4: mov          r7, r2
004b57b6: ldr          r2, [pc, #0x7c] ; literal 0x7370694e
004b57b8: ldr          r3, [r3]
004b57ba: mov          r8, r1
004b57bc: mov          sb, r0
004b57be: movs         r1, #0x44
004b57c0: mov.w        r0, #0x200
004b57c4: blx          r3
004b57c6: mov          r6, r0
004b57c8: cbz          r6, #0x4b582e
004b57ca: movs         r1, #0
004b57cc: strd         r1, r1, [r6]
004b57d0: strd         r1, r1, [r6, #8]
004b57d4: strd         r1, r1, [r6, #0x10]
004b57d8: strd         r1, r1, [r6, #0x18]
004b57dc: str          r1, [r6, #0x20]
004b57de: ldm.w        sb, {r2, r3, r4}
004b57e2: add.w        r5, r0, #0x24
004b57e6: stm          r5!, {r2, r3, r4}
004b57e8: movs         r2, #1
004b57ea: strb.w       r2, [r0, #0x40]
004b57ee: strd         r1, r1, [r6, #0x30]
004b57f2: strd         r1, r1, [r6, #0x38]
004b57f6: ldrsh.w      r3, [r0, #0x26]
004b57fa: strd         r1, r3, [r6, #0x30]
004b57fe: mvns         r3, r1
004b5800: strb.w       r2, [r0, #0x40]
004b5804: mov          r1, r8
004b5806: mov          r2, r7
004b5808: str          r3, [r6, #0x38]
004b580a: bl           #0x4b5838
004b580e: cmp          r0, #0
004b5810: mov          r0, r6
004b5812: beq          #0x4b582a
004b5814: bl           #0x4b5a90
004b5818: movw         r3, #0x2148
004b581c: movt         r3, #0x5a
004b5820: ldr          r1, [pc, #0x10] ; literal 0x7370694e
004b5822: mov          r0, r6
004b5824: ldr          r3, [r3]
004b5826: blx          r3
004b5828: movs         r0, #0
004b582a: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
004b582e: movs         r0, #0
004b5830: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
