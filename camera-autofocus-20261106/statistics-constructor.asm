00451868: push.w       {r4, r5, r6, r7, r8, sb, fp, lr}
0045186c: add.w        fp, sp, #0x18
00451870: sub          sp, #0x48
00451872: movw         r4, #0x2030
00451876: movt         r4, #0x5a
0045187a: mov          r7, r2
0045187c: ldr          r2, [pc, #0xcc] ; literal 0x7370694e
0045187e: ldr          r4, [r4]
00451880: mov          r8, r1
00451882: mov          sb, r0
00451884: mov.w        r1, #0x360
00451888: mov.w        r0, #0x200
0045188c: mov          r6, r3
0045188e: blx          r4
00451890: cmp          r0, #0
00451892: beq          #0x451920
00451894: bl           #0x451778
00451898: mov          r5, r0
0045189a: cmp          r5, #0
0045189c: beq          #0x451922
0045189e: ldr          r3, [r6, #8]
004518a0: movw         r4, #0x8a84
004518a4: movt         r4, #0x5e
004518a8: add          r2, sp, #0x28
004518aa: str          r3, [sp, #0x40]
004518ac: movw         r3, #0x8b14
004518b0: movt         r3, #0x5e
004518b4: str          r4, [sp, #0x38]
004518b6: ldr          r4, [r6, #4]
004518b8: str          r3, [sp, #0x20]
004518ba: ldr          r3, [r7, #4]
004518bc: add          r1, sp, #0x30
004518be: str          r4, [sp, #0x3c]
004518c0: str          r3, [sp, #0x24]
004518c2: movw         r3, #0x8b00
004518c6: movt         r3, #0x5e
004518ca: str          r3, [sp, #0x28]
004518cc: ldr.w        r3, [r8, #4]
004518d0: str          r3, [sp, #0x2c]
004518d2: movw         r3, #0x8b28
004518d6: movt         r3, #0x5e
004518da: str          r3, [sp, #0x30]
004518dc: ldr.w        r3, [sb, #4]
004518e0: str          r3, [sp, #0x34]
004518e2: ldr          r3, [sp, #0x80]
004518e4: str          r3, [sp, #0x1c]
004518e6: ldr          r3, [sp, #0x78]
004518e8: str          r3, [sp, #0x14]
004518ea: ldr          r3, [sp, #0x74]
004518ec: str          r3, [sp, #0x10]
004518ee: ldr          r3, [sp, #0x70]
004518f0: str          r3, [sp, #0xc]
004518f2: ldr          r3, [sp, #0x6c]
004518f4: str          r3, [sp, #8]
004518f6: ldr          r3, [sp, #0x68]
004518f8: str          r3, [sp, #4]
004518fa: add          r3, sp, #0x38
004518fc: str          r3, [sp]
004518fe: add          r3, sp, #0x20
00451900: bl           #0x451b78
00451904: cbz          r0, #0x451922
00451906: ldr          r3, [r5]
00451908: movs         r1, #0
0045190a: mov          r0, r5
0045190c: ldr          r3, [r3]
0045190e: blx          r3
00451910: movw         r3, #0x2148
00451914: movt         r3, #0x5a
00451918: ldr          r1, [pc, #0x30] ; literal 0x7370694e
0045191a: mov          r0, r5
0045191c: ldr          r3, [r3]
0045191e: blx          r3
00451920: movs         r5, #0
00451922: movw         r0, #0x9eec
00451926: movt         r0, #0x57
0045192a: mov          r1, r5
0045192c: bl           #0x442b80
00451930: movw         r3, #0x8768
00451934: movt         r3, #0x5e
00451938: mov          r0, r5
0045193a: str.w        r3, [sb]
0045193e: str.w        r3, [r8]
00451942: str          r3, [r7]
00451944: str          r3, [r6]
00451946: add          sp, #0x48
00451948: pop.w        {r4, r5, r6, r7, r8, sb, fp, pc}
