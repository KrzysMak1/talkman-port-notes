1009f370: push.w       {r4, r5, fp, lr}
1009f374: add.w        fp, sp, #8
1009f378: vpush        {d8, d9, d10, d11, d12}
1009f37c: mov          r4, r0
1009f37e: cbz          r4, #0x1009f3da
1009f380: vmov         s0, r2
1009f384: vldr         d1, [pc, #0x7c]
1009f388: vldr         d8, [pc, #0x70]
1009f38c: vldr         d9, [pc, #0x64]
1009f390: vcvt.f64.s32 d0, s0
1009f394: vldr         d11, [pc, #0x54]
1009f398: vldr         d12, [pc, #0x48]
1009f39c: movs         r5, #0
1009f39e: vdiv.f64     d10, d0, d1
1009f3a2: vmov         s0, r5
1009f3a6: vmov.f64     d1, d10
1009f3aa: vcvt.f64.s32 d0, s0
1009f3ae: vadd.f64     d2, d0, d8
1009f3b2: vdiv.f64     d0, d2, d9
1009f3b6: bl           #0x1024541c
1009f3ba: vmov.f64     d1, d11
1009f3be: adds         r5, r5, #1
1009f3c0: vmla.f64     d1, d0, d9
1009f3c4: vadd.f64     d8, d8, d12
1009f3c8: cmp.w        r5, #0x100
1009f3cc: vcvt.u32.f64 s0, d1
1009f3d0: vmov         r3, s0
1009f3d4: strh         r3, [r4], #2
1009f3d8: blt          #0x1009f3a2
1009f3da: vpop         {d8, d9, d10, d11, d12}
1009f3de: pop.w        {r4, r5, fp, pc}
