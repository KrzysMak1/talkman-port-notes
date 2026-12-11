004e3fd4: push.w       {r4, r5, r6, r7, r8, sb, sl, fp, lr}
004e3fd8: add.w        fp, sp, #0x1c
004e3fdc: vpush        {d8}
004e3fe0: sub          sp, #0x2c
004e3fe2: strd         r1, r2, [sp, #0x10]
004e3fe6: ldr          r1, [sp, #0x74]
004e3fe8: mov          sl, r3
004e3fea: mov          sb, r0
004e3fec: bl           #0x4e4c9c
004e3ff0: ldr          r3, [sp, #0x64]
004e3ff2: add.w        r8, r0, #0x48
004e3ff6: mov          lr, r3
004e3ff8: ldm          r3!, {r4, r5, r6, r7}
004e3ffa: add.w        lr, lr, #0x10
004e3ffe: stm.w        r8!, {r4, r5, r6, r7}
004e4002: ldm.w        lr, {r4, r5}
004e4006: stm.w        r8, {r4, r5}
004e400a: ldrb.w       r4, [sl, #0x14]
004e400e: cbz          r4, #0x4e4016
004e4010: mov          r1, sl
004e4012: bl           #0x4e469c
004e4016: ldr.w        r0, [sb, #0x18]
004e401a: ldr          r1, [sp, #0x6c]
004e401c: bl           #0x4f26f0
004e4020: ldr.w        r2, [sb, #0xc]
004e4024: ldrb.w       r3, [sp, #0x5c]
004e4028: strb         r3, [r2, #8]
004e402a: cbnz         r3, #0x4e4030
004e402c: movs         r3, #0
004e402e: strb         r3, [r2, #0x10]
004e4030: ldrd         r6, r5, [sp, #0x10]
004e4034: cbz          r5, #0x4e4042
004e4036: ldr.w        r0, [sb, #0xc]
004e403a: ldr          r1, [sp, #0x58]
004e403c: mov          r2, r6
004e403e: bl           #0x4f1dd4
004e4042: ldr          r2, [sp, #0x70]
004e4044: ldrb         r3, [r2, #0x1c]
004e4046: cbz          r3, #0x4e406c
004e4048: ldr          r3, [r2, #0x30]
004e404a: cmp          r3, #1
004e404c: ldr          r3, [sp, #0x60]
004e404e: bne          #0x4e405e
004e4050: vldr         s16, [r3, #0x40]
004e4054: vldr         s0, [r3, #0x2c]
004e4058: vldr         s17, [r3, #0x3c]
004e405c: b            #0x4e407a
004e405e: vldr         s16, [r3, #0x68]
004e4062: vldr         s0, [r3, #0x54]
004e4066: vldr         s17, [r3, #0x64]
004e406a: b            #0x4e407a
004e406c: ldr          r3, [sp, #0x60]
004e406e: vldr         s16, [r3, #0x18]
004e4072: vldr         s0, [r3, #4]
004e4076: vldr         s17, [r3, #0x14]
004e407a: ldr.w        r3, [sb, #4]
004e407e: movs         r2, #0x22
004e4080: str          r2, [sp, #0x14]
004e4082: ldr          r3, [r3, #0x10]
004e4084: vcvt.s32.f32 s0, s0
004e4088: mov          r0, r3
004e408a: ldr          r3, [r3]
004e408c: vmov         r2, s0
004e4090: add          r1, sp, #0x14
004e4092: ldr          r3, [r3, #0x10]
004e4094: blx          r3
004e4096: ldr.w        r3, [sb, #4]
004e409a: movs         r2, #0x23
004e409c: str          r2, [sp, #0x14]
004e409e: ldr          r3, [r3, #0x10]
004e40a0: vcvt.s32.f32 s0, s17
004e40a4: mov          r0, r3
004e40a6: ldr          r3, [r3]
004e40a8: vmov         r2, s0
004e40ac: add          r1, sp, #0x14
004e40ae: ldr          r3, [r3, #0x10]
004e40b0: blx          r3
004e40b2: ldr.w        r3, [sb, #4]
004e40b6: movs         r2, #0x24
004e40b8: str          r2, [sp, #0x14]
004e40ba: ldr          r3, [r3, #0x10]
004e40bc: vcvt.s32.f32 s0, s16
004e40c0: mov          r0, r3
004e40c2: ldr          r3, [r3]
004e40c4: vmov         r2, s0
004e40c8: add          r1, sp, #0x14
004e40ca: ldr          r3, [r3, #0x10]
004e40cc: blx          r3
004e40ce: ldr.w        r4, [sb, #0xc]
004e40d2: ldrb         r3, [r4, #0x10]
004e40d4: cmp          r3, #1
004e40d6: bne          #0x4e40f2
004e40d8: ldr          r3, [r4, #0x18]
004e40da: mov          r0, r3
004e40dc: ldr          r3, [r3]
004e40de: ldr          r3, [r3]
004e40e0: blx          r3
004e40e2: cbz          r0, #0x4e40f2
004e40e4: ldr          r3, [r4, #0x18]
004e40e6: mov          r0, r3
004e40e8: ldr          r3, [r3]
004e40ea: ldr          r3, [r3, #0x10]
004e40ec: blx          r3
004e40ee: ldr          r2, [r0]
004e40f0: b            #0x4e40f4
004e40f2: movs         r2, #0
004e40f4: ldr.w        r3, [sb, #4]
004e40f8: movs         r1, #0x17
004e40fa: str          r1, [sp, #0x14]
004e40fc: ldr          r3, [r3, #0x10]
004e40fe: add          r1, sp, #0x14
004e4100: mov          r0, r3
004e4102: ldr          r3, [r3]
004e4104: ldr          r3, [r3, #0x10]
004e4106: blx          r3
004e4108: ldrb.w       r3, [sp, #0x68]
004e410c: cmp          r3, #0
004e410e: beq          #0x4e41b8
004e4110: cmp          r5, #0
004e4112: beq          #0x4e41b8
004e4114: ldr.w        r0, [sb, #8]
004e4118: mov          r2, r6
004e411a: mov          r1, sl
004e411c: bl           #0x4f33f8
004e4120: ldr.w        r3, [sb, #8]
004e4124: ldr          r3, [r3, #0x14]
004e4126: mov          r0, r3
004e4128: ldr          r3, [r3]
004e412a: ldr          r3, [r3]
004e412c: blx          r3
004e412e: movs         r7, #0
004e4130: str.w        r0, [sb, #0x38]
004e4134: cmp          r0, #0
004e4136: ble          #0x4e41b8
004e4138: movw         r3, #0xb630
004e413c: movt         r3, #0x5e
004e4140: ldr          r5, [sp, #0x64]
004e4142: add.w        r8, sp, #0x18
004e4146: str          r3, [sp, #0x18]
004e4148: ldr.w        r3, [sb, #0x34]
004e414c: mov          r1, r7
004e414e: mov          r0, r3
004e4150: ldr          r3, [r3]
004e4152: ldr          r2, [r3, #8]
004e4154: blx          r2
004e4156: ldr.w        r2, [sb, #8]
004e415a: ldr          r4, [r0]
004e415c: ldr          r3, [r2, #0xc]
004e415e: ldr          r1, [r2, #0x18]
004e4160: ldr          r3, [r3, #8]
004e4162: ldr          r2, [r3]
004e4164: mov          r0, r3
004e4166: ldr          r3, [r2, #8]
004e4168: blx          r3
004e416a: ldr          r3, [r0]
004e416c: mov          r1, r7
004e416e: ldr          r2, [r3, #0x2c]
004e4170: mov          r0, r2
004e4172: ldr          r2, [r2]
004e4174: ldr          r3, [r2, #0x1c]
004e4176: blx          r3
004e4178: ldrd         r3, r2, [r0, #4]
004e417c: ldr          r1, [r0, #0xc]
004e417e: strd         r3, r2, [sp, #0x1c]
004e4182: ldr.w        r3, [sb, #8]
004e4186: str          r1, [sp, #0x24]
004e4188: mov          r1, r7
004e418a: ldr          r2, [r3, #0x14]
004e418c: mov          r0, r2
004e418e: ldr          r2, [r2]
004e4190: ldr          r3, [r2, #8]
004e4192: blx          r3
004e4194: ldr.w        r3, [sb, #0x14]
004e4198: ldr          r1, [r0]
004e419a: mov          r2, r6
004e419c: str          r3, [sp, #8]
004e419e: ldr.w        r3, [sb, #0x3c]
004e41a2: mov          r0, r4
004e41a4: str.w        r8, [sp, #4]
004e41a8: str          r5, [sp]
004e41aa: bl           #0x4f4814
004e41ae: ldr.w        r3, [sb, #0x38]
004e41b2: adds         r7, r7, #1
004e41b4: cmp          r7, r3
004e41b6: blt          #0x4e4148
004e41b8: ldr.w        r1, [sb, #0x40]
004e41bc: cmp          r1, #0
004e41be: blt          #0x4e41e0
004e41c0: ldr.w        r3, [sb, #0x34]
004e41c4: mov          r0, r3
004e41c6: ldr          r3, [r3]
004e41c8: ldr          r3, [r3, #8]
004e41ca: blx          r3
004e41cc: ldr          r3, [r0]
004e41ce: movs         r0, #1
004e41d0: ldr          r3, [r3, #0x74]
004e41d2: str.w        r3, [sb, #0x3c]
004e41d6: add          sp, #0x2c
004e41d8: vpop         {d8}
004e41dc: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
004e41e0: movs         r0, #1
004e41e2: add          sp, #0x2c
004e41e4: vpop         {d8}
004e41e8: pop.w        {r4, r5, r6, r7, r8, sb, sl, fp, pc}
