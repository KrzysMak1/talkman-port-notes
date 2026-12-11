004a0150: push.w       {r1, r2, r3, r4, r5, r6, r7, r8, fp, lr}
004a0154: add.w        fp, sp, #0x20
004a0158: mov          r5, r0
004a015a: movw         r0, #0x20c
004a015e: movt         r0, #0x58
004a0162: mov          r6, r3
004a0164: mov          r7, r2
004a0166: mov          r8, r1
004a0168: bl           #0x442b80
004a016c: cbz          r7, #0x4a01cc
004a016e: cbz          r6, #0x4a01cc
004a0170: ldr          r4, [r5, #0x28]
004a0172: cbz          r4, #0x4a01c6
004a0174: ldr          r0, [r5, #0x38]
004a0176: cbz          r0, #0x4a0182
004a0178: ldr          r4, [r5, #0x30]
004a017a: cmp          r0, r4
004a017c: it           lo
004a017e: movlo        r3, #1
004a0180: blo          #0x4a0184
004a0182: movs         r3, #0
004a0184: cbnz         r3, #0x4a01c6
004a0186: movs         r3, #0
004a0188: add          r2, sp, #8
004a018a: mov          r0, r5
004a018c: str          r3, [sp, #8]
004a018e: bl           #0x4a2098
004a0192: cbnz         r0, #0x4a019c
004a0194: mvn          r0, #0x104
004a0198: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
004a019c: ldr          r3, [sp, #8]
004a019e: str          r0, [sp]
004a01a0: mov          r2, r7
004a01a2: str          r3, [sp, #4]
004a01a4: mov          r3, r6
004a01a6: mov          r1, r8
004a01a8: mov          r0, r5
004a01aa: bl           #0x4a20f8
004a01ae: cbnz         r0, #0x4a01c8
004a01b0: mov          r2, r6
004a01b2: mov          r1, r7
004a01b4: mov          r0, r5
004a01b6: bl           #0x4a01ec
004a01ba: cbnz         r0, #0x4a01c8
004a01bc: movs         r3, #2
004a01be: str          r3, [r5, #0x28]
004a01c0: movs         r0, #0
004a01c2: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
004a01c6: ldr          r0, [pc, #0x20] ; literal 0xfffffefe
004a01c8: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
004a01cc: movw         r0, #0x238
004a01d0: movt         r0, #0x58
004a01d4: mov          r2, r6
004a01d6: mov          r1, r7
004a01d8: bl           #0x442b80
004a01dc: ldr          r0, [pc, #4] ; literal 0xfffffefa
004a01de: pop.w        {r1, r2, r3, r4, r5, r6, r7, r8, fp, pc}
