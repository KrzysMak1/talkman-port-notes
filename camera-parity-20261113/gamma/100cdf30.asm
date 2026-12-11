100cdf30: push.w       {r4, r5, r6, r7, fp, lr}
100cdf34: add.w        fp, sp, #0x10
100cdf38: mov          r4, r0
100cdf3a: ldr          r3, [r4]
100cdf3c: mov          r6, r1
100cdf3e: mov          r5, r2
100cdf40: cmp          r3, r6
100cdf42: bne          #0x100cdf4e
100cdf44: ldr          r3, [r4, #4]
100cdf46: cmp          r3, r5
100cdf48: bne          #0x100cdf4e
100cdf4a: ldr          r3, [r4, #0x10]
100cdf4c: cbnz         r3, #0x100cdf92
100cdf4e: ldr          r0, [r4, #0x10]
100cdf50: movs         r7, #0
100cdf52: strd         r7, r7, [r4]
100cdf56: str          r7, [r4, #0xc]
100cdf58: cbz          r0, #0x100cdf66
100cdf5a: movw         r3, #0x6010
100cdf5e: movt         r3, #0x1024
100cdf62: ldr          r3, [r3]
100cdf64: blx          r3
100cdf66: mul          r3, r6, r5
100cdf6a: str          r7, [r4, #0x10]
100cdf6c: strd         r6, r5, [r4]
100cdf70: lsls         r3, r3, #3
100cdf72: mov.w        r0, #0
100cdf76: beq          #0x100cdf86
100cdf78: mov          r0, r3
100cdf7a: movw         r3, #0x60e0
100cdf7e: movt         r3, #0x1024
100cdf82: ldr          r3, [r3]
100cdf84: blx          r3
100cdf86: str          r0, [r4, #0x10]
100cdf88: cbnz         r0, #0x100cdf92
100cdf8a: strd         r7, r7, [r4]
100cdf8e: strd         r7, r7, [r4, #0xc]
100cdf92: pop.w        {r4, r5, r6, r7, fp, pc}
