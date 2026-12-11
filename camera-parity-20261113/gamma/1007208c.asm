1007208c: push.w       {r4, r5, r6, r7, fp, lr}
10072090: add.w        fp, sp, #0x10
10072094: vpush        {d8}
10072098: sub          sp, #8
1007209a: mov          r6, r2
1007209c: movs         r2, #1
1007209e: lsl.w        r4, r2, r3
100720a2: subs         r7, r4, #1
100720a4: ldrb.w       r4, [sp, #0x28]
100720a8: mov          r2, r6
100720aa: vmov.f32     s16, s0
100720ae: str          r4, [sp, #4]
100720b0: ldr          r4, [sp, #0x2c]
100720b2: mov          r5, r1
100720b4: str          r4, [sp]
100720b6: bl           #0x10072120
100720ba: vldr         s4, [pc, #0x60]
100720be: vcmpe.f32    s16, s4
100720c2: vmrs         apsr_nzcv, fpscr
100720c6: ble          #0x10072112
100720c8: movs         r4, #0
100720ca: cmp          r6, #0
100720cc: ble          #0x10072108
100720ce: vmov         s0, r7
100720d2: vcvt.f64.s32 d1, s0
100720d6: vmov         s0, r4
100720da: vcvt.f32.s32 s0, s0
100720de: vmul.f32     s0, s0, s16
100720e2: vcvt.f64.f32 d0, s0
100720e6: vcmpe.f64    d1, d0
100720ea: vmrs         apsr_nzcv, fpscr
100720ee: bhi          #0x100720f4
100720f0: vmov.f64     d0, d1
100720f4: vcvt.u32.f64 s0, d0
100720f8: vmov         r3, s0
100720fc: uxtb         r3, r3
100720fe: ldrb         r3, [r3, r5]
10072100: strb         r3, [r4, r5]
10072102: adds         r4, r4, #1
10072104: cmp          r4, r6
10072106: blt          #0x100720d6
10072108: add          sp, #8
1007210a: vpop         {d8}
1007210e: pop.w        {r4, r5, r6, r7, fp, pc}
10072112: add          sp, #8
10072114: vpop         {d8}
10072118: pop.w        {r4, r5, r6, r7, fp, pc}
