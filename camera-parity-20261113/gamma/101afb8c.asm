101afb8c: push.w       {r4, r5, r6, r7, fp, lr}
101afb90: add.w        fp, sp, #0x10
101afb94: mov          r5, r3
101afb96: cmp          r5, #0x28
101afb98: mov          r6, r2
101afb9a: mov          r7, r1
101afb9c: mov          r4, r0
101afb9e: bls          #0x101afba8
101afba0: mvn          r0, #0x104
101afba4: pop.w        {r4, r5, r6, r7, fp, pc}
101afba8: add.w        r3, r6, r6, lsl #2
101afbac: strd         r5, r3, [r4, #0xa8]
101afbb0: mul          r3, r3, r5
101afbb4: mov.w        r0, #0
101afbb8: lsls         r3, r3, #1
101afbba: beq          #0x101afbca
101afbbc: mov          r0, r3
101afbbe: movw         r3, #0x60e0
101afbc2: movt         r3, #0x1024
101afbc6: ldr          r3, [r3]
101afbc8: blx          r3
101afbca: str          r0, [r4]
101afbcc: cbnz         r0, #0x101afbd6
101afbce: mvn          r0, #0x102
101afbd2: pop.w        {r4, r5, r6, r7, fp, pc}
101afbd6: movs         r1, #0
101afbd8: cbz          r5, #0x101afbf8
101afbda: mov          r0, r4
101afbdc: ldr.w        r3, [r4, #0xac]
101afbe0: mul          r2, r3, r1
101afbe4: ldr          r3, [r4]
101afbe6: adds         r1, r1, #1
101afbe8: add.w        r3, r3, r2, lsl #1
101afbec: str          r3, [r0, #4]!
101afbf0: ldr.w        r3, [r4, #0xa8]
101afbf4: cmp          r1, r3
101afbf6: blo          #0x101afbdc
101afbf8: str.w        r7, [r4, #0xc4]
101afbfc: str.w        r6, [r4, #0xa4]
101afc00: movs         r0, #0
101afc02: pop.w        {r4, r5, r6, r7, fp, pc}
