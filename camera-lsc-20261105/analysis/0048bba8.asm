0048bba8: push.w       {r4, r5, r6, r7, r8, fp, lr}
0048bbac: add.w        fp, sp, #0x14
0048bbb0: vpush        {d8}
0048bbb4: sub          sp, #0xc
0048bbb6: mov          r7, r1
0048bbb8: mov          r4, r3
0048bbba: ldr          r3, [r7, #8]
0048bbbc: movs         r6, #0x2d
0048bbbe: mov          r8, r2
0048bbc0: cmp.w        r3, #0x100
0048bbc4: mov          r5, r0
0048bbc6: ble          #0x48bbdc
0048bbc8: ldrb.w       r0, [r0, #0x20]
0048bbcc: cbz          r0, #0x48bbdc
0048bbce: ldr          r2, [r5, #0x28]
0048bbd0: cbz          r2, #0x48bbdc
0048bbd2: ldr          r1, [r5, #0x24]
0048bbd4: cbz          r1, #0x48bbdc
0048bbd6: bl           #0x4b699c
0048bbda: b            #0x48bbee
0048bbdc: ldrb         r0, [r5, #0x14]
0048bbde: cbz          r0, #0x48bbf6
0048bbe0: ldr          r2, [r5, #0x1c]
0048bbe2: cbz          r2, #0x48bbf6
0048bbe4: ldr          r1, [r5, #0x18]
0048bbe6: cbz          r1, #0x48bbf6
0048bbe8: ldr          r3, [r7, #4]
0048bbea: bl           #0x4b699c
0048bbee: mov          r6, r0
0048bbf0: cmp          r6, #0x14
0048bbf2: it           lt
0048bbf4: movlt        r6, #0x14
0048bbf6: str          r6, [r5, #4]
0048bbf8: ldrb         r3, [r7]
0048bbfa: vldr         s0, [pc, #0xa0]
0048bbfe: cbnz         r3, #0x48bc26
0048bc00: vldr         s16, [r8, #0x10]
0048bc04: vldr         s0, [pc, #0x90]
0048bc08: vmov.f32     s1, s16
0048bc0c: bl           #0x55d9cc
0048bc10: ldrb         r3, [r4, #0xc]
0048bc12: cbnz         r3, #0x48bc26
0048bc14: vcmpe.f32    s16, #0
0048bc18: vmrs         apsr_nzcv, fpscr
0048bc1c: blt          #0x48bc26
0048bc1e: vldr         s4, [pc, #0x74]
0048bc22: vmul.f32     s0, s0, s4
0048bc26: vstr         s0, [r5, #8]
0048bc2a: ldr          r3, [r4, #0x10]
0048bc2c: cbnz         r3, #0x48bc4e
0048bc2e: ldr          r1, [r4, #0x1c]
0048bc30: cbz          r1, #0x48bc8a
0048bc32: ldr          r3, [sp, #0x30]
0048bc34: ldr          r2, [r4, #0x14]
0048bc36: ldr          r0, [r5, #0xc]
0048bc38: ldrb         r3, [r3]
0048bc3a: str          r6, [sp, #4]
0048bc3c: str          r3, [sp]
0048bc3e: ldr          r3, [r4, #0x18]
0048bc40: bl           #0x4b6a30
0048bc44: add          sp, #0xc
0048bc46: vpop         {d8}
0048bc4a: pop.w        {r4, r5, r6, r7, r8, fp, pc}
0048bc4e: ldr          r1, [r4, #0x20]
0048bc50: cbz          r1, #0x48bc8a
0048bc52: ldr          r3, [r4, #0x24]
0048bc54: cbz          r3, #0x48bc8a
0048bc56: ldr          r3, [r4, #0x28]
0048bc58: cbz          r3, #0x48bc8a
0048bc5a: ldr          r3, [sp, #0x30]
0048bc5c: ldr          r2, [r4, #0x14]
0048bc5e: ldr          r0, [r5, #0xc]
0048bc60: ldrb         r3, [r3]
0048bc62: str          r6, [sp, #4]
0048bc64: str          r3, [sp]
0048bc66: ldr          r3, [r4, #0x18]
0048bc68: bl           #0x4b6a30
0048bc6c: ldr          r3, [r4, #0x14]
0048bc6e: movs         r1, #0
0048bc70: cbz          r3, #0x48bc8a
0048bc72: ldrd         r3, r2, [r4, #0x20]
0048bc76: ldrb         r3, [r3, r1]
0048bc78: strb         r3, [r2, r1]
0048bc7a: ldr          r3, [r4, #0x20]
0048bc7c: ldr          r2, [r4, #0x28]
0048bc7e: ldrb         r3, [r3, r1]
0048bc80: strb         r3, [r2, r1]
0048bc82: ldr          r3, [r4, #0x14]
0048bc84: adds         r1, r1, #1
0048bc86: cmp          r1, r3
0048bc88: blo          #0x48bc72
0048bc8a: add          sp, #0xc
0048bc8c: vpop         {d8}
0048bc90: pop.w        {r4, r5, r6, r7, r8, fp, pc}
