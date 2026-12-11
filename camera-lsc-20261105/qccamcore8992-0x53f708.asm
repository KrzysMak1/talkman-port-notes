0053f708: push.w       {r4, r5, r6, r7, r8, fp, lr}
0053f70c: add.w        fp, sp, #0x14
0053f710: sub          sp, #0x1c
0053f712: mov          r5, r0
0053f714: cmp          r5, #0
0053f716: mov          r4, r1
0053f718: beq.w        #0x53fa3c
0053f71c: cmp          r4, #0
0053f71e: beq.w        #0x53fa36
0053f722: ldr          r2, [r4, #4]
0053f724: cmp          r2, #0
0053f726: beq.w        #0x53fa36
0053f72a: ldr          r0, [r4]
0053f72c: cmp          r0, #0
0053f72e: beq.w        #0x53fa36
0053f732: movs         r1, #1
0053f734: tst          r2, r1
0053f736: bne.w        #0x53fa36
0053f73a: tst          r0, r1
0053f73c: bne.w        #0x53fa36
0053f740: ldr          r3, [r4, #0xc]
0053f742: cmp          r3, #0
0053f744: beq.w        #0x53fa36
0053f748: ldr          r6, [r4, #8]
0053f74a: cmp          r6, #0
0053f74c: beq.w        #0x53fa36
0053f750: tst          r3, r1
0053f752: bne.w        #0x53fa36
0053f756: tst          r6, r1
0053f758: bne.w        #0x53fa36
0053f75c: ldr          r1, [r4, #0x10]
0053f75e: mul          r3, r1, r3
0053f762: subs         r3, r2, r3
0053f764: cmp.w        r3, r1, lsl #1
0053f768: bhi.w        #0x53fa36
0053f76c: ldr          r2, [r4, #0x14]
0053f76e: mul          r3, r2, r6
0053f772: subs         r3, r0, r3
0053f774: cmp.w        r3, r2, lsl #1
0053f778: bhi.w        #0x53fa36
0053f77c: ldr          r3, [r4, #0x18]
0053f77e: cbnz         r3, #0x53f78c
0053f780: cmp          r1, #0x18
0053f782: bne.w        #0x53fa36
0053f786: cmp          r2, #0x20
0053f788: bne.w        #0x53fa36
0053f78c: cmp          r3, #1
0053f78e: bne          #0x53f79c
0053f790: cmp          r1, #0x30
0053f792: bne.w        #0x53fa36
0053f796: cmp          r2, #0x40
0053f798: bne.w        #0x53fa36
0053f79c: ldr          r3, [r4, #0x1c]
0053f79e: movs         r2, #1
0053f7a0: lsls         r2, r3
0053f7a2: ldr          r3, [r4, #0x20]
0053f7a4: cmp          r3, r2
0053f7a6: bhi.w        #0x53fa36
0053f7aa: ldr          r2, [r4, #0x2c]
0053f7ac: cmp          r2, #0
0053f7ae: beq.w        #0x53fa30
0053f7b2: ldr          r1, [r4, #0x28]
0053f7b4: cmp          r1, #0
0053f7b6: beq.w        #0x53fa30
0053f7ba: ldr          r3, [r4, #0x38]
0053f7bc: cmp          r3, #0
0053f7be: beq.w        #0x53fa30
0053f7c2: ldr          r3, [r4, #0x3c]
0053f7c4: cmp          r3, #0
0053f7c6: beq.w        #0x53fa30
0053f7ca: mul          r3, r1, r2
0053f7ce: cmp          r3, #0xdd
0053f7d0: bhi.w        #0x53fa30
0053f7d4: ldr          r3, [r4, #0x40]
0053f7d6: cmp          r3, #8
0053f7d8: bhi.w        #0x53fa30
0053f7dc: ldr          r3, [r5]
0053f7de: cbnz         r3, #0x53f800
0053f7e0: ldr          r1, [pc, #0x2a4]
0053f7e2: movs         r0, #0x59
0053f7e4: bl           #0x426a24
0053f7e8: str          r0, [r5]
0053f7ea: cbnz         r0, #0x53f7f8
0053f7ec: ldr          r1, [pc, #0x2a0]
0053f7ee: ldr          r0, [pc, #0x29c]
0053f7f0: bl           #0x426700
0053f7f4: movs         r0, #2
0053f7f6: b            #0x53fa46
0053f7f8: ldr          r2, [pc, #0x28c]
0053f7fa: movs         r1, #0
0053f7fc: bl           #0x401040
0053f800: ldrb.w       r3, [r4, #0x24]
0053f804: ldr          r5, [r5]
0053f806: cmp          r3, #0xa
0053f808: it           hs
0053f80a: movhs        r3, #0xa
0053f80c: vmov         s0, r3
0053f810: vcvt.f32.s32 s1, s0
0053f814: vldr         s0, [pc, #0x26c]
0053f818: vdiv.f32     s0, s1, s0
0053f81c: vmul.f32     s0, s0, s0
0053f820: vstr         s0, [r5, #0x20]
0053f824: ldr          r3, [r4, #4]
0053f826: strh         r3, [r5, #2]
0053f828: ldr          r3, [r4]
0053f82a: strh         r3, [r5]
0053f82c: ldr          r3, [r4, #0xc]
0053f82e: strh         r3, [r5, #6]
0053f830: ldr          r3, [r4, #8]
0053f832: strh         r3, [r5, #4]
0053f834: ldr          r3, [r4, #0x10]
0053f836: strb         r3, [r5, #9]
0053f838: ldr          r3, [r4, #0x14]
0053f83a: strb         r3, [r5, #8]
0053f83c: ldr          r3, [r4, #0x18]
0053f83e: strb         r3, [r5, #0xe]
0053f840: ldr          r3, [r4, #0x20]
0053f842: strh         r3, [r5, #0x10]
0053f844: ldrb         r3, [r5, #0xe]
0053f846: cbz          r3, #0x53f860
0053f848: ldrh         r3, [r5, #6]
0053f84a: lsls         r3, r3, #1
0053f84c: strh         r3, [r5, #6]
0053f84e: ldrh         r3, [r5, #4]
0053f850: lsls         r3, r3, #1
0053f852: strh         r3, [r5, #4]
0053f854: ldrb         r3, [r5, #9]
0053f856: lsrs         r3, r3, #1
0053f858: strb         r3, [r5, #9]
0053f85a: ldrb         r3, [r5, #8]
0053f85c: lsrs         r3, r3, #1
0053f85e: strb         r3, [r5, #8]
0053f860: ldrh         r0, [r5, #4]
0053f862: ldrb         r3, [r5, #8]
0053f864: ldrh         r1, [r5, #6]
0053f866: mul          r2, r0, r3
0053f86a: ldrh         r3, [r5]
0053f86c: subs         r3, r3, r2
0053f86e: add.w        r3, r3, r3, lsr #31
0053f872: asrs         r3, r3, #1
0053f874: strh         r3, [r5, #0xc]
0053f876: ldrb         r3, [r5, #9]
0053f878: mul          r2, r1, r3
0053f87c: ldrh         r3, [r5, #2]
0053f87e: subs         r3, r3, r2
0053f880: add.w        r3, r3, r3, lsr #31
0053f884: asrs         r3, r3, #1
0053f886: strh         r3, [r5, #0xa]
0053f888: ldrb.w       r3, [r4, #0x25]
0053f88c: vmov         s0, r3
0053f890: lsrs         r3, r1, #1
0053f892: add.w        r1, r5, #0x2c
0053f896: vcvt.f32.s32 s1, s0
0053f89a: vldr         s0, [pc, #0x1e4]
0053f89e: vmul.f32     s1, s1, s0
0053f8a2: vmov         s0, r3
0053f8a6: lsrs         r3, r0, #1
0053f8a8: movs         r0, #0x20
0053f8aa: vcvt.f32.s32 s0, s0
0053f8ae: vmul.f32     s1, s1, s0
0053f8b2: vmov         s0, r3
0053f8b6: vcvt.f32.s32 s0, s0
0053f8ba: vmul.f32     s0, s1, s0
0053f8be: vcvt.u32.f32 s0, s0
0053f8c2: vmov         r3, s0
0053f8c6: str          r3, [r5, #0x24]
0053f8c8: ldr          r3, [r4, #0x28]
0053f8ca: strb         r3, [r5, #0x12]
0053f8cc: ldr          r3, [r4, #0x2c]
0053f8ce: strb         r3, [r5, #0x13]
0053f8d0: ldr          r3, [r4, #0x40]
0053f8d2: strb         r3, [r5, #0x1c]
0053f8d4: ldr          r3, [r4, #0x38]
0053f8d6: strh         r3, [r5, #0x18]
0053f8d8: ldr          r3, [r4, #0x3c]
0053f8da: strh         r3, [r5, #0x1a]
0053f8dc: ldr          r3, [r4, #0x30]
0053f8de: strh         r3, [r5, #0x14]
0053f8e0: ldr          r3, [r4, #0x34]
0053f8e2: strh         r3, [r5, #0x16]
0053f8e4: movs         r3, #0
0053f8e6: strb.w       r3, [r5, #0x28]
0053f8ea: bl           #0x54188c
0053f8ee: add.w        r1, r5, #0xac
0053f8f2: movs         r0, #0x40
0053f8f4: bl           #0x54188c
0053f8f8: add.w        r0, r5, #0x1ac
0053f8fc: movs         r3, #0
0053f8fe: strb         r3, [r3, r0]
0053f900: adds         r3, r3, #1
0053f902: cmp          r3, #0x20
0053f904: blo          #0x53f8fe
0053f906: movs         r3, #0
0053f908: movs         r2, #1
0053f90a: movs         r1, #0x10
0053f90c: cmp          r3, #0x10
0053f90e: blo          #0x53f918
0053f910: subs         r3, r3, r1
0053f912: lsrs         r1, r1, #1
0053f914: cmp          r3, r1
0053f916: bhs          #0x53f910
0053f918: add          r3, r1
0053f91a: cmp          r2, r3
0053f91c: bhs          #0x53f920
0053f91e: strb         r3, [r2, r0]
0053f920: adds         r2, r2, #1
0053f922: cmp          r2, #0x1f
0053f924: blo          #0x53f90a
0053f926: add.w        r0, r5, #0x1cc
0053f92a: movs         r3, #0
0053f92c: strb         r3, [r3, r0]
0053f92e: adds         r3, r3, #1
0053f930: cmp          r3, #0x40
0053f932: blo          #0x53f92c
0053f934: movs         r3, #0
0053f936: movs         r2, #1
0053f938: movs         r1, #0x20
0053f93a: cmp          r3, #0x20
0053f93c: blo          #0x53f946
0053f93e: subs         r3, r3, r1
0053f940: lsrs         r1, r1, #1
0053f942: cmp          r3, r1
0053f944: bhs          #0x53f93e
0053f946: add          r3, r1
0053f948: cmp          r2, r3
0053f94a: bhs          #0x53f94e
0053f94c: strb         r3, [r2, r0]
0053f94e: adds         r2, r2, #1
0053f950: cmp          r2, #0x3f
0053f952: blo          #0x53f938
0053f954: ldr.w        lr, [pc, #0x124]
0053f958: add.w        r2, r5, #0x20c
0053f95c: movs         r7, #0x21
0053f95e: mov          r1, lr
0053f960: mov          r0, r2
0053f962: mov          r6, r1
0053f964: add.w        r8, r2, #0x44
0053f968: ldr          r3, [r6], #4
0053f96c: str          r3, [r0], #4
0053f970: cmp          r0, r8
0053f972: bne          #0x53f968
0053f974: mov          r0, r2
0053f976: mov          r6, r1
0053f978: mov.w        r8, #0xf
0053f97c: ldr          r3, [r6, #0x3c]
0053f97e: subs         r6, r6, #4
0053f980: str          r3, [r0, #0x44]
0053f982: adds         r0, r0, #4
0053f984: subs.w       r8, r8, #1
0053f988: bne          #0x53f97c
0053f98a: adds         r2, #0x80
0053f98c: adds         r1, #0x44
0053f98e: subs         r7, r7, #1
0053f990: bne          #0x53f960
0053f992: add.w        r2, r5, #0x20c
0053f996: addw         r1, lr, #0x878
0053f99a: movs         r7, #0x1f
0053f99c: movw         r8, #0x10c4
0053f9a0: add.w        r0, r2, #0x1080
0053f9a4: add.w        lr, r0, #0x44
0053f9a8: sub.w        r6, r1, #0x3c
0053f9ac: ldr          r3, [r6], #4
0053f9b0: str          r3, [r0], #4
0053f9b4: cmp          r0, lr
0053f9b6: bne          #0x53f9ac
0053f9b8: mov          r0, r2
0053f9ba: mov          r6, r1
0053f9bc: mov.w        lr, #0xf
0053f9c0: ldr          r3, [r6], #-4
0053f9c4: str.w        r3, [r0, r8]
0053f9c8: adds         r0, r0, #4
0053f9ca: subs.w       lr, lr, #1
0053f9ce: bne          #0x53f9c0
0053f9d0: adds         r2, #0x80
0053f9d2: subs         r1, #0x44
0053f9d4: subs         r7, r7, #1
0053f9d6: bne          #0x53f9a0
0053f9d8: vldr         s0, [r5, #0x20]
0053f9dc: ldrb.w       r3, [r4, #0x25]
0053f9e0: ldr          r1, [pc, #0x94]
0053f9e2: ldr          r0, [pc, #0x90]
0053f9e4: vcvt.f64.f32 d0, s0
0053f9e8: str          r3, [sp, #0x10]
0053f9ea: vmov         r3, r2, d0
0053f9ee: str          r3, [sp, #8]
0053f9f0: ldrh         r3, [r5, #4]
0053f9f2: str          r2, [sp, #0xc]
0053f9f4: ldrh         r2, [r5, #2]
0053f9f6: str          r3, [sp, #4]
0053f9f8: ldrh         r3, [r5, #6]
0053f9fa: str          r3, [sp]
0053f9fc: ldrh         r3, [r5]
0053f9fe: bl           #0x426700
0053fa02: ldrh         r3, [r5, #0xa]
0053fa04: ldrh         r2, [r5, #0xc]
0053fa06: ldr          r1, [pc, #0x68]
0053fa08: ldr          r0, [pc, #0x60]
0053fa0a: bl           #0x426700
0053fa0e: ldr          r3, [r4, #0x30]
0053fa10: ldr          r2, [r4, #0x38]
0053fa12: ldr          r1, [pc, #0x54]
0053fa14: str          r3, [sp, #0x10]
0053fa16: ldr          r3, [r4, #0x34]
0053fa18: ldr          r0, [pc, #0x48]
0053fa1a: str          r2, [sp, #8]
0053fa1c: str          r3, [sp, #0xc]
0053fa1e: ldr          r3, [r4, #0x40]
0053fa20: str          r2, [sp, #4]
0053fa22: ldr          r2, [r4, #0x28]
0053fa24: str          r3, [sp]
0053fa26: ldr          r3, [r4, #0x2c]
0053fa28: bl           #0x426700
0053fa2c: movs         r0, #0
0053fa2e: b            #0x53fa46
0053fa30: ldr          r1, [pc, #0x2c]
0053fa32: ldr          r0, [pc, #0x28]
0053fa34: b            #0x53fa40
0053fa36: ldr          r1, [pc, #0x20]
0053fa38: ldr          r0, [pc, #0x18]
0053fa3a: b            #0x53fa40
0053fa3c: ldr          r1, [pc, #0x10]
0053fa3e: ldr          r0, [pc, #0xc]
0053fa40: bl           #0x426700
0053fa44: movs         r0, #0xe
0053fa46: add          sp, #0x1c
0053fa48: pop.w        {r4, r5, r6, r7, r8, fp, pc}
