10050918: push.w       {r4, r5, r6, r7, r8, fp, lr}
1005091c: add.w        fp, sp, #0x14
10050920: vpush        {d8}
10050924: sub          sp, #0xc
10050926: mov          r7, r1
10050928: mov          r4, r3
1005092a: ldr          r3, [r7, #8]
1005092c: movs         r6, #0x2d
1005092e: mov          r8, r2
10050930: cmp.w        r3, #0x100
10050934: mov          r5, r0
10050936: ble          #0x1005094c
10050938: ldrb.w       r0, [r0, #0x20]
1005093c: cbz          r0, #0x1005094c
1005093e: ldr          r2, [r5, #0x28]
10050940: cbz          r2, #0x1005094c
10050942: ldr          r1, [r5, #0x24]
10050944: cbz          r1, #0x1005094c
10050946: bl           #0x10071ff8
1005094a: b            #0x1005095e
1005094c: ldrb         r0, [r5, #0x14]
1005094e: cbz          r0, #0x10050966
10050950: ldr          r2, [r5, #0x1c]
10050952: cbz          r2, #0x10050966
10050954: ldr          r1, [r5, #0x18]
10050956: cbz          r1, #0x10050966
10050958: ldr          r3, [r7, #4]
1005095a: bl           #0x10071ff8
1005095e: mov          r6, r0
10050960: cmp          r6, #0x14
10050962: it           lt
10050964: movlt        r6, #0x14
10050966: str          r6, [r5, #4]
10050968: ldrb         r3, [r7]
1005096a: vldr         s0, [pc, #0xa0]
1005096e: cbnz         r3, #0x10050996
10050970: vldr         s16, [r8, #0x10]
10050974: vldr         s0, [pc, #0x90]
10050978: vmov.f32     s1, s16
1005097c: bl           #0x10245428
10050980: ldrb         r3, [r4, #0xc]
10050982: cbnz         r3, #0x10050996
10050984: vcmpe.f32    s16, #0
10050988: vmrs         apsr_nzcv, fpscr
1005098c: blt          #0x10050996
1005098e: vldr         s4, [pc, #0x74]
10050992: vmul.f32     s0, s0, s4
10050996: vstr         s0, [r5, #8]
1005099a: ldr          r3, [r4, #0x10]
1005099c: cbnz         r3, #0x100509be
1005099e: ldr          r1, [r4, #0x1c]
100509a0: cbz          r1, #0x100509fa
100509a2: ldr          r3, [sp, #0x30]
100509a4: ldr          r2, [r4, #0x14]
100509a6: ldr          r0, [r5, #0xc]
100509a8: ldrb         r3, [r3]
100509aa: str          r6, [sp, #4]
100509ac: str          r3, [sp]
100509ae: ldr          r3, [r4, #0x18]
100509b0: bl           #0x1007208c
100509b4: add          sp, #0xc
100509b6: vpop         {d8}
100509ba: pop.w        {r4, r5, r6, r7, r8, fp, pc}
100509be: ldr          r1, [r4, #0x20]
100509c0: cbz          r1, #0x100509fa
100509c2: ldr          r3, [r4, #0x24]
100509c4: cbz          r3, #0x100509fa
100509c6: ldr          r3, [r4, #0x28]
100509c8: cbz          r3, #0x100509fa
100509ca: ldr          r3, [sp, #0x30]
100509cc: ldr          r2, [r4, #0x14]
100509ce: ldr          r0, [r5, #0xc]
100509d0: ldrb         r3, [r3]
100509d2: str          r6, [sp, #4]
100509d4: str          r3, [sp]
100509d6: ldr          r3, [r4, #0x18]
100509d8: bl           #0x1007208c
100509dc: ldr          r3, [r4, #0x14]
100509de: movs         r1, #0
100509e0: cbz          r3, #0x100509fa
100509e2: ldrd         r3, r2, [r4, #0x20]
100509e6: ldrb         r3, [r3, r1]
100509e8: strb         r3, [r2, r1]
100509ea: ldr          r3, [r4, #0x20]
100509ec: ldr          r2, [r4, #0x28]
100509ee: ldrb         r3, [r3, r1]
100509f0: strb         r3, [r2, r1]
100509f2: ldr          r3, [r4, #0x14]
100509f4: adds         r1, r1, #1
100509f6: cmp          r1, r3
100509f8: blo          #0x100509e2
100509fa: add          sp, #0xc
100509fc: vpop         {d8}
10050a00: pop.w        {r4, r5, r6, r7, r8, fp, pc}
