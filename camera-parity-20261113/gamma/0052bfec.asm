0052bfec: push.w       {r3, r4, r5, r6, r7, r8, sb, sl, fp, lr}
0052bff0: add.w        fp, sp, #0x20
0052bff4: vpush        {d8}
0052bff8: mov          r4, r1
0052bffa: mov          r5, r0
0052bffc: mov          r0, r4
0052bffe: mov.w        r2, #0x600
0052c002: movs         r1, #0
0052c004: vmov.f32     s16, s0
0052c008: bl           #0x401040
0052c00c: vldr         d2, [pc, #0xc8]
0052c010: movw         lr, #0x3198
0052c014: subs         r4, r4, r5
0052c016: mov.w        r0, #0x100
0052c01a: movw         r6, #0x2f98
0052c01e: movw         r7, #0x2998
0052c022: movw         r8, #0x2b98
0052c026: movw         sb, #0x3398
0052c02a: movw         sl, #0x2d98
0052c02e: ldrh         r2, [r5, r6]
0052c030: ldrh         r3, [r5, r7]
0052c032: adds         r1, r4, r5
0052c034: subs         r0, r0, #1
0052c036: sub.w        r3, r3, r2
0052c03a: vmov         s0, r2
0052c03e: vmov         s1, r3
0052c042: vcvt.f32.s32 s2, s0
0052c046: vcvt.f32.s32 s0, s1
0052c04a: vmla.f32     s2, s0, s16
0052c04e: vcvt.f64.f32 d0, s2
0052c052: vadd.f64     d0, d0, d2
0052c056: vcvt.u32.f64 s0, d0
0052c05a: vmov         r3, s0
0052c05e: strh         r3, [r4, r5]
0052c060: ldrh.w       r2, [r5, lr]
0052c064: ldrh.w       r3, [r5, r8]
0052c068: sub.w        r3, r3, r2
0052c06c: vmov         s0, r2
0052c070: vmov         s1, r3
0052c074: vcvt.f32.s32 s2, s0
0052c078: vcvt.f32.s32 s0, s1
0052c07c: vmla.f32     s2, s0, s16
0052c080: vcvt.f64.f32 d0, s2
0052c084: vadd.f64     d0, d0, d2
0052c088: vcvt.u32.f64 s0, d0
0052c08c: vmov         r3, s0
0052c090: strh.w       r3, [r1, #0x200]
0052c094: ldrh.w       r2, [r5, sb]
0052c098: ldrh.w       r3, [r5, sl]
0052c09c: add.w        r5, r5, #2
0052c0a0: sub.w        r3, r3, r2
0052c0a4: vmov         s0, r2
0052c0a8: vmov         s1, r3
0052c0ac: vcvt.f32.s32 s2, s0
0052c0b0: vcvt.f32.s32 s0, s1
0052c0b4: vmla.f32     s2, s0, s16
0052c0b8: vcvt.f64.f32 d0, s2
0052c0bc: vadd.f64     d0, d0, d2
0052c0c0: vcvt.u32.f64 s0, d0
0052c0c4: vmov         r3, s0
0052c0c8: strh.w       r3, [r1, #0x400]
0052c0cc: bne          #0x52c02e
0052c0ce: movs         r0, #0
0052c0d0: vpop         {d8}
0052c0d4: pop.w        {r3, r4, r5, r6, r7, r8, sb, sl, fp, pc}
