101a4f38: push.w       {r3, r4, r5, r6, r7, r8, fp, lr}
101a4f3c: add.w        fp, sp, #0x18
101a4f40: ldrb         r3, [r0]
101a4f42: mov          r8, r0
101a4f44: cbnz         r3, #0x101a4f4e
101a4f46: mvn          r0, #0x104
101a4f4a: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101a4f4e: sub.w        r3, r1, #0x100
101a4f52: cmp.w        r3, #0xff00
101a4f56: bhi          #0x101a4ff0
101a4f58: cmp.w        r2, #0x800
101a4f5c: bhi          #0x101a4fea
101a4f5e: cbnz         r2, #0x101a4f62
101a4f60: movs         r2, #1
101a4f62: vmov         s0, r1
101a4f66: vcvt.f32.s32 s0, s0
101a4f6a: vsqrt.f32    s0, s0
101a4f6e: vcvt.s32.f32 s0, s0
101a4f72: vmov         r3, s0
101a4f76: mul          r2, r3, r2
101a4f7a: asrs         r3, r2, #5
101a4f7c: add.w        r3, r2, r3, lsr #26
101a4f80: asrs         r4, r3, #6
101a4f82: mul          r0, r4, r4
101a4f86: movs         r3, #8
101a4f88: asrs         r1, r0, #0x1f
101a4f8a: movs         r2, #0
101a4f8c: cbnz         r0, #0x101a4f92
101a4f8e: cbnz         r1, #0x101a4f92
101a4f90: .byte        0xf9, 0xde
101a4f92: bl           #0x1003603c
101a4f96: mov          r6, r1
101a4f98: ldr.w        r3, [r8, #0x10]
101a4f9c: mov.w        lr, #0
101a4fa0: cmp          r3, #0
101a4fa2: ble          #0x101a4fe4
101a4fa4: mov          r7, r8
101a4fa6: mvn          r5, #0x80000000
101a4faa: cmp          r6, #0
101a4fac: blt          #0x101a4fb8
101a4fae: bgt          #0x101a4fb4
101a4fb0: cmp          r0, r5
101a4fb2: bls          #0x101a4fb8
101a4fb4: mov          r2, r5
101a4fb6: b            #0x101a4fba
101a4fb8: mov          r2, r0
101a4fba: ldr          r3, [r7, #0x1c]
101a4fbc: add.w        lr, lr, #1
101a4fc0: adds         r7, r7, #4
101a4fc2: strd         r4, r2, [r3, #0xbc]
101a4fc6: add.w        r3, r4, r4, lsl #1
101a4fca: adds         r1, r3, #2
101a4fcc: lsrs         r3, r0, #0x1f
101a4fce: orr.w        r6, r3, r6, lsl #1
101a4fd2: ldr.w        r3, [r8, #0x10]
101a4fd6: asrs         r2, r1, #1
101a4fd8: add.w        r1, r1, r2, lsr #30
101a4fdc: asrs         r4, r1, #2
101a4fde: lsls         r0, r0, #1
101a4fe0: cmp          lr, r3
101a4fe2: blt          #0x101a4faa
101a4fe4: movs         r0, #0
101a4fe6: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101a4fea: ldr          r0, [pc, #0xc] ; 0xfffffefa
101a4fec: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
101a4ff0: ldr          r0, [pc, #4] ; 0xfffffefa
101a4ff2: pop.w        {r3, r4, r5, r6, r7, r8, fp, pc}
