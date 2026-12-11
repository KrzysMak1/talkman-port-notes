10050ba8: push.w       {r4, r5, fp, lr}
10050bac: add.w        fp, sp, #8
10050bb0: movw         r3, #0xb70
10050bb4: movt         r3, #0x102d
10050bb8: mov          r4, r0
10050bba: ldr.w        r0, [r0, #0x1d4]
10050bbe: str          r3, [r4]
10050bc0: cbz          r0, #0x10050bce
10050bc2: movw         r3, #0x6010
10050bc6: movt         r3, #0x1024
10050bca: ldr          r3, [r3]
10050bcc: blx          r3
10050bce: ldr.w        r0, [r4, #0x1dc]
10050bd2: movs         r5, #0
10050bd4: str.w        r5, [r4, #0x1d4]
10050bd8: cbz          r0, #0x10050be6
10050bda: movw         r3, #0x6010
10050bde: movt         r3, #0x1024
10050be2: ldr          r3, [r3]
10050be4: blx          r3
10050be6: movw         r3, #0xcc40
10050bea: movt         r3, #0x1024
10050bee: str.w        r5, [r4, #0x1dc]
10050bf2: str.w        r3, [r4, #0x354]
10050bf6: str.w        r3, [r4, #0x334]
10050bfa: str.w        r3, [r4, #0x2f0]
10050bfe: str.w        r3, [r4, #0x298]
10050c02: str.w        r3, [r4, #0x284]
10050c06: str.w        r3, [r4, #0x264]
10050c0a: str.w        r3, [r4, #0x244]
10050c0e: str.w        r3, [r4, #0x224]
10050c12: str.w        r3, [r4, #0x204]
10050c16: str.w        r3, [r4, #0x1e4]
10050c1a: str.w        r3, [r4, #0x1b8]
10050c1e: str.w        r3, [r4, #0x178]
10050c22: str.w        r3, [r4, #0x160]
10050c26: str.w        r3, [r4, #0x10c]
10050c2a: str.w        r3, [r4, #0xf0]
10050c2e: str.w        r3, [r4, #0xd0]
10050c32: str.w        r3, [r4, #0x88]
10050c36: str          r3, [r4, #0x70]
10050c38: movw         r3, #0xb88
10050c3c: movt         r3, #0x102d
10050c40: str          r3, [r4]
10050c42: pop.w        {r4, r5, fp, pc}
