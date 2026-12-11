10050838: push.w       {r4, r5, fp, lr}
1005083c: add.w        fp, sp, #8
10050840: movw         r3, #0x60e0
10050844: movt         r3, #0x1024
10050848: mov          r5, r0
1005084a: movs         r0, #0x2c
1005084c: ldr          r3, [r3]
1005084e: blx          r3
10050850: mov          r4, r0
10050852: cbz          r4, #0x100508ae
10050854: movw         r3, #0xb6c
10050858: movt         r3, #0x102d
1005085c: vldr         s0, [pc, #0x64]
10050860: str          r3, [r4]
10050862: mvn          r3, #0
10050866: str          r3, [r4, #4]
10050868: movs         r3, #0
1005086a: vstr         s0, [r0, #8]
1005086e: strd         r3, r3, [r4, #0xc]
10050872: ldrb         r3, [r5, #0x1c]
10050874: strb         r3, [r4, #0x14]
10050876: ldr          r3, [r5, #0x20]
10050878: str          r3, [r4, #0x18]
1005087a: ldr          r3, [r5, #0x64]
1005087c: str          r3, [r4, #0x1c]
1005087e: ldrb.w       r3, [r5, #0x4c]
10050882: strb.w       r3, [r0, #0x20]
10050886: ldr          r3, [r5, #0x50]
10050888: str          r3, [r4, #0x24]
1005088a: ldr          r3, [r5, #0x68]
1005088c: str          r3, [r4, #0x28]
1005088e: bl           #0x10071f48
10050892: str          r0, [r4, #0xc]
10050894: cbnz         r0, #0x100508b0
10050896: ldr          r3, [r4]
10050898: movs         r1, #0
1005089a: mov          r0, r4
1005089c: ldr          r3, [r3]
1005089e: blx          r3
100508a0: movw         r3, #0x6010
100508a4: movt         r3, #0x1024
100508a8: mov          r0, r4
100508aa: ldr          r3, [r3]
100508ac: blx          r3
100508ae: movs         r4, #0
100508b0: movw         r0, #0xb30
100508b4: movt         r0, #0x102d
100508b8: mov          r1, r4
100508ba: bl           #0x1003fda0
100508be: mov          r0, r4
100508c0: pop.w        {r4, r5, fp, pc}
