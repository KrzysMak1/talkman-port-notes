004b6a30: push.w       {r4, r5, r6, r7, fp, lr}
004b6a34: add.w        fp, sp, #0x10
004b6a38: vpush        {d8}
004b6a3c: sub          sp, #8
004b6a3e: mov          r6, r2
004b6a40: movs         r2, #1
004b6a42: lsl.w        r4, r2, r3
004b6a46: subs         r7, r4, #1
004b6a48: ldrb.w       r4, [sp, #0x28]
004b6a4c: mov          r2, r6
004b6a4e: vmov.f32     s16, s0
004b6a52: str          r4, [sp, #4]
004b6a54: ldr          r4, [sp, #0x2c]
004b6a56: mov          r5, r1
004b6a58: str          r4, [sp]
004b6a5a: bl           #0x4b6ac4
004b6a5e: vldr         s4, [pc, #0x60]
004b6a62: vcmpe.f32    s16, s4
004b6a66: vmrs         apsr_nzcv, fpscr
004b6a6a: ble          #0x4b6ab6
004b6a6c: movs         r4, #0
004b6a6e: cmp          r6, #0
004b6a70: ble          #0x4b6aac
004b6a72: vmov         s0, r7
004b6a76: vcvt.f64.s32 d1, s0
004b6a7a: vmov         s0, r4
004b6a7e: vcvt.f32.s32 s0, s0
004b6a82: vmul.f32     s0, s0, s16
004b6a86: vcvt.f64.f32 d0, s0
004b6a8a: vcmpe.f64    d1, d0
004b6a8e: vmrs         apsr_nzcv, fpscr
004b6a92: bhi          #0x4b6a98
004b6a94: vmov.f64     d0, d1
004b6a98: vcvt.u32.f64 s0, d0
004b6a9c: vmov         r3, s0
004b6aa0: uxtb         r3, r3
004b6aa2: ldrb         r3, [r3, r5]
004b6aa4: strb         r3, [r4, r5]
004b6aa6: adds         r4, r4, #1
004b6aa8: cmp          r4, r6
004b6aaa: blt          #0x4b6a7a
004b6aac: add          sp, #8
004b6aae: vpop         {d8}
004b6ab2: pop.w        {r4, r5, r6, r7, fp, pc}
004b6ab6: add          sp, #8
004b6ab8: vpop         {d8}
004b6abc: pop.w        {r4, r5, r6, r7, fp, pc}
