004b6ac4: push.w       {r4, r5, r6, r7, fp, lr}
004b6ac8: add.w        fp, sp, #0x10
004b6acc: vpush        {d8}
004b6ad0: mov          r5, r2
004b6ad2: mov          r4, r1
004b6ad4: mov          r7, r0
004b6ad6: cmp          r3, #8
004b6ad8: bls          #0x4b6ae6
004b6ada: mvn          r0, #0x100
004b6ade: vpop         {d8}
004b6ae2: pop.w        {r4, r5, r6, r7, fp, pc}
004b6ae6: cmp.w        r5, #0x100
004b6aea: bhi          #0x4b6ada
004b6aec: ldrb.w       r6, [sp, #0x24]
004b6af0: cmp          r6, #0xff
004b6af2: bhs          #0x4b6b2e
004b6af4: ldr          r1, [sp, #0x20]
004b6af6: vldr         d1, [pc, #0x4c]
004b6afa: cmp          r3, #8
004b6afc: vmov         s0, r1
004b6b00: vcvt.f64.u32 d0, s0
004b6b04: vdiv.f64     d8, d0, d1
004b6b08: bne          #0x4b6b10
004b6b0a: mov          r0, r4
004b6b0c: bl           #0x4e6824
004b6b10: cmp.w        r5, #0x100
004b6b14: bne          #0x4b6b3a
004b6b16: ldr          r0, [r7, #4]
004b6b18: mov          r2, r6
004b6b1a: vmov.f64     d0, d8
004b6b1e: mov          r1, r4
004b6b20: bl           #0x4e66dc
004b6b24: movs         r0, #0
004b6b26: vpop         {d8}
004b6b2a: pop.w        {r4, r5, r6, r7, fp, pc}
004b6b2e: cmp          r3, #8
004b6b30: bne          #0x4b6b3a
004b6b32: ldr          r1, [sp, #0x20]
004b6b34: mov          r0, r4
004b6b36: bl           #0x4e6824
004b6b3a: movs         r0, #0
004b6b3c: vpop         {d8}
004b6b40: pop.w        {r4, r5, r6, r7, fp, pc}
